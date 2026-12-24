#requires -Version 5.1
<#
Run: powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\Tests\USBLinker\Test-USBLinkerNative.ps1
Lives outside WSCore so it never ships in the image.
Tests the native monitor (USBLinker\USBLinker.cs) with the scenarios of Test-USBLinker.ps1,
plus manifest interoperability with the PowerShell fallback monitor embedded in the installer
and checks on the committed payload binary. The source is compiled in memory; the shipped
USBLinker.exe is inspected but never run. All shortcut and manifest writes are confined to a
fresh directory under %TEMP%. No scheduled task, process, registry, or real Desktop is changed.
#>
[CmdletBinding()]
param(
    [string]$SourcePath,
    [string]$InstallerPath,
    [string]$BinaryPath
)

$ErrorActionPreference = 'Stop'
# Windows PowerShell 5.1 leaves $PSScriptRoot empty in param() defaults.
if (-not $SourcePath) { $SourcePath = Join-Path $PSScriptRoot '..\..\USBLinker\USBLinker.cs' }
if (-not $InstallerPath) { $InstallerPath = Join-Path $PSScriptRoot '..\..\WSCore\Components\Hooks\USBLinker\StorageLinker_Install.ps1' }
if (-not $BinaryPath) { $BinaryPath = Join-Path $PSScriptRoot '..\..\WSCore\Components\Hooks\USBLinker\USBLinker.exe' }
$script:TestTempBase = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$script:TestFailures = New-Object 'System.Collections.Generic.List[string]'
$script:TestPassed = 0
$script:TestSkipped = 0
$script:SkipReason = $null
$script:TestIndex = 0
$script:TestRoot = $null
$script:TestShell = $null
$script:Monitors = New-Object 'System.Collections.Generic.List[object]'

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
function New-Monitor {
    param([string]$TypeName = 'WinSlim.USBLinker.Monitor')
    $monitor = New-Object -TypeName $TypeName -ArgumentList $script:Desktop, $script:StateDirectory
    $monitor.SystemRoot = 'C:\'
    $script:Monitors.Add($monitor)
    return $monitor
}
function Get-ActiveEntry([string]$Label) { return @{ State = 'Active'; Label = $Label } }
function New-Snapshot {
    param([hashtable]$Drives = @{}, [bool]$Available = $true)
    $snapshot = New-Object WinSlim.USBLinker.DriveSnapshot
    $snapshot.Available = $Available
    foreach ($root in $Drives.Keys) {
        $snapshot.Drives[$root] = New-Object WinSlim.USBLinker.DriveEntry -ArgumentList $Drives[$root].State, $Drives[$root].Label
    }
    return $snapshot
}
function New-Drive {
    param([string]$Root, [string]$Label, [string]$Type = 'Removable', [bool]$Ready = $true)
    return New-Object WinSlim.USBLinker.Tests.FakeDrive -ArgumentList $Root, $Label, $Type, $Ready
}
function Get-Snapshot {
    param($Monitor, [object[]]$Drives)
    $list = New-Object 'System.Collections.Generic.List[WinSlim.USBLinker.DriveSource]'
    foreach ($drive in $Drives) { $list.Add($drive) }
    return $Monitor.GetDriveSnapshot($list)
}
function ConvertTo-RecordObject($Record) {
    return [pscustomobject]@{ Path = $Record.Path; Root = $Record.Root; Label = $Record.Label; Token = $Record.Token; Hash = $Record.Hash }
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
    # State of the PowerShell fallback monitor, for the interoperability cases.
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
    $script:SkipReason = $null
}
function Invoke-Test {
    param([string]$Name, [scriptblock]$Body)
    try {
        Initialize-TestCase
        & $Body
        if ($script:SkipReason) {
            $script:TestSkipped++
            Write-Host ('SKIP {0}: {1}' -f $Name, $script:SkipReason) -ForegroundColor Yellow
        }
        else {
            $script:TestPassed++
            Write-Host ('PASS {0}' -f $Name) -ForegroundColor Green
        }
    }
    catch {
        $message = '{0}: {1}' -f $Name, $_.Exception.Message
        $script:TestFailures.Add($message)
        Write-Host ('FAIL {0}' -f $message) -ForegroundColor Red
        Write-Host $_.ScriptStackTrace
    }
    finally {
        foreach ($monitor in $script:Monitors) { $monitor.Dispose() }
        $script:Monitors.Clear()
    }
}

