#requires -Version 5.1
<#
Run: powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\Tests\USBLinker\Test-USBLinker.ps1
Lives outside WSCore so it never ships in the image.
The installer is parsed as data. Only functions under test are loaded. All shortcut
and manifest writes are confined to a fresh directory under %TEMP%, away from
synchronized folders that inject desktop.ini files or hold file locks.
No scheduled task, process, registry, or real Desktop is changed.
#>
[CmdletBinding()]
param(
    [string]$InstallerPath
)

$ErrorActionPreference = 'Stop'
# Windows PowerShell 5.1 leaves $PSScriptRoot empty in param() defaults.
if (-not $InstallerPath) { $InstallerPath = Join-Path $PSScriptRoot '..\..\WSCore\Components\Hooks\USBLinker\StorageLinker_Install.ps1' }
$script:TestTempBase = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$script:TestFailures = New-Object 'System.Collections.Generic.List[string]'
$script:TestPassed = 0
$script:TestIndex = 0
$script:TestRoot = $null
$script:TestShell = $null

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw $Message }
}
function Assert-Equal {
    param($Expected, $Actual, [string]$Message)
    if ($Expected -cne $Actual) {
        throw ('{0} Expected: [{1}]; actual: [{2}].' -f $Message, $Expected, $Actual)
    }
}
function New-TestSnapshot {
    param([hashtable]$Drives = @{}, [bool]$Available = $true)
    return @{ Available = $Available; Drives = $Drives }
}
function New-TestDrive {
    param([string]$Root, [string]$Label, [string]$Type = 'Removable', [bool]$Ready = $true)
    $drive = [pscustomobject]@{ Name = $Root; VolumeLabel = $Label; DriveType = $Type; IsReady = $Ready }
    # Mirrors DriveInfo: the monitor calls the accessor so read failures propagate.
    $drive | Add-Member -MemberType ScriptMethod -Name get_VolumeLabel -Value { $this.VolumeLabel }
    return $drive
}
function Write-TestShortcut {
    param([string]$Path, [string]$Root, [string]$Description = 'User shortcut')
    $shortcut = $script:TestShell.CreateShortcut($Path)
    try {
        $shortcut.TargetPath = $script:ExplorerPath
        $shortcut.Arguments = $Root
        $shortcut.Description = $Description
        $shortcut.Save()
    }
    finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shortcut) }
}
function Write-LegacyShortcut {
    param([string]$Path, [string]$Arguments, [string]$Icon = 'imageres.dll,-35', [string]$Description = '')
    # Same calls as the v23.3 monitor, which left no ownership marker.
    $shortcut = $script:TestShell.CreateShortcut($Path)
    try {
        $shortcut.TargetPath = 'explorer.exe'
        $shortcut.Arguments = $Arguments
        $shortcut.IconLocation = $Icon
        if ($Description) { $shortcut.Description = $Description }
        $shortcut.Save()
    }
    finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shortcut) }
}
function Get-TestHash {
    param([string]$Path)
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}
function Get-TestLinks { return @(Get-ChildItem -LiteralPath $script:Desktop -Filter '*.lnk' -File) }
function Initialize-TestCase {
    $script:TestIndex++
    $caseRoot = Join-Path $script:TestRoot ('case-{0:00}' -f $script:TestIndex)
    $script:Desktop = Join-Path $caseRoot 'Desktop'
    $script:StateDirectory = Join-Path $caseRoot 'State'
    [void][IO.Directory]::CreateDirectory($script:Desktop)
    [void][IO.Directory]::CreateDirectory($script:StateDirectory)
    $script:StatePath = Join-Path $script:StateDirectory 'state.json'
    $script:ReadyPath = Join-Path $script:StateDirectory 'ready.json'
    $script:Shell = $script:TestShell
    $script:ExplorerPath = Join-Path $env:WINDIR 'explorer.exe'
    $script:SystemRoot = 'C:\'
    $script:Records = @()
    $script:Published = @{}
    $script:Stamps = @{}
    $script:NeedsRetry = $false
    $script:NotReadyCounts = @{}
    $script:LogTimes = @{}
    $script:StateDirty = $false
    $script:DesktopChanged = $false
}
function Invoke-Test {
    param([string]$Name, [scriptblock]$Body)
    try {
        Initialize-TestCase
        & $Body
        $script:TestPassed++
        Write-Host ('PASS {0}' -f $Name) -ForegroundColor Green
    }
    catch {
        $message = '{0}: {1}' -f $Name, $_.Exception.Message
        $script:TestFailures.Add($message)
        Write-Host ('FAIL {0}' -f $message) -ForegroundColor Red
        Write-Host $_.ScriptStackTrace
    }
}