try {
    # The native monitor, compiled with the same C# 5 compiler that builds the payload.
    Add-Type -Path @((Resolve-Path -LiteralPath $SourcePath).Path, (Join-Path $PSScriptRoot 'NativeTestSupport.cs'))

    # The PowerShell fallback monitor, loaded from the installer exactly as Test-USBLinker.ps1 does.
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
    Assert-True ($null -ne $monitorAssignment) 'Installer must contain its fallback monitor source.'
    $monitorLiteral = $monitorAssignment.Right.Find({
        param($node)
        $node -is [Management.Automation.Language.StringConstantExpressionAst] -and
        $node.StringConstantType -eq 'SingleQuotedHereString'
    }, $true)
    $monitorTokens = $null
    $monitorErrors = $null
    $monitorAst = [Management.Automation.Language.Parser]::ParseInput($monitorLiteral.Value, [ref]$monitorTokens, [ref]$monitorErrors)
    Assert-Equal 0 @($monitorErrors).Count 'Embedded fallback monitor syntax must be valid.'
    $functionSource = ($monitorAst.EndBlock.Statements | Where-Object {
        $_ -is [Management.Automation.Language.FunctionDefinitionAst]
    } | ForEach-Object { $_.Extent.Text }) -join [Environment]::NewLine
    . ([scriptblock]::Create($functionSource))

    $script:TestRoot = Join-Path $script:TestTempBase ('.tmp-usblinker-' + [guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($script:TestRoot)
    $script:TestShell = New-Object -ComObject WScript.Shell

    # ---- Scenarios shared with Test-USBLinker.ps1 -------------------------------------------

    Invoke-Test 'Native and fallback deadlines agree over an idle hour, bursts, resume and failures' {
        $plan = New-MonitorSchedule
        $native = New-Object WinSlim.USBLinker.MonitorSchedule
        $checks = 0
        $fullCount = 0
        for ($now = 0L; $now -le 3600000; $now = $native.NextDue) {
            $full = $now -ge $native.NextFull
            if ($now) { $checks++; if ($full) { $fullCount++ } }
            $native.Completed($now, $full, $true)
            Complete-MonitorCheck $plan $now $full $true $true
            Assert-Equal $plan.Probe $native.NextProbe 'Idle probe deadline mismatch.'
            Assert-Equal $plan.Full $native.NextFull 'Full deadline mismatch.'
        }
        Assert-Equal 60 $checks 'A full check must replace a simultaneous probe.'
        Assert-Equal 12 $fullCount 'Five-minute reconciliation.'
        foreach ($time in 3600100,3600400) {
            $native.Changed($time, $false)
            Set-MonitorChange $plan $time $false
        }
        Assert-Equal 3600600 $native.NextDue 'Keep the earliest debounce deadline.'
        foreach ($success in @($false,$false,$false,$false,$false,$false,$false,$true,$true,$true)) {
            $now = $native.NextDue
            $full = $now -ge $native.NextFull
            $native.Completed($now, $full, $success)
            Complete-MonitorCheck $plan $now $full $success $true
            Assert-Equal $plan.Probe $native.NextProbe 'Settling or retry deadline mismatch.'
            Assert-Equal $plan.Full $native.NextFull 'Recovery deadline mismatch.'
        }
        Assert-Equal 60000 ($native.NextDue - $now) 'Return to idle after stabilization.'
        $native.Changed($now + 5, $true)
        Assert-Equal ($now + 5) $native.NextDue 'Resume must request a full pass now.'
    }
    Invoke-Test 'Only volume notifications and automatic resume reach the native schedule' {
        # Invoke this test instance's own procedure. No messages are broadcast to Windows.
        $type = [WinSlim.USBLinker.Monitor].Assembly.GetType('WinSlim.USBLinker.DeviceWindow')
        $proc = $type.GetMethod('WindowProcedure', [Reflection.BindingFlags]'Static,NonPublic')
        $window = [Activator]::CreateInstance($type)
        $data = [Runtime.InteropServices.Marshal]::AllocHGlobal(20)
        try {
            [Runtime.InteropServices.Marshal]::WriteInt32($data, 0, 20)
            [Runtime.InteropServices.Marshal]::WriteInt32($data, 4, 5)
            [void]$proc.Invoke($null, @([IntPtr]::Zero, [uint32]0x219, [IntPtr]0x8000, $data))
            Assert-True (-not $window.TakeVolumeChange()) 'An unrelated interface is not a storage event.'
            [Runtime.InteropServices.Marshal]::WriteInt32($data, 4, 2)
            foreach ($code in 0x8000,0x8004) {
                [void]$proc.Invoke($null, @([IntPtr]::Zero, [uint32]0x219, [IntPtr]$code, $data))
                Assert-True ($window.TakeVolumeChange()) 'Volume arrival and removal must wake the monitor.'
                Assert-True (-not $window.TakeVolumeChange()) 'A consumed signal must not retrigger.'
            }
            [void]$proc.Invoke($null, @([IntPtr]::Zero, [uint32]0x218, [IntPtr]18, [IntPtr]::Zero))
            Assert-True $window.Resumed 'Automatic resume must wake the monitor.'
        } finally {
            [Runtime.InteropServices.Marshal]::FreeHGlobal($data)
            $window.Dispose()
        }
    }
    Invoke-Test 'Native probes notice missed SD changes and late fixed drives without a new letter' {
        $m = New-Monitor
        $sd = New-Drive 'Q:\' 'SD' 'Removable' $false
        $ssd = New-Drive 'R:\' 'Storage' 'Fixed' $false
        $drives = New-Object 'System.Collections.Generic.List[WinSlim.USBLinker.DriveSource]'
        $drives.Add($sd)
        $drives.Add($ssd)
        1..3 | ForEach-Object { $snapshot = $m.GetDriveSnapshot($drives) }
        Assert-True (-not [WinSlim.USBLinker.Monitor]::DrivesChanged($snapshot, $drives)) 'Empty reader is stable.'
        $sd.Ready = $true
        Assert-True ([WinSlim.USBLinker.Monitor]::DrivesChanged($snapshot, $drives)) 'An SD card was inserted.'
        $snapshot = $m.GetDriveSnapshot($drives)
        $sd.Ready = $false
        Assert-True ([WinSlim.USBLinker.Monitor]::DrivesChanged($snapshot, $drives)) 'An SD card was removed.'
        $sd.Ready = $true
        $ssd.Ready = $true
        Assert-True ([WinSlim.USBLinker.Monitor]::DrivesChanged($snapshot, $drives)) 'SSD is now ready.'
        $snapshot = $m.GetDriveSnapshot($drives)
        $drives[1] = New-Drive 'S:\' 'Storage' 'Fixed'
        Assert-True ([WinSlim.USBLinker.Monitor]::DrivesChanged($snapshot, $drives)) 'Letter changed.'
    }
    Invoke-Test 'Filter real system drive, VTOYEFI and unsupported types; keep Fixed data volumes' {
        $m = New-Monitor
        $m.SystemRoot = 'D:\'
        $snapshot = Get-Snapshot $m @(
            (New-Drive 'D:\' 'Windows' 'Fixed'),
            (New-Drive 'C:\' 'Data' 'Fixed'),
            (New-Drive 'Q:\' 'Backup'),
            (New-Drive 'R:\' 'VTOYEFI'),
            (New-Drive 'S:\' 'Share' 'Network'),
            (New-Drive 'T:\' 'Disc' 'CDRom')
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
        $m = New-Monitor
        $drive = New-Drive 'Q:\' 'Backup' 'Removable' $false
        Assert-Equal 'Unknown' (Get-Snapshot $m @($drive)).Drives['Q:\'].State 'First read should defer.'
        Assert-Equal 'Unknown' (Get-Snapshot $m @($drive)).Drives['Q:\'].State 'Second read should defer.'
        Assert-Equal 'Excluded' (Get-Snapshot $m @($drive)).Drives['Q:\'].State 'Persistently empty media should be excluded.'
        $drive.Ready = $true
        Assert-Equal 'Active' (Get-Snapshot $m @($drive)).Drives['Q:\'].State 'Ready media must recover.'
        $drive.Ready = $false
        Assert-Equal 'Unknown' (Get-Snapshot $m @($drive)).Drives['Q:\'].State 'A new readiness failure gets a fresh retry.'
    }
    Invoke-Test 'Transient label read failure remains unknown instead of disconnected' {
        $m = New-Monitor
        $drive = New-Drive 'Q:\' 'Backup'
        $drive.FailLabel = $true
        Assert-Equal 'Unknown' (Get-Snapshot $m @($drive)).Drives['Q:\'].State 'Read failures must not cause removal.'
    }
    Invoke-Test 'Real DriveInfo enumeration succeeds read-only and excludes the system drive' {
        $m = New-Monitor
        $m.SystemRoot = [IO.Path]::GetPathRoot($env:WINDIR).ToUpperInvariant()
        $snapshot = $m.GetDriveSnapshot()
        Assert-True $snapshot.Available 'Real enumeration should succeed.'
        Assert-Equal 'Excluded' $snapshot.Drives[$m.SystemRoot].State 'The running system drive must be excluded.'
    }
    Invoke-Test 'Volume labels produce bounded legal filenames with useful defaults' {
        $label = [WinSlim.USBLinker.Monitor]::GetSafeLabel('  A:B/C?*<>|" ' + ('z' * 100) + '. ')
        Assert-True ($label.Length -le 80) 'Labels must be bounded.'
        Assert-True ($label -notmatch '[\x00-\x1f<>:"/\\|?*]') 'Filename must not contain illegal characters.'
        Assert-Equal 'Unidad' ([WinSlim.USBLinker.Monitor]::GetSafeLabel(' ... ')) 'An empty normalized label needs a default.'
        Assert-Equal 'Backup [2026]' ([WinSlim.USBLinker.Monitor]::GetSafeLabel('Backup [2026]')) 'Legal brackets must remain intact.'
    }
    Invoke-Test 'Create one owned shortcut with working explorer arguments and retain it on no-op reconciliation' {
        $m = New-Monitor
        $snapshot = New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }
        Assert-True ($m.Reconcile($snapshot)) 'Creation should succeed.'
        Assert-Equal 1 $m.Records.Count 'One manifest record expected.'
        Assert-Equal 1 @(Get-TestLinks).Count 'One shortcut expected.'
        $record = $m.Records[0]
        Assert-True ($m.IsOwnedShortcut($record)) 'Created shortcut must prove ownership.'
        $before = Get-TestHash $record.Path
        Assert-True ($m.Reconcile($snapshot)) 'No-op reconciliation should succeed.'
        Assert-Equal $before (Get-TestHash $record.Path) 'Unchanged drives must not rewrite the shortcut.'
        $shortcut = $script:TestShell.CreateShortcut($record.Path)
        try {
            Assert-Equal 'Q:\' $shortcut.Arguments 'Explorer arguments must use a single root backslash.'
            Assert-True ($shortcut.IconLocation -match 'imageres\.dll,-35$') 'Expected icon must be retained.'
            Assert-Equal ('WinSlim.USBLinker:' + $record.Token) $shortcut.Description 'Ownership marker must match the record.'
        }
        finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shortcut) }
    }
    Invoke-Test 'Colliding user shortcuts are preserved through connection and disconnection' {
        $m = New-Monitor
        $foreign = Join-Path $script:Desktop 'Backup (Q).lnk'
        Write-TestShortcut $foreign 'Q:\'
        $foreignHash = Get-TestHash $foreign
        Assert-True ($m.Reconcile((New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }))) 'Connection should succeed.'
        Assert-Equal 2 @(Get-TestLinks).Count 'A separate owned shortcut must be created.'
        Assert-True ($m.Records[0].Path -ne $foreign) 'The user filename must not be claimed.'
        Assert-True ($m.Reconcile((New-Snapshot))) 'Disconnection should succeed.'
        Assert-Equal 1 @(Get-TestLinks).Count 'Only the user shortcut should remain.'
        Assert-Equal $foreignHash (Get-TestHash $foreign) 'User shortcut bytes must be preserved.'
    }
    Invoke-Test 'Bracketed filenames are deleted literally without touching wildcard matches' {
        $m = New-Monitor
        $foreign = Join-Path $script:Desktop 'Backup 2 (Q).lnk'
        Write-TestShortcut $foreign 'R:\'
        $hash = Get-TestHash $foreign
        Assert-True ($m.Reconcile((New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup [2]') }))) 'Creation should succeed.'
        $owned = $m.Records[0].Path
        Assert-True (Test-Path -LiteralPath $owned) 'Bracketed owned path must exist.'
        Assert-True ($m.Reconcile((New-Snapshot))) 'Removal should succeed.'
        Assert-True (-not (Test-Path -LiteralPath $owned)) 'The exact bracketed path must be removed.'
        Assert-Equal $hash (Get-TestHash $foreign) 'A wildcard-like sibling must survive.'
    }
    Invoke-Test 'An edited owned shortcut becomes user-owned and is not deleted' {
        $m = New-Monitor
        Assert-True ($m.Reconcile((New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }))) 'Creation should succeed.'
        $record = $m.Records[0]
        Write-TestShortcut $record.Path 'R:\' ('WinSlim.USBLinker:' + $record.Token)
        $editedHash = Get-TestHash $record.Path
        Assert-True (-not $m.IsOwnedShortcut($record)) 'A changed file hash must invalidate ownership.'
        Assert-True ($m.Reconcile((New-Snapshot))) 'Reconciliation should safely forget a changed shortcut.'
        Assert-Equal $editedHash (Get-TestHash $record.Path) 'Edited shortcut must survive unchanged.'
        Assert-Equal 0 $m.Records.Count 'Changed shortcut must no longer be tracked.'
    }
    Invoke-Test 'Matching marker and hash alone cannot authorize a changed target' {
        $m = New-Monitor
        Assert-True ($m.Reconcile((New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }))) 'Creation should succeed.'
        $record = $m.Records[0]
        Write-TestShortcut $record.Path 'R:\' ('WinSlim.USBLinker:' + $record.Token)
        $record.Hash = Get-TestHash $record.Path
        Assert-True (-not $m.IsOwnedShortcut($record)) 'The actual shortcut arguments must match the tracked root.'
        Assert-True ($m.RemoveOwnedShortcut($record)) 'Foreign shortcut should be forgotten.'
        Assert-True (Test-Path -LiteralPath $record.Path) 'A target mismatch must never be deleted.'
    }
    Invoke-Test 'First empty reconciliation cleans persisted disconnected shortcuts' {
        $m = New-Monitor
        $path = Join-Path $script:Desktop 'Old (Q).lnk'
        [void]$m.NewManagedShortcut($path, 'Q:\', 'Old')
        $restarted = New-Monitor
        $restarted.Records = $restarted.ReadState()
        Assert-Equal 1 $restarted.Records.Count 'Record must load after a simulated restart.'
        Assert-True ($restarted.Reconcile((New-Snapshot))) 'Initial empty reconciliation must run cleanup.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'Disconnected shortcut must be removed on the first pass.'
        Assert-Equal 0 (New-Monitor).ReadState().Count 'Removal must be persisted.'
    }
    Invoke-Test 'Failed manifest write prevents publication and is retried with an unchanged drive set' {
        $m = New-Monitor
        $goodStatePath = $m.StatePath
        $m.StatePath = Join-Path $script:StateDirectory 'missing\state.json'
        $snapshot = New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }
        Assert-True (-not $m.Reconcile($snapshot)) 'Failed persistence should request retry.'
        Assert-True $m.NeedsRetry 'Retry flag must be set.'
        Assert-Equal 0 @(Get-TestLinks).Count 'No untracked desktop shortcut may be published.'
        Assert-Equal 0 $m.Records.Count 'Failed creation must restore in-memory records.'
        $m.StatePath = $goodStatePath
        Assert-True ($m.Reconcile($snapshot)) 'The identical snapshot must be retried successfully.'
        Assert-Equal 1 @(Get-TestLinks).Count 'Retry must produce exactly one shortcut.'
    }
    Invoke-Test 'Locked shortcut deletion retains its manifest record until a later retry succeeds' {
        $m = New-Monitor
        Assert-True ($m.Reconcile((New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }))) 'Creation should succeed.'
        $path = $m.Records[0].Path
        $handle = [IO.File]::Open($path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
        try {
            Assert-True (-not $m.Reconcile((New-Snapshot))) 'Sharing violation must request retry.'
            Assert-Equal 1 $m.Records.Count 'Failed deletion must retain ownership evidence.'
            Assert-True (Test-Path -LiteralPath $path) 'Locked shortcut must still exist.'
        }
        finally { $handle.Dispose() }
        Assert-True ($m.Reconcile((New-Snapshot))) 'Removal must recover without another drive event.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'Shortcut must be removed after the lock is released.'
        Assert-Equal 0 (New-Monitor).ReadState().Count 'Successful retry must persist removal.'
    }
    Invoke-Test 'Unreadable ownership evidence is retried without forgetting or duplicating a shortcut' {
        $m = New-Monitor
        $snapshot = New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }
        Assert-True ($m.Reconcile($snapshot)) 'Creation should succeed.'
        $path = $m.Records[0].Path
        $handle = [IO.File]::Open($path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::None)
        try {
            Assert-True (-not $m.Reconcile($snapshot)) 'Unreadable active shortcut must request retry.'
            Assert-Equal 1 $m.Records.Count 'Unreadable shortcut must stay tracked.'
            Assert-Equal 1 @(Get-TestLinks).Count 'Unreadable shortcut must not cause a duplicate.'
            Assert-True (-not $m.Reconcile((New-Snapshot))) 'Unreadable disconnected shortcut must also request retry.'
            Assert-Equal 1 $m.Records.Count 'Ownership evidence must survive temporary read failures.'
        }
        finally { $handle.Dispose() }
        Assert-True ($m.Reconcile((New-Snapshot))) 'Removal must recover after ownership can be read.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'Shortcut must be removed after recovery.'
    }
    Invoke-Test 'Unknown drive and failed enumeration preserve links; confirmed absence removes them' {
        $m = New-Monitor
        Assert-True ($m.Reconcile((New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }))) 'Creation should succeed.'
        $path = $m.Records[0].Path
        Assert-True (-not $m.Reconcile((New-Snapshot @{ 'Q:\' = @{ State = 'Unknown'; Label = '' } }))) 'Unknown drive must request retry.'
        Assert-True (Test-Path -LiteralPath $path) 'Unknown drive must retain shortcut.'
        Assert-True (-not $m.Reconcile((New-Snapshot -Available $false))) 'Failed enumeration must request retry.'
        Assert-True (Test-Path -LiteralPath $path) 'Enumeration failure must retain shortcut.'
        Assert-True ($m.Reconcile((New-Snapshot))) 'Confirmed absence should reconcile.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'Confirmed absence must remove shortcut.'
    }
    Invoke-Test 'Renamed volume preserves its old link until the new link has been committed' {
        $m = New-Monitor
        Assert-True ($m.Reconcile((New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Old') }))) 'Creation should succeed.'
        $oldPath = $m.Records[0].Path
        $snapshot = New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'New') }
        $goodStatePath = $m.StatePath
        $m.StatePath = Join-Path $script:StateDirectory 'missing\state.json'
        Assert-True (-not $m.Reconcile($snapshot)) 'Failed replacement should request retry.'
        Assert-True (Test-Path -LiteralPath $oldPath) 'Failed replacement must preserve the working old shortcut.'
        $m.StatePath = $goodStatePath
        Assert-True ($m.Reconcile($snapshot)) 'Replacement should recover.'
        Assert-True (-not (Test-Path -LiteralPath $oldPath)) 'Old link is removable only after successful replacement.'
        Assert-Equal 1 @(Get-TestLinks).Count 'Exactly one link should remain.'
        Assert-Equal 'New (Q).lnk' ([IO.Path]::GetFileName($m.Records[0].Path)) 'Renamed label must appear.'
    }
    Invoke-Test 'Persisted ownership survives restart and does not create duplicates' {
        $m = New-Monitor
        $snapshot = New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }
        Assert-True ($m.Reconcile($snapshot)) 'Creation should succeed.'
        $hash = Get-TestHash $m.Records[0].Path
        $m.SaveState()
        $restarted = New-Monitor
        $restarted.Records = $restarted.ReadState()
        Assert-Equal 1 $restarted.Records.Count 'One persisted record must reload.'
        Assert-True ($restarted.IsOwnedShortcut($restarted.Records[0])) 'Reloaded evidence must authenticate the shortcut.'
        Assert-True ($restarted.Reconcile($snapshot)) 'Restart reconciliation should succeed.'
        Assert-Equal 1 @(Get-TestLinks).Count 'Restart must not duplicate links.'
        Assert-Equal $hash (Get-TestHash $restarted.Records[0].Path) 'Restart must not rewrite links.'
    }
    Invoke-Test 'Manifest rejects paths outside the desktop and duplicate records' {
        $m = New-Monitor
        Assert-True ($m.Reconcile((New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }))) 'Creation should succeed.'
        $valid = ConvertTo-RecordObject $m.Records[0]
        $outside = Join-Path $script:StateDirectory 'foreign.lnk'
        Write-TestShortcut $outside 'R:\'
        $outsideHash = Get-TestHash $outside
        $invalid = [pscustomobject]@{ Path = $outside; Root = 'R:\'; Label = 'Foreign'; Token = [guid]::NewGuid().ToString(); Hash = $outsideHash }
        # Written by PowerShell's own serializer, as the fallback monitor does.
        $json = @{ Version = '24.0'; Records = @($valid, $valid, $invalid) } | ConvertTo-Json -Depth 6
        [WinSlim.USBLinker.Monitor]::WriteAtomicJson($m.StatePath, $json)
        $restarted = New-Monitor
        $restarted.Records = $restarted.ReadState()
        Assert-Equal 1 $restarted.Records.Count 'Only one valid unique record should load.'
        Assert-True ($restarted.Reconcile((New-Snapshot))) 'Valid disconnected record should be removed.'
        Assert-Equal $outsideHash (Get-TestHash $outside) 'Out-of-scope files must never be deleted.'
    }
    Invoke-Test 'A filename claimed during publication is never overwritten and recovers on retry' {
        $script:RacePath = Join-Path $script:Desktop 'Backup (Q).lnk'
        $script:RaceHash = $null
        $m = New-Monitor 'WinSlim.USBLinker.Tests.HookedMonitor'
        $m.AfterSaveState = [Action]{
            if (-not (Test-Path -LiteralPath $script:RacePath)) {
                Write-TestShortcut $script:RacePath 'R:\'
                $script:RaceHash = Get-TestHash $script:RacePath
            }
        }
        $snapshot = New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }
        Assert-True (-not $m.Reconcile($snapshot)) 'Publication collision must request retry.'
        Assert-Equal $script:RaceHash (Get-TestHash $script:RacePath) 'Publication must not overwrite another writer.'
        $restarted = New-Monitor
        $restarted.Records = $restarted.ReadState()
        Assert-True ($restarted.Reconcile($snapshot)) 'Restart after failed publication must recover.'
        Assert-Equal $script:RaceHash (Get-TestHash $script:RacePath) 'Foreign collision must survive recovery.'
        Assert-Equal 2 @(Get-TestLinks).Count 'Recovery must create one additional owned link.'
        Assert-Equal 1 $restarted.Records.Count 'Only the successfully published link should remain tracked.'
    }
    Invoke-Test 'A shortcut deleted while its drive stays connected returns only after reconnection' {
        $m = New-Monitor
        $snapshot = New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }
        Assert-True ($m.Reconcile($snapshot)) 'Creation should succeed.'
        $path = $m.Records[0].Path
        Remove-Item -LiteralPath $path -Force
        Assert-True ($m.Reconcile($snapshot)) 'Reconciliation after a user deletion should succeed.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'A user deletion must be respected while the drive stays connected.'
        Assert-True ($m.Reconcile($snapshot)) 'The periodic full pass should succeed.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'The periodic full pass must not undo a user deletion.'
        Assert-True ($m.Reconcile((New-Snapshot))) 'Disconnection should succeed.'
        Assert-Equal 0 $m.Records.Count 'Disconnection must forget the deleted shortcut.'
        Assert-True ($m.Reconcile($snapshot)) 'Reconnection should succeed.'
        Assert-True (Test-Path -LiteralPath $path) 'Reconnection must restore the shortcut.'
    }
    Invoke-Test 'A restarted monitor restores a missing shortcut for a connected drive' {
        $m = New-Monitor
        $snapshot = New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }
        Assert-True ($m.Reconcile($snapshot)) 'Creation should succeed.'
        Remove-Item -LiteralPath $m.Records[0].Path -Force
        $restarted = New-Monitor
        $restarted.Records = $restarted.ReadState()
        Assert-True ($restarted.Reconcile($snapshot)) 'Restart reconciliation should succeed.'
        Assert-True ($restarted.IsOwnedShortcut($restarted.Records[0])) 'A new session must publish the shortcut again.'
        Assert-Equal 1 @(Get-TestLinks).Count 'Restoration must not duplicate links.'
    }
    Invoke-Test 'Unmarked v23.3 shortcuts are migrated once; look-alikes and later copies survive' {
        $m = New-Monitor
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
        Assert-True ($m.Reconcile((New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }))) 'Migration pass should succeed.'
        Assert-True (-not (Test-Path -LiteralPath $legacyUnlabeled)) 'A stale v23.3 shortcut must be removed.'
        Assert-Equal $legacy $m.Records[0].Path 'The connected drive must reclaim its original name, not a [USBLinker] duplicate.'
        Assert-True ($m.IsOwnedShortcut($m.Records[0])) 'The reclaimed name must hold an owned shortcut.'
        foreach ($path in $hashes.Keys) { Assert-Equal $hashes[$path] (Get-TestHash $path) ('Look-alike must survive: ' + $path) }
        Assert-True (Test-Path -LiteralPath (Join-Path $script:StateDirectory 'legacy-v23.done')) 'Migration must run only once.'
        $later = Join-Path $script:Desktop 'Later (Y).lnk'
        Write-LegacyShortcut $later 'Y:\'
        Assert-True ($m.Reconcile((New-Snapshot))) 'Later reconciliation should succeed.'
        Assert-True (Test-Path -LiteralPath $later) 'A matching shortcut created after migration belongs to the user.'
    }
    Invoke-Test 'Unchanged shortcuts skip re-hashing, but removal always re-verifies ownership' {
        $m = New-Monitor
        $snapshot = New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }
        Assert-True ($m.Reconcile($snapshot)) 'Creation should succeed.'
        Assert-True ($m.Reconcile($snapshot)) 'Steady-state pass should succeed.'
        $record = $m.Records[0]
        $key = $record.Path + '|' + $record.Token
        Assert-True $m.Stamps.ContainsKey($key) 'A verified shortcut must be stamped.'
        # Same size and timestamp, different bytes: only a full check can notice.
        $written = [IO.File]::GetLastWriteTimeUtc($record.Path)
        $bytes = [IO.File]::ReadAllBytes($record.Path)
        $bytes[$bytes.Length - 1] = $bytes[$bytes.Length - 1] -bxor 0xFF
        [IO.File]::WriteAllBytes($record.Path, $bytes)
        [IO.File]::SetLastWriteTimeUtc($record.Path, $written)
        $tampered = Get-TestHash $record.Path
        Assert-True ($m.IsKnownShortcut($record)) 'An unchanged stamp is trusted while the drive is connected.'
        Assert-True ($m.Reconcile((New-Snapshot))) 'Disconnection should succeed.'
        Assert-Equal $tampered (Get-TestHash $record.Path) 'Removal must re-verify and keep a file whose bytes changed.'
        [IO.File]::SetLastWriteTimeUtc($record.Path, $written.AddSeconds(5))
        $m.Stamps[$key] = 'stale'
        Assert-True (-not $m.IsKnownShortcut($record)) 'A changed stamp must force a full verification.'
    }
    Invoke-Test 'Startup cleanup removes only interrupted-write leftovers' {
        $m = New-Monitor
        $ours = @(
            ([guid]::NewGuid().ToString('D') + '.lnk'),
            ('state.json.' + [guid]::NewGuid().ToString('N') + '.tmp'),
            ('ready.json.' + [guid]::NewGuid().ToString('N') + '.tmp'))
        $keep = @('state.json', 'monitor.log', 'notes.lnk', 'state.json.tmp', 'legacy-v23.done')
        foreach ($name in ($ours + $keep)) { [IO.File]::WriteAllText((Join-Path $script:StateDirectory $name), 'x') }
        $m.ClearStaleTemporaryFiles()
        foreach ($name in $ours) { Assert-True (-not (Test-Path -LiteralPath (Join-Path $script:StateDirectory $name))) ('Leftover must be removed: ' + $name) }
        foreach ($name in $keep) { Assert-True (Test-Path -LiteralPath (Join-Path $script:StateDirectory $name)) ('Unrelated file must survive: ' + $name) }
    }

    # ---- Native-only checks ------------------------------------------------------------------

    Invoke-Test 'Native SHA-256 matches Get-FileHash and rejects oversized files' {
        $path = Join-Path $script:StateDirectory 'sample.bin'
        $bytes = New-Object byte[] 4099
        (New-Object Random 42).NextBytes($bytes)
        [IO.File]::WriteAllBytes($path, $bytes)
        Assert-Equal (Get-TestHash $path) ([WinSlim.USBLinker.Monitor]::HashFile($path)) 'bcrypt.dll and Get-FileHash must agree.'
        $empty = Join-Path $script:StateDirectory 'empty.bin'
        [IO.File]::WriteAllBytes($empty, (New-Object byte[] 0))
        Assert-Equal (Get-TestHash $empty) ([WinSlim.USBLinker.Monitor]::HashFile($empty)) 'An empty file must hash correctly.'
        $large = Join-Path $script:StateDirectory 'large.bin'
        [IO.File]::WriteAllBytes($large, (New-Object byte[] 1048577))
        Assert-True ($null -eq [WinSlim.USBLinker.Monitor]::HashFile($large)) 'A file larger than any shortcut cannot carry a matching hash.'
    }
    Invoke-Test 'Manifest round-trips between the native and the PowerShell fallback monitors' {
        # Characters ConvertTo-Json escapes (' & < >) plus quotes, backslash and non-ASCII.
        $label = 'M' + [char]0x00FA + "sica 'Pro' & <x> `"q`" \ " + [char]0x00F1
        $m = New-Monitor
        Assert-True ($m.Reconcile((New-Snapshot @{ 'Q:\' = (Get-ActiveEntry $label) }))) 'Native creation should succeed.'
        $native = $m.Records[0]
        $script:Records = @(Read-State)
        Assert-Equal 1 $script:Records.Count 'The fallback monitor must load the native manifest.'
        foreach ($field in @('Path', 'Root', 'Label', 'Token', 'Hash')) {
            Assert-Equal $native.$field $script:Records[0].$field ('Native -> PowerShell field ' + $field)
        }
        Assert-True (Test-OwnedShortcut $script:Records[0]) 'The fallback monitor must authenticate a native shortcut.'
        Save-State
        $restarted = New-Monitor
        $restarted.Records = $restarted.ReadState()
        Assert-Equal 1 $restarted.Records.Count 'The native monitor must load the fallback manifest.'
        foreach ($field in @('Path', 'Root', 'Label', 'Token', 'Hash')) {
            Assert-Equal $native.$field $restarted.Records[0].$field ('PowerShell -> native field ' + $field)
        }
        Assert-True ($restarted.IsOwnedShortcut($restarted.Records[0])) 'The native monitor must authenticate the shortcut again.'
        # A record serialized as a bare object instead of a one-element array is also accepted.
        $json = @{ Version = '24.0'; Records = (ConvertTo-RecordObject $native) } | ConvertTo-Json -Depth 6
        [WinSlim.USBLinker.Monitor]::WriteAtomicJson($m.StatePath, $json)
        Assert-Equal 1 (New-Monitor).ReadState().Count 'A single unwrapped record must load.'
        [IO.File]::WriteAllText($m.StatePath, '{"Version": "23.0", "Records": []}')
        Assert-Equal 0 (New-Monitor).ReadState().Count 'Another manifest version must be ignored, not migrated.'
        [IO.File]::WriteAllText($m.StatePath, '{"Version": "24.0", "Records": [')
        Assert-Equal 0 (New-Monitor).ReadState().Count 'A truncated manifest must load nothing, without throwing.'
    }
    Invoke-Test 'Ready file has the fields the installer verifies' {
        $m = New-Monitor
        $started = [DateTime]::UtcNow
        $m.WriteReady('S-1-5-21-1-2-3-1001', $started)
        $ready = [IO.File]::ReadAllText($m.ReadyPath) | ConvertFrom-Json
        Assert-Equal $PID $ready.PID 'PID must identify the monitor process.'
        Assert-Equal 'S-1-5-21-1-2-3-1001' $ready.SID 'SID must identify the served user.'
        Assert-Equal ([Diagnostics.Process]::GetCurrentProcess().SessionId) $ready.SessionId 'Session must be reported.'
        Assert-Equal ([WinSlim.USBLinker.Monitor]::ProductVersion) $ready.Version 'Version must be the product version.'
        Assert-Equal 'native' $ready.Engine 'Engine must identify the native monitor.'
        Assert-True ([DateTime]::Parse($ready.StartedUtc).ToUniversalTime() -eq $started) 'Start time must round-trip exactly.'
    }
    Invoke-Test 'A symbolic link never proves ownership, even to an owned shortcut' {
        $m = New-Monitor
        Assert-True ($m.Reconcile((New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }))) 'Creation should succeed.'
        $record = $m.Records[0]
        $target = Join-Path $script:StateDirectory 'moved.lnk'
        Move-Item -LiteralPath $record.Path -Destination $target
        $null = & cmd.exe /c mklink "$($record.Path)" "$target" 2>&1
        if ($LASTEXITCODE -ne 0) { $script:SkipReason = 'creating symbolic links needs Developer Mode or elevation'; return }
        Assert-True (-not $m.IsOwnedShortcut($record)) 'A symbolic link must not authenticate.'
        Assert-True ($m.Reconcile((New-Snapshot))) 'Disconnection should forget the link.'
        Assert-True (Test-Path -LiteralPath $record.Path) 'The symbolic link must not be deleted.'
        Assert-True (Test-Path -LiteralPath $target) 'Its target must not be deleted.'
    }
    Invoke-Test 'A read-only owned shortcut is removed like Remove-Item -Force does' {
        $m = New-Monitor
        Assert-True ($m.Reconcile((New-Snapshot @{ 'Q:\' = (Get-ActiveEntry 'Backup') }))) 'Creation should succeed.'
        $path = $m.Records[0].Path
        [IO.File]::SetAttributes($path, [IO.FileAttributes]::ReadOnly)
        Assert-True ($m.Reconcile((New-Snapshot))) 'Disconnection should succeed.'
        Assert-True (-not (Test-Path -LiteralPath $path)) 'The read-only attribute must not keep an owned shortcut.'
    }
    Invoke-Test 'Payload binary and installer agree on version, stay lean, and carry no web mark' {
        $binary = (Resolve-Path -LiteralPath $BinaryPath).Path
        $installer = (Resolve-Path -LiteralPath $InstallerPath).Path
        $expected = [WinSlim.USBLinker.Monitor]::ProductVersion
        Assert-Equal ($expected + '.0.0') ([Diagnostics.FileVersionInfo]::GetVersionInfo($binary)).FileVersion 'Binary version must match the source.'
        $versionAssignment = $installerAst.Find({
            param($node)
            $node -is [Management.Automation.Language.AssignmentStatementAst] -and
            $node.Left -is [Management.Automation.Language.VariableExpressionAst] -and
            $node.Left.VariablePath.UserPath -eq 'ProductVersion'
        }, $true)
        Assert-True ($null -ne $versionAssignment) 'Installer must declare $ProductVersion.'
        Assert-Equal ("'" + $expected + "'") $versionAssignment.Right.Extent.Text 'Installer and binary versions must match.'
        Assert-True ($monitorLiteral.Value -match ('# WinSlim USBLinker monitor ' + [regex]::Escape($expected))) 'Fallback monitor header must carry the same version.'
        Assert-True ($monitorLiteral.Value -match "Engine = 'powershell'") 'Fallback monitor must identify its engine in ready.json.'
        Assert-True ($monitorLiteral.Value.Contains("Version = '$expected'; Engine = 'powershell'")) 'Ready version must match.'
        $updater = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Update-USBLinker.ps1'))
        Assert-True ($updater.Contains("ExpectedVersion = '$expected'")) 'Updater must match the binary.'
        $check = $installerAst.EndBlock.Statements | Where-Object {
            $_ -is [Management.Automation.Language.FunctionDefinitionAst] -and $_.Name -eq 'Get-NativePayloadIssue'
        }
        . ([scriptblock]::Create($check.Extent.Text))
        $ProductVersion = $expected
        $PayloadExe = $binary
        Assert-True ($null -eq (Get-NativePayloadIssue)) 'Installer must accept this payload.'
        $ProductVersion = '0.0'
        Assert-True ($null -ne (Get-NativePayloadIssue)) 'Installer must reject a mismatched version.'
        $assembly = [Reflection.Assembly]::ReflectionOnlyLoadFrom($binary)
        $references = (@($assembly.GetReferencedAssemblies() | ForEach-Object { $_.Name } | Sort-Object)) -join ','
        Assert-Equal 'mscorlib,System' $references 'The monitor must load nothing beyond mscorlib and System.'
        $bytes = [IO.File]::ReadAllBytes($binary)
        $peOffset = [BitConverter]::ToInt32($bytes, 0x3C)
        Assert-Equal 2 ([BitConverter]::ToUInt16($bytes, $peOffset + 0x5C)) 'The monitor must be a GUI-subsystem binary: no console, no conhost.'
        foreach ($file in @($binary, $installer)) {
            $zone = [Security.Policy.Zone]::CreateFromUrl($file).SecurityZone
            Assert-Equal 'MyComputer' ([string]$zone) ('A web mark would make the hidden installer prompt and hang: ' + $file)
        }
    }

    if ($script:TestFailures.Count -gt 0) {
        throw ('{0} test(s) failed; {1} passed; {2} skipped.' -f $script:TestFailures.Count, $script:TestPassed, $script:TestSkipped)
    }
    Write-Host ('All {0} native tests passed ({1} skipped).' -f $script:TestPassed, $script:TestSkipped) -ForegroundColor Green
}
finally {
    foreach ($monitor in $script:Monitors) { $monitor.Dispose() }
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