try {
    $installerTokens = $null
    $installerErrors = $null
    $installerAst = [Management.Automation.Language.Parser]::ParseFile(
        (Resolve-Path -LiteralPath $InstallerPath).Path, [ref]$installerTokens, [ref]$installerErrors)
    Assert-Equal 0 @($installerErrors).Count 'Installer syntax must be valid.'
    $monitorAssignment = $installerAst.Find({
        param($node)
        $node -is [Management.Automation.Language.AssignmentStatementAst] -and
        $node.Left -is [Management.Automation.Language.VariableExpressionAst] -and
        $node.Left.VariablePath.UserPath -eq 'MonitorContent'
    }, $true)
    Assert-True ($null -ne $monitorAssignment) 'Installer must contain its monitor source.'
    $monitorLiteral = $monitorAssignment.Right.Find({
        param($node)
        $node -is [Management.Automation.Language.StringConstantExpressionAst] -and
        $node.StringConstantType -eq 'SingleQuotedHereString'
    }, $true)
    Assert-True ($null -ne $monitorLiteral) 'Monitor source must be a literal here-string.'
    $monitorTokens = $null
    $monitorErrors = $null
    $monitorAst = [Management.Automation.Language.Parser]::ParseInput(
        $monitorLiteral.Value, [ref]$monitorTokens, [ref]$monitorErrors)
    Assert-Equal 0 @($monitorErrors).Count 'Embedded monitor syntax must be valid.'
    $functionSource = ($monitorAst.EndBlock.Statements | Where-Object {
        $_ -is [Management.Automation.Language.FunctionDefinitionAst]
    } | ForEach-Object { $_.Extent.Text }) -join [Environment]::NewLine
    Assert-True (-not [string]::IsNullOrWhiteSpace($functionSource)) 'Monitor must expose testable functions.'
    . ([scriptblock]::Create($functionSource))

    $script:TestRoot = Join-Path $script:TestTempBase ('.tmp-usblinker-' + [guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($script:TestRoot)
    $script:TestShell = New-Object -ComObject WScript.Shell

    Invoke-Test 'Idle checks coalesce at five minutes and WMI outages keep short protection' {
        $plan = New-MonitorSchedule
        $fullCount = 0
        $checks = 0
        for ($now = 0L; $now -le 3600000; $now = [Math]::Min($plan.Probe, $plan.Full)) {
            $full = $now -ge $plan.Full
            if ($now) { $checks++; if ($full) { $fullCount++ } }
            Complete-MonitorCheck $plan $now $full $true $true
        }
        Assert-Equal 60 $checks 'One check per idle minute including full passes.'
        Assert-Equal 12 $fullCount 'Twelve full passes an hour.'
        Complete-MonitorCheck $plan 0 $true $true $false
        Assert-Equal 3000 $plan.Probe 'A missing subscription must keep the original recovery time.'
        Complete-MonitorCheck $plan 3000 $true $true $true
        Assert-Equal 63000 $plan.Probe 'A recovered subscription should restore idle.'
    }
    Invoke-Test 'Only volume and resume events from this monitor wake and advance the fallback' {
        $sourceId = 'WinSlim.Test.' + [guid]::NewGuid().ToString('N')
        $powerId = $sourceId + '.Resume'
        $other = 'Other.' + $sourceId
        $plan = New-MonitorSchedule
        Complete-MonitorCheck $plan 0 $true $true $true
        try {
            [void](New-Event -SourceIdentifier $other)
            [void](New-Event -SourceIdentifier $sourceId)
            Wait-MonitorEvent 1000
            Receive-MonitorEvents $plan 100
            Assert-Equal 600 $plan.Full 'Volume change handled.'
            [void](New-Event -SourceIdentifier $powerId)
            [void](New-Event -SourceIdentifier $sourceId)
            Wait-MonitorEvent 1000
            Receive-MonitorEvents $plan 200
            Assert-Equal 200 $plan.Full 'Resume in a mixed burst must win.'
            Assert-Equal 0 @(Get-Event -SourceIdentifier ($sourceId + '*') -ErrorAction SilentlyContinue).Count 'Consumed events must not spin the loop.'
            Assert-Equal 1 @(Get-Event -SourceIdentifier $other).Count 'Leave unrelated events alone.'
        } finally {
            foreach ($id in @($sourceId,$powerId,$other)) { Remove-Event -SourceIdentifier $id -ErrorAction SilentlyContinue }
        }
    }
    Invoke-Test 'Bounded debounce, settling, resume and capped recovery in the fallback' {
        $plan = New-MonitorSchedule
        Complete-MonitorCheck $plan 0 $true $true $true
        Set-MonitorChange $plan 100 $false
        Set-MonitorChange $plan 500 $false
        Assert-Equal 600 $plan.Full 'A rapid burst must not postpone the first deadline.'
        Complete-MonitorCheck $plan 600 $true $true $true
        Assert-Equal 2600 $plan.Probe 'Check late mounts.'
        Complete-MonitorCheck $plan 2600 $false $true $true
        Assert-Equal 7600 $plan.Probe 'Last check for late mounts.'
        Complete-MonitorCheck $plan 7600 $false $true $true
        Assert-Equal 67600 $plan.Probe 'An empty reader must not keep polling rapidly.'
        Set-MonitorChange $plan 9000 $true
        Assert-Equal 9000 $plan.Full 'Resuming should reconcile immediately.'
        foreach ($delay in 1000,2000,5000,15000,30000,60000,60000) {
            $now = $plan.Full
            Complete-MonitorCheck $plan $now $true $false $true
            Assert-Equal $delay ($plan.Full - $now) 'Retry backoff.'
        }
        Complete-MonitorCheck $plan $plan.Full $true $true $true
        Assert-Equal 0 $plan.Failures 'Success resets backoff.'
    }
    Invoke-Test 'An unchanged letter with a new SD card, a delayed SSD or a letter change triggers recovery' {
        $sd = New-TestDrive 'Q:\' 'SD' 'Removable' $false
        $ssd = New-TestDrive 'R:\' 'SSD' 'Fixed' $false
        $drives = @($sd, $ssd)
        1..3 | ForEach-Object { $snapshot = Get-DriveSnapshot -Drives $drives }
        Assert-True (-not (Test-DrivesChanged $snapshot $drives)) 'An empty reader is stable.'
        $sd.IsReady = $true
        Assert-True (Test-DrivesChanged $snapshot $drives) 'Insertion was missed.'
        $snapshot = Get-DriveSnapshot -Drives $drives
        $sd.IsReady = $false
        Assert-True (Test-DrivesChanged $snapshot $drives) 'Removal was missed.'
        $sd.IsReady = $true
        $ssd.IsReady = $true
        Assert-True (Test-DrivesChanged $snapshot $drives) 'Slow fixed disk became ready.'
        $snapshot = Get-DriveSnapshot -Drives $drives
        $ssd.Name = 'S:\'
        Assert-True (Test-DrivesChanged $snapshot $drives) 'A letter was reassigned.'
    }
    Invoke-Test 'Filter real system drive, VTOYEFI and unsupported types; keep Fixed data volumes' {
        $script:SystemRoot = 'D:\'
        $snapshot = Get-DriveSnapshot -Drives @(
            (New-TestDrive 'D:\' 'Windows' 'Fixed'),
            (New-TestDrive 'C:\' 'Data' 'Fixed'),
            (New-TestDrive 'Q:\' 'Backup'),
            (New-TestDrive 'R:\' 'VTOYEFI'),
            (New-TestDrive 'S:\' 'Share' 'Network'),
            (New-TestDrive 'T:\' 'Disc' 'CDRom')
        )
        Assert-True $snapshot.Available 'Enumeration should succeed.'
        Assert-Equal 'Excluded' $snapshot.Drives['D:\'].State 'The actual system drive must be excluded.'
        Assert-Equal 'Active' $snapshot.Drives['C:\'].State 'Non-system Fixed volumes must remain supported.'
        Assert-Equal 'Active' $snapshot.Drives['Q:\'].State 'Removable storage must be included.'
        foreach ($root in @('R:\', 'S:\', 'T:\')) {
            Assert-Equal 'Excluded' $snapshot.Drives[$root].State ('Unexpected included root ' + $root)
        }
    }
    Invoke-Test 'A drive becoming ready is retried and its readiness count resets' {
        $drive = New-TestDrive 'Q:\' 'Backup' 'Removable' $false
        Assert-Equal 'Unknown' (Get-DriveSnapshot -Drives @($drive)).Drives['Q:\'].State 'First read should defer.'
        Assert-Equal 'Unknown' (Get-DriveSnapshot -Drives @($drive)).Drives['Q:\'].State 'Second read should defer.'
        Assert-Equal 'Excluded' (Get-DriveSnapshot -Drives @($drive)).Drives['Q:\'].State 'Persistently empty media should be excluded.'
        $drive.IsReady = $true
        Assert-Equal 'Active' (Get-DriveSnapshot -Drives @($drive)).Drives['Q:\'].State 'Ready media must recover.'
        $drive.IsReady = $false
        Assert-Equal 'Unknown' (Get-DriveSnapshot -Drives @($drive)).Drives['Q:\'].State 'A new readiness failure gets a fresh retry.'
    }
    Invoke-Test 'Transient label read failure remains unknown instead of disconnected' {
        $drive = New-TestDrive 'Q:\' 'Backup'
        $drive | Add-Member -MemberType ScriptMethod -Name get_VolumeLabel -Value { throw 'Injected label read failure.' } -Force
        $snapshot = Get-DriveSnapshot -Drives @($drive)
        Assert-Equal 'Unknown' $snapshot.Drives['Q:\'].State 'Read failures must not cause removal.'
    }
    Invoke-Test 'Real DriveInfo enumeration succeeds read-only and excludes the system drive' {
        $script:SystemRoot = [IO.Path]::GetPathRoot($env:WINDIR).ToUpperInvariant()
        $snapshot = Get-DriveSnapshot
        Assert-True $snapshot.Available 'Real enumeration should succeed.'
        Assert-Equal 'Excluded' $snapshot.Drives[$script:SystemRoot].State 'The running system drive must be excluded.'
    }
    Invoke-Test 'Volume labels produce bounded legal filenames with useful defaults' {
        $label = Get-SafeLabel ('  A:B/C?*<>|" ' + ('z' * 100) + '. ')
        Assert-True ($label.Length -le 80) 'Labels must be bounded.'
        Assert-True ($label -notmatch '[\x00-\x1f<>:"/\\|?*]') 'Filename must not contain illegal characters.'
        Assert-Equal 'Unidad' (Get-SafeLabel ' ... ') 'An empty normalized label needs a default.'
        Assert-Equal 'Backup [2026]' (Get-SafeLabel 'Backup [2026]') 'Legal brackets must remain intact.'
    }
    Invoke-Test 'Create one owned shortcut with working explorer arguments and retain it on no-op reconciliation' {
        $snapshot = New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } }
        Assert-True (Invoke-Reconcile $snapshot) 'Creation should succeed.'
        Assert-Equal 1 @($script:Records).Count 'One manifest record expected.'
        Assert-Equal 1 @(Get-TestLinks).Count 'One shortcut expected.'
        $record = $script:Records[0]
        Assert-True (Test-OwnedShortcut $record) 'Created shortcut must prove ownership.'
        $before = Get-TestHash $record.Path
        Assert-True (Invoke-Reconcile $snapshot) 'No-op reconciliation should succeed.'
        Assert-Equal $before (Get-TestHash $record.Path) 'Unchanged drives must not rewrite the shortcut.'
        $shortcut = $script:TestShell.CreateShortcut($record.Path)
        try {
            Assert-Equal 'Q:\' $shortcut.Arguments 'Explorer arguments must use a single root backslash.'
            Assert-True ($shortcut.IconLocation -match 'imageres\.dll,-35$') 'Expected icon must be retained.'
        }
        finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shortcut) }
    }
    Invoke-Test 'Colliding user shortcuts are preserved through connection and disconnection' {
        $foreign = Join-Path $script:Desktop 'Backup (Q).lnk'
        Write-TestShortcut $foreign 'Q:\'
        $foreignHash = Get-TestHash $foreign
        Assert-True (Invoke-Reconcile (New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } })) 'Connection should succeed.'
        Assert-Equal 2 @(Get-TestLinks).Count 'A separate owned shortcut must be created.'
        Assert-True ($script:Records[0].Path -ne $foreign) 'The user filename must not be claimed.'
        Assert-True (Invoke-Reconcile (New-TestSnapshot)) 'Disconnection should succeed.'
        Assert-Equal 1 @(Get-TestLinks).Count 'Only the user shortcut should remain.'
        Assert-Equal $foreignHash (Get-TestHash $foreign) 'User shortcut bytes must be preserved.'
    }
    Invoke-Test 'Bracketed filenames are deleted literally without touching wildcard matches' {
        $foreign = Join-Path $script:Desktop 'Backup 2 (Q).lnk'
        Write-TestShortcut $foreign 'R:\'
        $hash = Get-TestHash $foreign
        Assert-True (Invoke-Reconcile (New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup [2]' } })) 'Creation should succeed.'
        $owned = $script:Records[0].Path
        Assert-True (Test-Path -LiteralPath $owned) 'Bracketed owned path must exist.'
        Assert-True (Invoke-Reconcile (New-TestSnapshot)) 'Removal should succeed.'
        Assert-True (-not (Test-Path -LiteralPath $owned)) 'The exact bracketed path must be removed.'
        Assert-Equal $hash (Get-TestHash $foreign) 'A wildcard-like sibling must survive.'
    }
    Invoke-Test 'An edited owned shortcut becomes user-owned and is not deleted' {
        Assert-True (Invoke-Reconcile (New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } })) 'Creation should succeed.'
        $record = $script:Records[0]
        Write-TestShortcut $record.Path 'R:\' ('WinSlim.USBLinker:' + $record.Token)
        $editedHash = Get-TestHash $record.Path
        Assert-True (-not (Test-OwnedShortcut $record)) 'A changed file hash must invalidate ownership.'
        Assert-True (Invoke-Reconcile (New-TestSnapshot)) 'Reconciliation should safely forget a changed shortcut.'
        Assert-Equal $editedHash (Get-TestHash $record.Path) 'Edited shortcut must survive unchanged.'
        Assert-Equal 0 @($script:Records).Count 'Changed shortcut must no longer be tracked.'
    }
    Invoke-Test 'Matching marker and hash alone cannot authorize a changed target' {
        Assert-True (Invoke-Reconcile (New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } })) 'Creation should succeed.'
        $record = $script:Records[0]
        Write-TestShortcut $record.Path 'R:\' ('WinSlim.USBLinker:' + $record.Token)
        $record.Hash = Get-TestHash $record.Path
        Assert-True (-not (Test-OwnedShortcut $record)) 'The actual shortcut arguments must match the tracked root.'
        Assert-True (Remove-OwnedShortcut $record) 'Foreign shortcut should be forgotten.'
        Assert-True (Test-Path -LiteralPath $record.Path) 'A target mismatch must never be deleted.'
    }
    Invoke-Test 'First empty reconciliation cleans persisted disconnected shortcuts' {
        $path = Join-Path $script:Desktop 'Old (Q).lnk'
        [void](New-ManagedShortcut $path 'Q:\' 'Old')
        $script:Records = @(Read-State)
        Assert-Equal 1 $script:Records.Count 'Record must load after a simulated restart.'
        Assert-True (Invoke-Reconcile (New-TestSnapshot)) 'Initial empty reconciliation must run cleanup.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'Disconnected shortcut must be removed on the first pass.'
        Assert-Equal 0 @(Read-State).Count 'Removal must be persisted.'
    }
    Invoke-Test 'Failed manifest write prevents publication and is retried with an unchanged drive set' {
        $goodStatePath = $script:StatePath
        $script:StatePath = Join-Path $script:StateDirectory 'missing\state.json'
        $snapshot = New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } }
        Assert-True (-not (Invoke-Reconcile $snapshot)) 'Failed persistence should request retry.'
        Assert-True $script:NeedsRetry 'Retry flag must be set.'
        Assert-Equal 0 @(Get-TestLinks).Count 'No untracked desktop shortcut may be published.'
        Assert-Equal 0 @($script:Records).Count 'Failed creation must restore in-memory records.'
        $script:StatePath = $goodStatePath
        Assert-True (Invoke-Reconcile $snapshot) 'The identical snapshot must be retried successfully.'
        Assert-Equal 1 @(Get-TestLinks).Count 'Retry must produce exactly one shortcut.'
    }
    Invoke-Test 'Locked shortcut deletion retains its manifest record until a later retry succeeds' {
        Assert-True (Invoke-Reconcile (New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } })) 'Creation should succeed.'
        $path = $script:Records[0].Path
        $handle = [IO.File]::Open($path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
        try {
            Assert-True (-not (Invoke-Reconcile (New-TestSnapshot))) 'Sharing violation must request retry.'
            Assert-Equal 1 @($script:Records).Count 'Failed deletion must retain ownership evidence.'
            Assert-True (Test-Path -LiteralPath $path) 'Locked shortcut must still exist.'
        }
        finally { $handle.Dispose() }
        Assert-True (Invoke-Reconcile (New-TestSnapshot)) 'Removal must recover without another drive event.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'Shortcut must be removed after the lock is released.'
        Assert-Equal 0 @(Read-State).Count 'Successful retry must persist removal.'
    }
    Invoke-Test 'Unreadable ownership evidence is retried without forgetting or duplicating a shortcut' {
        $snapshot = New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } }
        Assert-True (Invoke-Reconcile $snapshot) 'Creation should succeed.'
        $path = $script:Records[0].Path
        $handle = [IO.File]::Open($path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::None)
        try {
            Assert-True (-not (Invoke-Reconcile $snapshot)) 'Unreadable active shortcut must request retry.'
            Assert-Equal 1 @($script:Records).Count 'Unreadable shortcut must stay tracked.'
            Assert-Equal 1 @(Get-TestLinks).Count 'Unreadable shortcut must not cause a duplicate.'
            Assert-True (-not (Invoke-Reconcile (New-TestSnapshot))) 'Unreadable disconnected shortcut must also request retry.'
            Assert-Equal 1 @($script:Records).Count 'Ownership evidence must survive temporary read failures.'
        }
        finally { $handle.Dispose() }
        Assert-True (Invoke-Reconcile (New-TestSnapshot)) 'Removal must recover after ownership can be read.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'Shortcut must be removed after recovery.'
    }
    Invoke-Test 'Unknown drive and failed enumeration preserve links; confirmed absence removes them' {
        Assert-True (Invoke-Reconcile (New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } })) 'Creation should succeed.'
        $path = $script:Records[0].Path
        Assert-True (-not (Invoke-Reconcile (New-TestSnapshot @{ 'Q:\' = @{ State = 'Unknown'; Label = '' } }))) 'Unknown drive must request retry.'
        Assert-True (Test-Path -LiteralPath $path) 'Unknown drive must retain shortcut.'
        Assert-True (-not (Invoke-Reconcile (New-TestSnapshot -Available $false))) 'Failed enumeration must request retry.'
        Assert-True (Test-Path -LiteralPath $path) 'Enumeration failure must retain shortcut.'
        Assert-True (Invoke-Reconcile (New-TestSnapshot)) 'Confirmed absence should reconcile.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'Confirmed absence must remove shortcut.'
    }
    Invoke-Test 'Renamed volume preserves its old link until the new link has been committed' {
        Assert-True (Invoke-Reconcile (New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Old' } })) 'Creation should succeed.'
        $oldPath = $script:Records[0].Path
        $snapshot = New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'New' } }
        $goodStatePath = $script:StatePath
        $script:StatePath = Join-Path $script:StateDirectory 'missing\state.json'
        Assert-True (-not (Invoke-Reconcile $snapshot)) 'Failed replacement should request retry.'
        Assert-True (Test-Path -LiteralPath $oldPath) 'Failed replacement must preserve the working old shortcut.'
        $script:StatePath = $goodStatePath
        Assert-True (Invoke-Reconcile $snapshot) 'Replacement should recover.'
        Assert-True (-not (Test-Path -LiteralPath $oldPath)) 'Old link is removable only after successful replacement.'
        Assert-Equal 1 @(Get-TestLinks).Count 'Exactly one link should remain.'
        Assert-True ([IO.Path]::GetFileName($script:Records[0].Path) -eq 'New (Q).lnk') 'Renamed label must appear.'
    }
    Invoke-Test 'Persisted ownership survives restart and does not create duplicates' {
        $snapshot = New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } }
        Assert-True (Invoke-Reconcile $snapshot) 'Creation should succeed.'
        $hash = Get-TestHash $script:Records[0].Path
        Save-State
        $script:Records = @()
        $script:Records = @(Read-State)
        Assert-Equal 1 $script:Records.Count 'One persisted record must reload.'
        Assert-True (Test-OwnedShortcut $script:Records[0]) 'Reloaded evidence must authenticate the shortcut.'
        Assert-True (Invoke-Reconcile $snapshot) 'Restart reconciliation should succeed.'
        Assert-Equal 1 @(Get-TestLinks).Count 'Restart must not duplicate links.'
        Assert-Equal $hash (Get-TestHash $script:Records[0].Path) 'Restart must not rewrite links.'
    }
    Invoke-Test 'Manifest rejects paths outside the desktop and duplicate records' {
        Assert-True (Invoke-Reconcile (New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } })) 'Creation should succeed.'
        $valid = $script:Records[0]
        $outside = Join-Path $script:StateDirectory 'foreign.lnk'
        Write-TestShortcut $outside 'R:\'
        $outsideHash = Get-TestHash $outside
        $invalid = [pscustomobject]@{ Path = $outside; Root = 'R:\'; Label = 'Foreign'; Token = [guid]::NewGuid().ToString(); Hash = $outsideHash }
        Write-AtomicJson $script:StatePath @{ Version = '24.0'; Records = @($valid, $valid, $invalid) }
        $script:Records = @(Read-State)
        Assert-Equal 1 $script:Records.Count 'Only one valid unique record should load.'
        Assert-True (Invoke-Reconcile (New-TestSnapshot)) 'Valid disconnected record should be removed.'
        Assert-Equal $outsideHash (Get-TestHash $outside) 'Out-of-scope files must never be deleted.'
    }
    Invoke-Test 'A filename claimed during publication is never overwritten and recovers on retry' {
        $script:RacePath = Join-Path $script:Desktop 'Backup (Q).lnk'
        $script:OriginalSaveState = (Get-Item Function:\Save-State).ScriptBlock
        try {
            function script:Save-State {
                & $script:OriginalSaveState
                if (-not (Test-Path -LiteralPath $script:RacePath)) {
                    Write-TestShortcut $script:RacePath 'R:\'
                    $script:RaceHash = Get-TestHash $script:RacePath
                }
            }
            $snapshot = New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } }
            Assert-True (-not (Invoke-Reconcile $snapshot)) 'Publication collision must request retry.'
            Assert-Equal $script:RaceHash (Get-TestHash $script:RacePath) 'Publication must not overwrite another writer.'
        }
        finally { Set-Item -LiteralPath Function:\script:Save-State -Value $script:OriginalSaveState }
        $script:Records = @(Read-State)
        Assert-True (Invoke-Reconcile $snapshot) 'Restart after failed publication must recover.'
        Assert-Equal $script:RaceHash (Get-TestHash $script:RacePath) 'Foreign collision must survive recovery.'
        Assert-Equal 2 @(Get-TestLinks).Count 'Recovery must create one additional owned link.'
        Assert-Equal 1 @($script:Records).Count 'Only the successfully published link should remain tracked.'
    }
    Invoke-Test 'A shortcut deleted while its drive stays connected returns only after reconnection' {
        $snapshot = New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } }
        Assert-True (Invoke-Reconcile $snapshot) 'Creation should succeed.'
        $path = $script:Records[0].Path
        Remove-Item -LiteralPath $path -Force
        Assert-True (Invoke-Reconcile $snapshot) 'Reconciliation after a user deletion should succeed.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'A user deletion must be respected while the drive stays connected.'
        Assert-True (Invoke-Reconcile $snapshot) 'The periodic full pass should succeed.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'The periodic full pass must not undo a user deletion.'
        Assert-True (Invoke-Reconcile (New-TestSnapshot)) 'Disconnection should succeed.'
        Assert-Equal 0 @($script:Records).Count 'Disconnection must forget the deleted shortcut.'
        Assert-True (Invoke-Reconcile $snapshot) 'Reconnection should succeed.'
        Assert-True (Test-Path -LiteralPath $path) 'Reconnection must restore the shortcut.'
    }
    Invoke-Test 'A restarted monitor restores a missing shortcut for a connected drive' {
        $snapshot = New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } }
        Assert-True (Invoke-Reconcile $snapshot) 'Creation should succeed.'
        $path = $script:Records[0].Path
        Remove-Item -LiteralPath $path -Force
        $script:Published = @{}
        $script:Records = @(Read-State)
        Assert-True (Invoke-Reconcile $snapshot) 'Restart reconciliation should succeed.'
        Assert-True (Test-OwnedShortcut $script:Records[0]) 'A new session must publish the shortcut again.'
        Assert-Equal 1 @(Get-TestLinks).Count 'Restoration must not duplicate links.'
    }
    Invoke-Test 'Unmarked v23.3 shortcuts are migrated once; look-alikes and later copies survive' {
        $legacy = Join-Path $script:Desktop 'Backup (Q).lnk'
        $legacyUnlabeled = Join-Path $script:Desktop 'Unidad  (R).lnk'
        Write-LegacyShortcut $legacy 'Q:\'
        Write-LegacyShortcut $legacyUnlabeled 'R:\'
        $lookalikes = @{
            (Join-Path $script:Desktop 'Described (S).lnk') = @{ Arguments = 'S:\'; Description = 'Mine' }
            (Join-Path $script:Desktop 'Folder (T).lnk') = @{ Arguments = 'T:\Games' }
            (Join-Path $script:Desktop 'Mismatch (U).lnk') = @{ Arguments = 'V:\' }
            (Join-Path $script:Desktop 'Icon (W).lnk') = @{ Arguments = 'W:\'; Icon = 'shell32.dll,8' }
            (Join-Path $script:Desktop 'NoLetter.lnk') = @{ Arguments = 'X:\' }
        }
        $hashes = @{}
        foreach ($path in $lookalikes.Keys) {
            $options = $lookalikes[$path]
            $icon = if ($options.Icon) { $options.Icon } else { 'imageres.dll,-35' }
            Write-LegacyShortcut $path $options.Arguments $icon ([string]$options.Description)
            $hashes[$path] = Get-TestHash $path
        }
        Assert-True (Invoke-Reconcile (New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } })) 'Migration pass should succeed.'
        Assert-True (-not (Test-Path -LiteralPath $legacyUnlabeled)) 'A stale v23.3 shortcut must be removed.'
        Assert-Equal $legacy $script:Records[0].Path 'The connected drive must reclaim its original name, not a [USBLinker] duplicate.'
        Assert-True (Test-OwnedShortcut $script:Records[0]) 'The reclaimed name must hold an owned shortcut.'
        foreach ($path in $hashes.Keys) { Assert-Equal $hashes[$path] (Get-TestHash $path) ('Look-alike must survive: ' + $path) }
        Assert-True (Test-Path -LiteralPath (Join-Path $script:StateDirectory 'legacy-v23.done')) 'Migration must run only once.'
        $later = Join-Path $script:Desktop 'Later (Y).lnk'
        Write-LegacyShortcut $later 'Y:\'
        Assert-True (Invoke-Reconcile (New-TestSnapshot)) 'Later reconciliation should succeed.'
        Assert-True (Test-Path -LiteralPath $later) 'A matching shortcut created after migration belongs to the user.'
    }
    Invoke-Test 'Unchanged shortcuts skip re-hashing, but removal always re-verifies ownership' {
        $snapshot = New-TestSnapshot @{ 'Q:\' = @{ State = 'Active'; Label = 'Backup' } }
        Assert-True (Invoke-Reconcile $snapshot) 'Creation should succeed.'
        Assert-True (Invoke-Reconcile $snapshot) 'Steady-state pass should succeed.'
        $record = $script:Records[0]
        Assert-True $script:Stamps.ContainsKey($record.Path + '|' + $record.Token) 'A verified shortcut must be stamped.'
        # Same size and timestamp, different bytes: only a full check can notice.
        $written = [IO.File]::GetLastWriteTimeUtc($record.Path)
        $bytes = [IO.File]::ReadAllBytes($record.Path)
        $bytes[$bytes.Length - 1] = $bytes[$bytes.Length - 1] -bxor 0xFF
        [IO.File]::WriteAllBytes($record.Path, $bytes)
        [IO.File]::SetLastWriteTimeUtc($record.Path, $written)
        $tampered = Get-TestHash $record.Path
        Assert-True (Test-KnownShortcut $record) 'An unchanged stamp is trusted while the drive is connected.'
        Assert-True (Invoke-Reconcile (New-TestSnapshot)) 'Disconnection should succeed.'
        Assert-Equal $tampered (Get-TestHash $record.Path) 'Removal must re-verify and keep a file whose bytes changed.'
        [IO.File]::SetLastWriteTimeUtc($record.Path, $written.AddSeconds(5))
        $script:Stamps[$record.Path + '|' + $record.Token] = 'stale'
        Assert-True (-not (Test-KnownShortcut $record)) 'A changed stamp must force a full verification.'
    }
    Invoke-Test 'Startup cleanup removes only interrupted-write leftovers' {
        $ours = @(
            ([guid]::NewGuid().ToString('D') + '.lnk'),
            ('state.json.' + [guid]::NewGuid().ToString('N') + '.tmp'),
            ('ready.json.' + [guid]::NewGuid().ToString('N') + '.tmp'))
        $keep = @('state.json', 'monitor.log', 'notes.lnk', 'state.json.tmp', 'legacy-v23.done')
        foreach ($name in ($ours + $keep)) { [IO.File]::WriteAllText((Join-Path $script:StateDirectory $name), 'x') }
        Clear-StaleTemporaryFiles
        foreach ($name in $ours) { Assert-True (-not (Test-Path -LiteralPath (Join-Path $script:StateDirectory $name))) ('Leftover must be removed: ' + $name) }
        foreach ($name in $keep) { Assert-True (Test-Path -LiteralPath (Join-Path $script:StateDirectory $name)) ('Unrelated file must survive: ' + $name) }
    }
    Invoke-Test 'Monitor avoids forced GC and working-set trimming and scopes event cleanup' {
        Assert-True ($monitorLiteral.Value -notmatch 'SetProcessWorkingSetSize|GC\]::Collect') 'Routine forced memory trimming must be absent.'
        $unregisterCalls = @($monitorAst.FindAll({
            param($node)
            $node -is [Management.Automation.Language.CommandAst] -and $node.GetCommandName() -eq 'Unregister-Event'
        }, $true))
        Assert-True ($unregisterCalls.Count -gt 0) 'The monitor should dispose its event subscription.'
        foreach ($call in $unregisterCalls) {
            Assert-True ($call.Extent.Text -match '-SourceIdentifier\s+\$sourceIdToRemove\b') 'Event cleanup must target only the monitor subscription.'
        }
    }
    Invoke-Test 'A scheduler launch rejection is reported before waiting for a process' {
        $startSessions = $installerAst.EndBlock.Statements | Where-Object {
            $_ -is [Management.Automation.Language.FunctionDefinitionAst] -and $_.Name -eq 'Start-USBLinkerSessions'
        }
        . ([scriptblock]::Create($startSessions.Extent.Text))
        function Get-CimInstance { [pscustomobject]@{ SessionId = 1 } }
        function Invoke-CimMethod { [pscustomobject]@{ ReturnValue = 0; Sid = 'S-1-5-21-1' } }
        function Get-USBLinkerProcess { throw 'Polling should not start after a rejected launch.' }
        $messages = New-Object 'System.Collections.Generic.List[string]'
        function Write-InstallLog($Status, $Message) { $messages.Add($Message) }
        $task = [pscustomobject]@{}
        $task | Add-Member -MemberType ScriptMethod -Name RunEx -Value { throw 'Injected launch rejection.' }

        Assert-Equal 'LaunchFailed' (Start-USBLinkerSessions $task 'native') 'A rejected start must let the installer try its fallback.'
        Assert-True (($messages -join ' ') -match 'Injected launch rejection') 'The underlying error must be logged.'
    }

    if ($script:TestFailures.Count -gt 0) {
        throw ('{0} test(s) failed; {1} passed.' -f $script:TestFailures.Count, $script:TestPassed)
    }
    Write-Host ('All {0} isolated tests passed.' -f $script:TestPassed) -ForegroundColor Green
}
finally {
    if ($null -ne $script:TestShell) {
        [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($script:TestShell)
    }
    if ($script:TestRoot -and (Test-Path -LiteralPath $script:TestRoot)) {
        $resolvedTestRoot = [IO.Path]::GetFullPath($script:TestRoot)
        $resolvedTempBase = $script:TestTempBase.TrimEnd('\') + '\'
        if (-not $resolvedTestRoot.StartsWith($resolvedTempBase, [StringComparison]::OrdinalIgnoreCase) -or
            [IO.Path]::GetFileName($resolvedTestRoot) -notmatch '^\.tmp-usblinker-[0-9a-f]{32}$') {
            throw 'Refusing to clean up a path outside the isolated test directory.'
        }
        Remove-Item -LiteralPath $resolvedTestRoot -Recurse -Force
    }
}
