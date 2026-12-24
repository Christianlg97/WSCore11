#Requires -Version 5.1
#Requires -RunAsAdministrator
<#
WinSlim USBLinker 25.1 installer; Windows PowerShell 5.1+.
Run elevated during deployment. The monitor uses limited interactive-user rights.
Engines, in order of preference:
  1. USBLinker.exe, the native monitor (~13 MB private memory, one process), shipped next to
     this script. Source and build script: USBLinker\ at the repository root.
  2. The PowerShell monitor embedded below (~75 MB across powershell, wscript and conhost),
     used when the binary is missing or does not confirm startup, typically because an
     antivirus blocks an unknown executable.
Both engines share the per-user manifest, mutex and ready file, so either can take over.
-KeepInstaller preserves this script after a successful installation.
Results are appended to %SystemDrive%\WSCore\Logs\USBLinker_Install.log.
#>
[CmdletBinding()]
param([switch]$KeepInstaller)

$ErrorActionPreference = 'Stop'
$ProductVersion = '25.1'
$InstallLog = Join-Path $env:SystemDrive 'WSCore\Logs\USBLinker_Install.log'
$InstallPath = Join-Path $env:SystemDrive 'WSCore\Components\Hooks\USBLinker'
$MonitorExe = Join-Path $InstallPath 'USBLinker.exe'
$PayloadExe = if ($PSScriptRoot) { Join-Path $PSScriptRoot 'USBLinker.exe' } else { $null }
$MonitorScript = Join-Path $InstallPath 'USB_Monitor.ps1'
$LauncherVBS = Join-Path $InstallPath 'StartMonitor.vbs'
$TaskName = 'WinSlim_USB_Monitor'
$WscriptPath = Join-Path $env:WINDIR 'System32\wscript.exe'
$PowerShellPath = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'

$MonitorContent = @'
# WinSlim USBLinker monitor 25.1 - Windows PowerShell 5.1 fallback of USBLinker.exe
# Keep in sync with USBLinker\USBLinker.cs: same manifest, mutex, ready file and decisions.
$ErrorActionPreference = 'Stop'
$script:Records = @()
$script:Published = @{}
$script:Stamps = @{}
$script:NotReadyCounts = @{}
$script:LogTimes = @{}
$script:NeedsRetry = $false
$script:StateDirty = $false
$script:DesktopChanged = $false
$script:Desktop = [Environment]::GetFolderPath([Environment+SpecialFolder]::DesktopDirectory)
$script:StateDirectory = Join-Path ([Environment]::GetFolderPath([Environment+SpecialFolder]::LocalApplicationData)) 'WinSlim\USBLinker'
$script:StatePath = Join-Path $script:StateDirectory 'state.json'
$script:ReadyPath = Join-Path $script:StateDirectory 'ready.json'
$script:ExplorerPath = Join-Path $env:WINDIR 'explorer.exe'
$script:SystemRoot = [IO.Path]::GetPathRoot($env:WINDIR)
$script:Shell = $null

function Write-MonitorLog([string]$Message) {
    try {
        $now = [DateTime]::UtcNow
        if ($script:LogTimes.ContainsKey($Message) -and ($now - $script:LogTimes[$Message]).TotalSeconds -lt 60) { return }
        if ($script:LogTimes.Count -gt 64) { $script:LogTimes.Clear() }
        $script:LogTimes[$Message] = $now
        $path = Join-Path $script:StateDirectory 'monitor.log'
        if ((Test-Path -LiteralPath $path) -and (Get-Item -LiteralPath $path).Length -ge 131072) {
            Move-Item -LiteralPath $path -Destination ($path + '.1') -Force
        }
        [IO.File]::AppendAllText($path, ($now.ToString('o') + ' ' + $Message + [Environment]::NewLine))
    } catch { }
}

function Write-AtomicJson([string]$Path, $Value) {
    $temporary = $Path + '.' + [Guid]::NewGuid().ToString('N') + '.tmp'
    try {
        [IO.File]::WriteAllText($temporary, ($Value | ConvertTo-Json -Depth 6), (New-Object Text.UTF8Encoding($false)))
        # PS 5.1 passes $null to a string parameter as '', which Replace rejects.
        if ([IO.File]::Exists($Path)) { [IO.File]::Replace($temporary, $Path, [Management.Automation.Language.NullString]::Value) }
        else { [IO.File]::Move($temporary, $Path) }
    } finally {
        if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
    }
}

function Test-Record($Record) {
    try {
        $token = [Guid]::Empty
        if ($null -eq $Record -or [string]$Record.Root -notmatch '^[A-Z]:\\$' -or
            -not [Guid]::TryParse([string]$Record.Token, [ref]$token) -or
            [string]$Record.Hash -notmatch '^[A-Fa-f0-9]{64}$') { return $false }
        $path = [IO.Path]::GetFullPath([string]$Record.Path)
        $leaf = [IO.Path]::GetFileName($path)
        if ($leaf.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0 -or $leaf -ne $leaf.TrimEnd(' ', '.')) { return $false }
        return ($path -eq [string]$Record.Path -and [IO.Path]::GetDirectoryName($path) -eq $script:Desktop.TrimEnd('\') -and
            [IO.Path]::GetExtension($path) -eq '.lnk')
    } catch { return $false }
}

function Read-State {
    if (-not [IO.File]::Exists($script:StatePath)) { return @() }
    try {
        $state = [IO.File]::ReadAllText($script:StatePath) | ConvertFrom-Json
        # 24.0 is the manifest format, unchanged since that release and shared with USBLinker.exe.
        if ($state.Version -ne '24.0' -or $null -eq $state.Records) { throw 'Formato de manifiesto incompatible.' }
        $seen = @{}
        foreach ($record in @($state.Records)) {
            if ((Test-Record $record) -and -not $seen.ContainsKey($record.Path)) {
                $seen[$record.Path] = $true
                $record
            } else { Write-MonitorLog 'Registro de acceso inválido omitido; el archivo se conserva.' }
        }
    } catch { Write-MonitorLog ('No se puede leer el manifiesto: ' + $_.Exception.Message) }
}

function Save-State {
    Write-AtomicJson $script:StatePath @{ Version = '24.0'; Records = @($script:Records) }
    $script:StateDirty = $false
}

function Clear-StaleTemporaryFiles {
    # Leftovers of an interrupted run: shortcut drafts and atomic-write temporaries.
    foreach ($file in [IO.Directory]::GetFiles($script:StateDirectory)) {
        $name = [IO.Path]::GetFileName($file)
        if ($name -match '^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}\.lnk$' -or $name -match '^(state|ready)\.json\.[0-9a-f]{32}\.tmp$') {
            try { [IO.File]::Delete($file) } catch { Write-MonitorLog ('No se puede borrar el temporal ' + $name + ': ' + $_.Exception.Message) }
        }
    }
}

function Update-DesktopView {
    try { [WinSlimUSBLinker.Native]::SHChangeNotify(0x00001000, 0x0005, $script:Desktop, [IntPtr]::Zero) }
    catch { Write-MonitorLog ('No se puede notificar al escritorio: ' + $_.Exception.Message) }
}

function Test-LegacyShortcut([string]$Path) {
    # Exact output of v23.3, which had no ownership marker: "<label> (X).lnk" -> explorer.exe X:\.
    if ([IO.Path]::GetFileName($Path) -notmatch '^.+ \(([A-Z])\)\.lnk$') { return $false }
    $root = $Matches[1] + ':\'
    if ((Get-Item -LiteralPath $Path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { return $false }
    $shortcut = $null
    try {
        $shortcut = $script:Shell.CreateShortcut($Path)
        return ($shortcut.TargetPath -eq $script:ExplorerPath -and $shortcut.Arguments -ceq $root -and
            $shortcut.IconLocation -match '^(?:.*\\)?imageres\.dll,-35$' -and [string]::IsNullOrEmpty($shortcut.Description) -and
            [string]::IsNullOrEmpty($shortcut.WorkingDirectory) -and [string]::IsNullOrEmpty($shortcut.Hotkey))
    } finally { if ($null -ne $shortcut) { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shortcut) } }
}

function Remove-LegacyShortcuts {
    $marker = Join-Path $script:StateDirectory 'legacy-v23.done'
    if ([IO.File]::Exists($marker)) { return }
    $complete = $true
    $removed = $false
    try {
        foreach ($file in @(Get-ChildItem -LiteralPath $script:Desktop -Filter '*.lnk' -File -Force)) {
            try {
                if (Test-LegacyShortcut $file.FullName) {
                    Remove-Item -LiteralPath $file.FullName -Force
                    $removed = $true
                }
            } catch { $complete = $false; Write-MonitorLog ('No se puede migrar el acceso ' + $file.Name + ': ' + $_.Exception.Message) }
        }
        # Once per user: an identical shortcut made later by hand is left alone.
        if ($complete) { [IO.File]::WriteAllText($marker, '') }
    } catch { Write-MonitorLog ('No se pueden migrar los accesos de la versión anterior: ' + $_.Exception.Message) }
    if ($removed) { Update-DesktopView }
}

function Get-SafeLabel([string]$Label) {
    $result = ($Label -replace '[\x00-\x1f<>:"/\\|?*]', '_') -replace '\s+', ' '
    $result = $result.Trim().TrimEnd('.')
    if ($result.Length -gt 80) { $result = $result.Substring(0, 80).TrimEnd(' ', '.') }
    if ([string]::IsNullOrWhiteSpace($result)) { return 'Unidad' }
    return $result
}

function Get-DriveSnapshot([object[]]$Drives) {
    $snapshot = @{ Available = $true; Drives = @{} }
    if (-not $PSBoundParameters.ContainsKey('Drives')) {
        try { $Drives = [IO.DriveInfo]::GetDrives() }
        catch { Write-MonitorLog ('No se pueden enumerar las unidades: ' + $_.Exception.Message); $snapshot.Available = $false; return $snapshot }
    }
    foreach ($drive in $Drives) {
        $root = $null
        try {
            $root = $drive.Name.ToUpperInvariant()
            if ($root -notmatch '^[A-Z]:\\$') { continue }
            $entry = @{ State = 'Excluded'; Label = '' }
            $snapshot.Drives[$root] = $entry
            $type = [string]$drive.DriveType
            if ($root -eq $script:SystemRoot -or $type -notin @('Removable', 'Fixed')) { continue }
            $ready = $drive.IsReady
            if ($null -eq $ready) { throw 'No se pudo consultar la unidad.' }
            if (-not $ready -or $type -eq 'Removable') { $entry.MediaReady = $ready }
            if (-not $ready) {
                $script:NotReadyCounts[$root] = [Math]::Min(3, 1 + [int]$script:NotReadyCounts[$root])
                if ($script:NotReadyCounts[$root] -lt 3) { $entry.State = 'Unknown' }
                continue
            }
            $script:NotReadyCounts.Remove($root)
            # Property access swallows getter exceptions; the accessor keeps a failed read Unknown.
            $label = [string]$drive.get_VolumeLabel()
            if ($label -eq 'VTOYEFI') { continue }
            $entry.State = 'Active'
            $entry.Label = $label
        } catch {
            if ($root) { $snapshot.Drives[$root] = @{ State = 'Unknown'; Label = '' } }
            else { $snapshot.Available = $false }
            Write-MonitorLog ('No se puede leer la unidad ' + $root + ': ' + $_.Exception.Message)
        }
    }
    foreach ($root in @($script:NotReadyCounts.Keys)) {
        if (-not $snapshot.Drives.ContainsKey($root)) { $script:NotReadyCounts.Remove($root) }
    }
    return $snapshot
}

function Test-OwnedShortcut($Record) {
    if (-not (Test-Record $Record) -or -not [IO.File]::Exists($Record.Path)) { return $false }
    $shortcut = $null
    try {
        $item = Get-Item -LiteralPath $Record.Path -Force
        if ($item.LinkType -in @('SymbolicLink', 'Junction')) { return $false }
        if ((Get-FileHash -LiteralPath $Record.Path -Algorithm SHA256).Hash -ne $Record.Hash) { return $false }
        $shortcut = $script:Shell.CreateShortcut($Record.Path)
        return ($shortcut.Description -ceq ('WinSlim.USBLinker:' + $Record.Token) -and
            $shortcut.TargetPath -eq $script:ExplorerPath -and $shortcut.Arguments -ceq $Record.Root)
    } catch { Write-MonitorLog ('No se puede comprobar el acceso ' + $Record.Path + ': ' + $_.Exception.Message); throw }
    finally { if ($null -ne $shortcut) { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shortcut) } }
}

function Get-FileStamp([string]$Path) {
    $info = New-Object IO.FileInfo($Path)
    if (-not $info.Exists) { return $null }
    return [string]$info.Length + '|' + $info.LastWriteTimeUtc.Ticks
}

function Test-KnownShortcut($Record) {
    # Steady state: a file unchanged since its full verification keeps its ownership without
    # re-hashing. Removal always calls Test-OwnedShortcut, so a stamp never authorizes a deletion.
    $key = $Record.Path + '|' + $Record.Token
    $before = Get-FileStamp $Record.Path
    if ($null -ne $before -and $script:Stamps[$key] -eq $before) { return $true }
    $script:Stamps.Remove($key)
    if (-not (Test-OwnedShortcut $Record)) { return $false }
    if ((Get-FileStamp $Record.Path) -eq $before) { $script:Stamps[$key] = $before }
    return $true
}

function Get-ShortcutPath([string]$Label, [string]$Root) {
    $stem = (Get-SafeLabel $Label) + ' (' + $Root.Substring(0, 1) + ')'
    for ($index = 0; $index -lt 100; $index++) {
        $suffix = if ($index -eq 0) { '' } elseif ($index -eq 1) { ' [USBLinker]' } else { ' [USBLinker ' + $index + ']' }
        $path = Join-Path $script:Desktop ($stem + $suffix + '.lnk')
        if (-not (Test-Path -LiteralPath $path)) { return $path }
        foreach ($record in $script:Records) {
            if ($record.Path -eq $path -and $record.Root -eq $Root -and (Test-KnownShortcut $record)) { return $path }
        }
    }
    throw 'No hay un nombre de acceso libre después de 100 intentos.'
}

function New-ManagedShortcut([string]$Path, [string]$Root, [string]$Label) {
    $token = [Guid]::NewGuid().ToString('D')
    $temporary = Join-Path $script:StateDirectory ($token + '.lnk')
    $shortcut = $null
    try {
        $shortcut = $script:Shell.CreateShortcut($temporary)
        $shortcut.TargetPath = $script:ExplorerPath
        $shortcut.Arguments = $Root
        $shortcut.Description = 'WinSlim.USBLinker:' + $token
        $shortcut.IconLocation = (Join-Path $env:WINDIR 'System32\imageres.dll') + ',-35'
        $shortcut.Save()
        [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shortcut)
        $shortcut = $null
        $record = [pscustomobject]@{ Path = $Path; Root = $Root; Label = $Label; Token = $token; Hash = (Get-FileHash -LiteralPath $temporary -Algorithm SHA256).Hash }
        if (-not (Test-Record $record)) { throw 'Destino de acceso inválido.' }
        $previous = @($script:Records)
        $script:Records = @($script:Records | Where-Object { $_.Path -ne $Path }) + @($record)
        try { Save-State } catch { $script:Records = $previous; throw }
        # File.Move never replaces a colliding file, including one created after the check.
        [IO.File]::Move($temporary, $Path)
        $script:DesktopChanged = $true
        return $record
    } finally {
        if ($null -ne $shortcut) { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shortcut) }
        if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
    }
}

function Remove-OwnedShortcut($Record) {
    try {
        if (Test-OwnedShortcut $Record) {
            Remove-Item -LiteralPath $Record.Path -Force
            $script:DesktopChanged = $true
        }
        # A changed file belongs to the user now; forget it without deleting it.
        $script:Stamps.Remove($Record.Path + '|' + $Record.Token)
        $script:Records = @($script:Records | Where-Object { $_.Path -ne $Record.Path })
        $script:StateDirty = $true
        return $true
    } catch { Write-MonitorLog ('No se puede retirar el acceso ' + $Record.Path + ': ' + $_.Exception.Message); return $false }
}

function Invoke-Reconcile($Snapshot) {
    $script:NeedsRetry = $false
    $script:DesktopChanged = $false
    if (-not $PSBoundParameters.ContainsKey('Snapshot')) { $Snapshot = Get-DriveSnapshot }
    if (-not $Snapshot.Available) { $script:NeedsRetry = $true; return $false }
    if (-not [IO.Directory]::Exists($script:Desktop)) {
        Write-MonitorLog ('El escritorio no está disponible: ' + $script:Desktop)
        $script:NeedsRetry = $true
        return $false
    }
    Remove-LegacyShortcuts
    $desired = @{}
    $completed = @{}
    foreach ($root in @($Snapshot.Drives.Keys | Sort-Object)) {
        $entry = $Snapshot.Drives[$root]
        if ($entry.State -eq 'Unknown') { $script:NeedsRetry = $true; continue }
        if ($entry.State -ne 'Active') { continue }
        try {
            $path = Get-ShortcutPath $entry.Label $root
            $record = $null
            foreach ($candidate in $script:Records) {
                if ($candidate.Path -eq $path -and $candidate.Root -eq $root) { $record = $candidate; break }
            }
            if ($null -ne $record -and $script:Published.ContainsKey($record.Path) -and -not [IO.File]::Exists($record.Path)) {
                # Deleted by the user while the drive stayed connected: honoured until the drive returns.
            }
            elseif ($null -eq $record -or -not (Test-KnownShortcut $record)) { $record = New-ManagedShortcut $path $root $entry.Label }
            $script:Published[$record.Path] = $root
            $desired[$record.Path] = $true
            $completed[$root] = $true
        } catch { Write-MonitorLog ('No se puede crear el acceso de ' + $root + ': ' + $_.Exception.Message); $script:NeedsRetry = $true }
    }
    foreach ($record in @($script:Records)) {
        $entry = $Snapshot.Drives[$record.Root]
        if ($null -ne $entry -and ($entry.State -eq 'Unknown' -or ($entry.State -eq 'Active' -and -not $completed.ContainsKey($record.Root)))) { continue }
        if (-not $desired.ContainsKey($record.Path) -and -not (Remove-OwnedShortcut $record)) { $script:NeedsRetry = $true }
    }
    foreach ($path in @($script:Published.Keys)) {
        $entry = $Snapshot.Drives[$script:Published[$path]]
        if ($desired.ContainsKey($path) -or ($null -ne $entry -and ($entry.State -eq 'Unknown' -or ($entry.State -eq 'Active' -and -not $completed.ContainsKey($script:Published[$path]))))) { continue }
        $script:Published.Remove($path)
    }
    if ($script:StateDirty) {
        try { Save-State } catch { Write-MonitorLog ('No se puede guardar el manifiesto: ' + $_.Exception.Message); $script:NeedsRetry = $true }
    }
    if ($script:DesktopChanged) { Update-DesktopView }
    return (-not $script:NeedsRetry)
}

function Test-DrivesChanged($Previous, [object[]]$Drives) {
    if (-not $Previous.Available -or $Previous.Drives.Count -ne $Drives.Count) { return $true }
    foreach ($drive in $Drives) {
        $entry = $Previous.Drives[$drive.Name]
        if ($null -eq $entry -or ($null -ne $entry.MediaReady -and $entry.MediaReady -ne $drive.IsReady)) { return $true }
    }
    return $false
}

function New-MonitorSchedule {
    return @{ Full = 0L; Probe = 0L; Failures = 0; Settling = 0; Backoff = @(1000, 2000, 5000, 15000, 30000, 60000) }
}

function Set-MonitorChange($Schedule, [long]$Now, [bool]$Resumed) {
    if (-not $Resumed) { $Now += 500 }
    $Schedule.Full = [Math]::Min([long]$Schedule.Full, $Now)
    $Schedule.Failures = 0
    $Schedule.Settling = 2
}

function Complete-MonitorCheck($Schedule, [long]$Now, [bool]$Full, [bool]$Success, [bool]$EventsAvailable) {
    if (-not $Success) {
        $due = $Now + $Schedule.Backoff[$Schedule.Failures]
        if ($Full -or $due -lt $Schedule.Full) { $Schedule.Full = $due }
        $Schedule.Failures = [Math]::Min($Schedule.Failures + 1, $Schedule.Backoff.Count - 1)
        $Schedule.Probe = $Schedule.Full
        return
    }
    $Schedule.Failures = 0
    if ($Full) { $Schedule.Full = $Now + 300000 }
    # Keep the original three-second protection only while WMI is unavailable.
    $delay = if ($Schedule.Settling -eq 2) { 2000 } elseif (-not $EventsAvailable) { 3000 } elseif ($Schedule.Settling) { 5000 } else { 60000 }
    $Schedule.Probe = $Now + $delay
    if ($Schedule.Settling) { $Schedule.Settling-- }
}

function Receive-MonitorEvents($Schedule, [long]$Now) {
    $events = @(Get-Event -SourceIdentifier ($sourceId + '*') -ErrorAction SilentlyContinue)
    if (-not $events.Count) { return }
    $resumed = $events.SourceIdentifier -contains $powerId
    $events | Remove-Event -ErrorAction SilentlyContinue
    Set-MonitorChange $Schedule $Now $resumed
}

function Wait-MonitorEvent([long]$Milliseconds) {
    # Wait-Event takes integer seconds. Only the bounded debounce needs a sub-second wait.
    if ($Milliseconds -le 0) { return }
    if ($Milliseconds -le 500) { [Threading.Thread]::Sleep([int]$Milliseconds); return }
    [void](Wait-Event -SourceIdentifier ($sourceId + '*') -Timeout ([int][Math]::Ceiling($Milliseconds / 1000.0)))
}

$mutex = $null
$ownsMutex = $false
$subscription = $null
$sourceId = 'WinSlim.USBLinker.' + [Guid]::NewGuid().ToString('N')
$powerId = $sourceId + '.Resume'
$powerSubscription = $null
$exitCode = 0
try {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try { $sid = $identity.User.Value } finally { $identity.Dispose() }
    $mutex = New-Object Threading.Mutex($false, ('Global\WinSlim.USBLinker.' + $sid))
    try { $ownsMutex = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $ownsMutex = $true }
    if (-not $ownsMutex) { exit 0 }
    [void][IO.Directory]::CreateDirectory($script:StateDirectory)
    if ([string]::IsNullOrWhiteSpace($script:Desktop)) { throw 'No se pudo localizar el escritorio del usuario.' }
    $script:Shell = New-Object -ComObject WScript.Shell
    Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; namespace WinSlimUSBLinker { public static class Native { [DllImport("shell32.dll", CharSet=CharSet.Unicode)] public static extern void SHChangeNotify(int eventId, uint flags, string path, IntPtr item2); } }'
    try { Clear-StaleTemporaryFiles } catch { Write-MonitorLog ('No se pueden revisar los temporales: ' + $_.Exception.Message) }
    $script:Records = @(Read-State)
    $started = [DateTime]::UtcNow
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $schedule = New-MonitorSchedule
    $nextSubscriptionAttempt = 0L
    $previous = $null
    $statusWritten = $false
    while ($true) {
        $now = $clock.ElapsedMilliseconds
        if ($now -ge $nextSubscriptionAttempt) {
            if ($null -eq $subscription) {
                try {
                    Register-WmiEvent -Class Win32_VolumeChangeEvent -SourceIdentifier $sourceId -ErrorAction Stop | Out-Null
                    $subscription = Get-EventSubscriber -SourceIdentifier $sourceId -ErrorAction Stop
                    $schedule.Full = $now
                } catch { Write-MonitorLog ('Eventos de volumen no disponibles. ' + $_.Exception.Message) }
            }
            if ($null -eq $powerSubscription) {
                try {
                    Register-WmiEvent -Query 'SELECT * FROM Win32_PowerManagementEvent WHERE EventType = 18 OR EventType = 7' -SourceIdentifier $powerId -ErrorAction Stop | Out-Null
                    $powerSubscription = Get-EventSubscriber -SourceIdentifier $powerId -ErrorAction Stop
                } catch { Write-MonitorLog ('Eventos de reanudación no disponibles. ' + $_.Exception.Message) }
            }
            $nextSubscriptionAttempt = $now + 300000
        }
        # The private monitor session subscribes to two sources. Only its main thread touches files.
        Receive-MonitorEvents $schedule $now
        if ($now -ge $schedule.Full -or $now -ge $schedule.Probe) {
            $full = $now -ge $schedule.Full
            try {
                $drives = [IO.DriveInfo]::GetDrives()
                if (-not $full -and (Test-DrivesChanged $previous $drives)) {
                    Set-MonitorChange $schedule $now $false
                    $full = $true
                }
                if ($full) {
                    $previous = Get-DriveSnapshot -Drives $drives
                    $success = Invoke-Reconcile $previous
                    if (-not $statusWritten) {
                        Write-AtomicJson $script:ReadyPath @{ PID = $PID; SID = $sid; SessionId = [Diagnostics.Process]::GetCurrentProcess().SessionId; Version = '25.1'; Engine = 'powershell'; StartedUtc = $started.ToString('o') }
                        $statusWritten = $true
                    }
                } else { $success = $true }
            } catch {
                $success = $false
                Write-MonitorLog ('No se pueden comprobar las unidades: ' + $_.Exception.Message)
            }
            Complete-MonitorCheck $schedule $clock.ElapsedMilliseconds $full $success ($null -ne $subscription)
        }
        $due = [Math]::Min([long]$schedule.Full, [long]$schedule.Probe)
        if ($null -eq $subscription -or $null -eq $powerSubscription) { $due = [Math]::Min($due, $nextSubscriptionAttempt) }
        Wait-MonitorEvent ($due - $clock.ElapsedMilliseconds)
    }
} catch {
    $exitCode = 1
    Write-MonitorLog ('Error fatal: ' + $_.Exception.Message)
} finally {
    foreach ($sourceIdToRemove in @($sourceId, $powerId)) {
        Unregister-Event -SourceIdentifier $sourceIdToRemove -ErrorAction SilentlyContinue
        Get-Event -SourceIdentifier $sourceIdToRemove -ErrorAction SilentlyContinue | Remove-Event -ErrorAction SilentlyContinue
    }
    if ($null -ne $script:Shell) { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($script:Shell) }
    if ($ownsMutex) {
        if ([IO.File]::Exists($script:ReadyPath)) { try { [IO.File]::Delete($script:ReadyPath) } catch { } }
        $mutex.ReleaseMutex()
    }
    if ($null -ne $mutex) { $mutex.Dispose() }
}
exit $exitCode
'@

$VBSContent = @'
Option Explicit
Dim shell, fso, monitor, powershell, command, result, attempt
On Error Resume Next
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
If Err.Number <> 0 Then WScript.Quit 1
monitor = fso.BuildPath(fso.GetParentFolderName(WScript.ScriptFullName), "USB_Monitor.ps1")
powershell = shell.ExpandEnvironmentStrings("%WINDIR%\System32\WindowsPowerShell\v1.0\powershell.exe")
command = Chr(34) & powershell & Chr(34) & " -NoLogo -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File " & Chr(34) & monitor & Chr(34)
' The default gen0 budget grows with CPU cache size; 4 MB keeps the resident
' monitor about 15 MB smaller. The CLR ignores it if unsupported.
shell.Environment("Process")("COMPlus_GCgen0size") = "0x400000"
Err.Clear
' Exit code 0: normal stop or another instance already serves this user.
' Failures are retried here instead of relying on how Task Scheduler treats exit codes.
For attempt = 1 To 4
    result = shell.Run(command, 0, True)
    If Err.Number <> 0 Then WScript.Quit 1
    If result = 0 Or attempt = 4 Then Exit For
    WScript.Sleep 60000
Next
WScript.Quit result
'@

function Write-InstallLog {
    param([string]$Status, [string]$Message)
    # Callers run hidden (StartExperience); this file is the only record of the outcome.
    try {
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($InstallLog))
        $line = '{0:yyyy-MM-dd HH:mm:ss} | [USBLinker] | [{1}] | {2}{3}' -f (Get-Date), $Status, $Message, [Environment]::NewLine
        [IO.File]::AppendAllText($InstallLog, $line, (New-Object Text.UTF8Encoding($false)))
    }
    catch { }
}

function Assert-PlainInstallPath {
    param([string]$Path)
    $candidate = [IO.Path]::GetFullPath($Path)
    while ($candidate) {
        if (Test-Path -LiteralPath $candidate) {
            $item = Get-Item -LiteralPath $candidate -Force
            if (-not $item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
                throw "Installation path is not a plain directory: $candidate"
            }
        }
        $parent = [IO.Path]::GetDirectoryName($candidate)
        if ($candidate -eq $parent) { break }
        $candidate = $parent
    }
}

function Get-NativePayloadIssue {
    # $null when the payload binary can be installed; otherwise the reason it cannot.
    try {
        if (-not $PayloadExe -or -not (Test-Path -LiteralPath $PayloadExe -PathType Leaf)) { return 'USBLinker.exe is not next to the installer' }
        if ((Get-Item -LiteralPath $PayloadExe -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { return 'USBLinker.exe is a link' }
        $version = [Diagnostics.FileVersionInfo]::GetVersionInfo($PayloadExe).FileVersion
        if ($version -ne ($ProductVersion + '.0.0')) { return ('USBLinker.exe is version {0}, expected {1}' -f $version, $ProductVersion) }
    }
    catch { return ('USBLinker.exe could not be inspected: ' + $_.Exception.Message) }
    return $null
}

function Get-FallbackIssue {
    # $null when the PowerShell fallback can run; otherwise the reason it cannot.
    foreach ($binary in @($WscriptPath, $PowerShellPath)) {
        if (-not (Test-Path -LiteralPath $binary -PathType Leaf)) { return "required Windows component missing: $binary" }
    }
    try {
        $probe = Join-Path $stage 'CheckVBScript.vbs'
        [IO.File]::WriteAllText($probe, 'WScript.Quit 0', [Text.Encoding]::Unicode)
        $probeProcess = Start-Process -FilePath $WscriptPath -ArgumentList ('//B //NoLogo "' + $probe + '"') -WindowStyle Hidden -PassThru
        if (-not $probeProcess.WaitForExit(10000)) {
            $probeProcess.Kill()
            return 'VBScript did not respond'
        }
        if ($probeProcess.ExitCode -ne 0) { return 'VBScript is unavailable or disabled' }
    }
    catch { return ('VBScript could not start: ' + $_.Exception.Message) }
    return $null
}

function Get-USBLinkerProcess {
    # Get-Process.CommandLine is unavailable in Windows PowerShell 5.1.
    $processes = Get-CimInstance Win32_Process -Filter "Name='powershell.exe' OR Name='pwsh.exe' OR Name='wscript.exe' OR Name='USBLinker.exe'"
    foreach ($process in $processes) {
        $command = [string]$process.CommandLine
        if ($process.Name -ieq 'USBLinker.exe') {
            # By image path, so a copy elsewhere (a build output, a download) is never touched.
            if ([string]$process.ExecutablePath -ieq $MonitorExe) { $process }
        }
        elseif ($process.Name -ieq 'wscript.exe') {
            $pattern = '(?i)(?:^|\s)"?' + [regex]::Escape($LauncherVBS) + '"?(?=\s|$)'
            if ($command -match $pattern) { $process }
        }
        elseif ($command -match '(?i)(?:^|\s)-(?:File|f)\s+(?:"(?<script>[^"]+)"|(?<script>[^\s"]+))') {
            try {
                if ([IO.Path]::GetFullPath($Matches.script) -ieq $MonitorScript) { $process }
            }
            catch { }
        }
    }
}

function Stop-USBLinkerProcess {
    # Launchers first, so none of them can restart a monitor stopped here.
    foreach ($process in @(Get-USBLinkerProcess | Sort-Object { $_.Name -ine 'wscript.exe' })) {
        # Recheck creation time so a recycled PID cannot identify an unrelated process.
        $live = Get-CimInstance Win32_Process -Filter "ProcessId=$($process.ProcessId)"
        if ($live -and $live.CreationDate -eq $process.CreationDate) {
            try { $result = Invoke-CimMethod -InputObject $live -MethodName Terminate }
            catch { continue } # Exited in the meantime; the wait below confirms every process is gone.
            if ($result.ReturnValue -notin @(0, 21)) { throw "Could not stop USBLinker PID $($live.ProcessId)." }
        }
    }
    $deadline = [DateTime]::UtcNow.AddSeconds(10)
    while (@(Get-USBLinkerProcess).Count -gt 0) {
        if ([DateTime]::UtcNow -ge $deadline) { throw 'Previous USBLinker processes did not stop.' }
        Start-Sleep -Milliseconds 250
    }
}

function New-USBLinkerTaskDefinition {
    param($Scheduler, [string]$Engine)
    $definition = $Scheduler.NewTask(0)
    $definition.RegistrationInfo.Description = 'WinSlim USBLinker ' + $ProductVersion + ' (' + $Engine + ' monitor): per-user storage shortcuts.'
    $definition.Principal.GroupId = 'S-1-5-32-545' # BUILTIN\Users, locale-independent.
    $definition.Principal.RunLevel = 0 # TASK_RUNLEVEL_LUA
    $definition.Principal.LogonType = 4 # TASK_LOGON_GROUP
    $trigger = $definition.Triggers.Create(9) # At logon of any member of the group.
    $trigger.Enabled = $true
    $action = $definition.Actions.Create(0)
    if ($Engine -eq 'native') {
        # A GUI-subsystem binary has no console window to hide, so it needs no launcher.
        $action.Path = $MonitorExe
    }
    else {
        $action.Path = $WscriptPath
        $action.Arguments = '//B //NoLogo "' + $LauncherVBS + '"'
    }
    $action.WorkingDirectory = $InstallPath
    $settings = $definition.Settings
    $settings.Enabled = $true
    $settings.AllowDemandStart = $true
    $settings.DisallowStartIfOnBatteries = $false
    $settings.StopIfGoingOnBatteries = $false
    $settings.RunOnlyIfIdle = $false
    $settings.RunOnlyIfNetworkAvailable = $false
    $settings.ExecutionTimeLimit = 'PT0S'
    $settings.MultipleInstances = 0 # Parallel users; monitor mutex prevents per-user duplicates.
    $settings.RestartInterval = 'PT1M'
    $settings.RestartCount = 3
    $settings.StartWhenAvailable = $true
    $settings.Priority = 7 # Below normal: games and foreground work always win the CPU.
    return $definition
}

function Test-USBLinkerReady {
    param($Process, [string]$Engine)
    try {
        $owner = Invoke-CimMethod -InputObject $Process -MethodName GetOwnerSid
        if ($owner.ReturnValue -ne 0) { return $false }
        $profile = Get-CimInstance Win32_UserProfile -Filter "SID='$($owner.Sid)'"
        if (-not $profile.LocalPath) { return $false }
        $localAppData = Join-Path $profile.LocalPath 'AppData\Local'
        $key = 'Registry::HKEY_USERS\' + $owner.Sid + '\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'
        $configured = (Get-ItemProperty -LiteralPath $key -Name 'Local AppData' -ErrorAction SilentlyContinue).'Local AppData'
        if ($configured) {
            $configured = [regex]::Replace($configured, '(?i)%USERPROFILE%', [Text.RegularExpressions.MatchEvaluator]{ param($m) $profile.LocalPath })
            $localAppData = [Environment]::ExpandEnvironmentVariables($configured)
        }
        $readyPath = Join-Path $localAppData 'WinSlim\USBLinker\ready.json'
        $ready = Get-Content -LiteralPath $readyPath -Raw | ConvertFrom-Json
        return ($ready.PID -eq $Process.ProcessId -and $ready.SID -eq $owner.Sid -and
            $ready.Version -eq $ProductVersion -and $ready.Engine -eq $Engine -and
            [DateTime]::Parse($ready.StartedUtc).ToUniversalTime() -ge $Process.CreationDate.ToUniversalTime().AddSeconds(-2))
    }
    catch { return $false }
}

function Move-StagedFile {
    param([string]$Staged, [string]$Target)
    if ([IO.File]::Exists($Target)) { [IO.File]::Replace($Staged, $Target, [System.Management.Automation.Language.NullString]::Value) }
    else { [IO.File]::Move($Staged, $Target) }
}

function Reset-FileAcl {
    param([string]$Path)
    # Inherit the folder's protected ACL: users may read and execute, never modify.
    $fileAcl = New-Object Security.AccessControl.FileSecurity
    $fileAcl.SetAccessRuleProtection($false, $false)
    Set-Acl -LiteralPath $Path -AclObject $fileAcl
}

function Install-EngineFiles {
    param([string]$Engine)
    # Places one engine's files and retires the other's. Every file replaced or removed here was
    # saved in $oldFiles first, so a rollback can restore it.
    if ($Engine -eq 'native') {
        if ($copyNative) { Move-StagedFile (Join-Path $stage 'USBLinker.exe') $MonitorExe }
        $keep = @($MonitorExe)
        $retire = @($MonitorScript, $LauncherVBS)
    }
    else {
        Move-StagedFile (Join-Path $stage 'USB_Monitor.ps1') $MonitorScript
        Move-StagedFile (Join-Path $stage 'StartMonitor.vbs') $LauncherVBS
        $keep = @($MonitorScript, $LauncherVBS)
        # A binary that ships with the payload stays where the image put it.
        $retire = if ($copyNative) { @($MonitorExe) } else { @() }
    }
    foreach ($file in $keep) { Reset-FileAcl $file }
    foreach ($file in $retire) {
        # Leftovers are harmless once the task points at the other engine.
        try { if ([IO.File]::Exists($file)) { [IO.File]::Delete($file) } }
        catch { Write-InstallLog 'WARN' ('Could not remove ' + $file + ': ' + $_.Exception.Message) }
    }
}

function Start-USBLinkerSessions {
    # Returns Confirmed, Deferred, LaunchFailed or Timeout.
    param($Task, [string]$Engine)
    # Run in desktop sessions rather than under the possibly different installer account.
    $sessions = @{}
    $seenUsers = @{}
    foreach ($explorer in @(Get-CimInstance Win32_Process -Filter "Name='explorer.exe'")) {
        if ($explorer.SessionId -le 0) { continue }
        $owner = Invoke-CimMethod -InputObject $explorer -MethodName GetOwnerSid
        if ($owner.ReturnValue -eq 0 -and -not $seenUsers.ContainsKey($owner.Sid)) {
            $sessions[[int]$explorer.SessionId] = $owner.Sid
            $seenUsers[$owner.Sid] = $true
        }
    }
    $currentSession = [Diagnostics.Process]::GetCurrentProcess().SessionId
    if ($currentSession -gt 0 -and $sessions.Count -eq 0) { $sessions[$currentSession] = '' }
    if ($sessions.Count -eq 0) { return 'Deferred' }
    foreach ($session in @($sessions.Keys)) {
        try { $null = $Task.RunEx($null, 4, [int]$session, $null) }
        catch {
            Write-InstallLog 'WARN' ('Could not start the {0} monitor in session {1}: {2}' -f $Engine, $session, $_.Exception.Message)
            return 'LaunchFailed'
        }
    }
    $started = [DateTime]::UtcNow
    $deadline = $started.AddSeconds(45)
    $processSeen = $false
    while ($true) {
        $processes = @(Get-USBLinkerProcess | Where-Object { $_.Name -ine 'wscript.exe' })
        if ($Engine -eq 'native') { $processes = @($processes | Where-Object { $_.Name -ieq 'USBLinker.exe' }) }
        if ($processes.Count -gt 0) { $processSeen = $true }
        foreach ($process in $processes) {
            if ((Test-USBLinkerReady $process $Engine)) {
                $owner = Invoke-CimMethod -InputObject $process -MethodName GetOwnerSid
                foreach ($session in @($sessions.Keys)) {
                    if ($sessions[$session] -eq $owner.Sid -or ($sessions[$session] -eq '' -and $session -eq $process.SessionId)) { $sessions.Remove($session) }
                }
            }
        }
        if ($sessions.Count -eq 0) { return 'Confirmed' }
        $now = [DateTime]::UtcNow
        if ($now -ge $deadline) { return 'Timeout' }
        # A binary blocked at launch never shows up at all; no need to wait the full period.
        if ($Engine -eq 'native' -and -not $processSeen -and $now -ge $started.AddSeconds(15)) { return 'Timeout' }
        Start-Sleep -Milliseconds 500
    }
}

$installMutex = New-Object Threading.Mutex($false, 'Global\WinSlim.USBLinker.Install')
$installLock = $false
$stage = $null
$oldTask = $null
$oldDefinition = $null
$newTask = $null
$replacementStarted = $false
$registered = $false
$managedFiles = @()
$oldFiles = @{}
$oldFileAcls = @{}
$oldAcl = $null
$freshInstall = $false
$copyNative = $false
$engine = $null
$startup = $null
$startupWarning = $null
$success = $false
$rollbackComplete = $true
try {
    try { $installLock = $installMutex.WaitOne(0) }
    catch [Threading.AbandonedMutexException] { $installLock = $true }
    if (-not $installLock) { throw 'Another USBLinker installation is running.' }
    Assert-PlainInstallPath $InstallPath
    $parseTokens = $null
    $parseErrors = $null
    $null = [Management.Automation.Language.Parser]::ParseInput($MonitorContent, [ref]$parseTokens, [ref]$parseErrors)
    if ($parseErrors.Count) { throw "Monitor syntax check failed: $($parseErrors -join '; ')" }
    $nativeIssue = Get-NativePayloadIssue
    # Installed from its component folder (StartExperience), the binary is already in place.
    $copyNative = -not $nativeIssue -and -not ([IO.Path]::GetFullPath($PayloadExe) -ieq [IO.Path]::GetFullPath($MonitorExe))

    $scheduler = New-Object -ComObject Schedule.Service
    $scheduler.Connect()
    $taskFolder = $scheduler.GetFolder('\')
    try { $oldTask = $taskFolder.GetTask($TaskName) }
    catch {
        # COM errors may be wrapped in MethodInvocationException by Windows PowerShell.
        $errorCode = $_.Exception.HResult
        if ($_.Exception.InnerException) { $errorCode = $_.Exception.InnerException.HResult }
        if ($errorCode -ne -2147024894) { throw } # ERROR_FILE_NOT_FOUND only.
    }
    if ($oldTask) {
        $oldDefinition = $oldTask.Definition
        $oldEnabled = $oldTask.Enabled
    }
    $definitions = @{ native = (New-USBLinkerTaskDefinition $scheduler 'native'); powershell = (New-USBLinkerTaskDefinition $scheduler 'powershell') }
    foreach ($definition in $definitions.Values) { $null = $taskFolder.RegisterTaskDefinition($TaskName, $definition, 1, 'S-1-5-32-545', $null, 4) } # Validate only.

    if (Test-Path -LiteralPath $InstallPath) { $oldAcl = Get-Acl -LiteralPath $InstallPath }
    $null = New-Item -ItemType Directory -Path $InstallPath -Force
    $managedFiles = @($MonitorScript, $LauncherVBS)
    if ($copyNative) { $managedFiles += $MonitorExe }
    foreach ($file in $managedFiles) {
        if (Test-Path -LiteralPath $file) {
            if ((Get-Item -LiteralPath $file -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Refusing linked install file: $file" }
            $oldFiles[$file] = [IO.File]::ReadAllBytes($file)
            $oldFileAcls[$file] = Get-Acl -LiteralPath $file
        }
        else { $oldFiles[$file] = $null }
    }
    $freshInstall = -not $oldTask -and @($managedFiles | Where-Object { $null -ne $oldFiles[$_] }).Count -eq 0
    $stage = Join-Path $InstallPath ('.update-' + [Guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path $stage
    # Keep recoverable copies on disk if rollback itself fails.
    foreach ($file in $managedFiles) {
        if ($null -ne $oldFiles[$file]) {
            [IO.File]::WriteAllBytes((Join-Path $stage ([IO.Path]::GetFileName($file) + '.previous')), $oldFiles[$file])
        }
    }
    if ($oldDefinition) { [IO.File]::WriteAllText((Join-Path $stage 'previous-task.xml'), $oldDefinition.XmlText, [Text.Encoding]::Unicode) }
    $encoding = New-Object Text.UTF8Encoding($true) # Preserve non-ASCII text in PS 5.1.
    [IO.File]::WriteAllText((Join-Path $stage 'USB_Monitor.ps1'), $MonitorContent, $encoding)
    [IO.File]::WriteAllText((Join-Path $stage 'StartMonitor.vbs'), $VBSContent, [Text.Encoding]::Unicode)
    if ($copyNative) {
        try { [IO.File]::Copy($PayloadExe, (Join-Path $stage 'USBLinker.exe')) }
        catch { $nativeIssue = 'USBLinker.exe could not be staged: ' + $_.Exception.Message }
    }
    $fallbackIssue = Get-FallbackIssue
    if ($nativeIssue -and $fallbackIssue) {
        throw ('No monitor engine can run (native: {0}; PowerShell: {1}); previous installation has been preserved.' -f $nativeIssue, $fallbackIssue)
    }
    $engines = @()
    if (-not $nativeIssue) { $engines += 'native' }
    if (-not $fallbackIssue) { $engines += 'powershell' }

    Write-Host ('Installing WinSlim USBLinker {0}...' -f $ProductVersion) -ForegroundColor Cyan
    Write-InstallLog 'INFO' ('Installing {0} ({1}); engines in order: {2}.' -f $ProductVersion, $(if ($freshInstall) { 'first install' } else { 'upgrade' }), ($engines -join ', '))
    if ($nativeIssue) { Write-InstallLog 'WARN' ('Native monitor unavailable: ' + $nativeIssue + '.') }
    if ($fallbackIssue) { Write-InstallLog 'WARN' ('PowerShell fallback unavailable: ' + $fallbackIssue + '.') }
    $replacementStarted = $true
    if ($oldTask) { $oldTask.Enabled = $false; $oldTask.Stop(0) }
    Stop-USBLinkerProcess

    # Executable code is admin-writable; per-user state lives in LocalAppData.
    $acl = New-Object Security.AccessControl.DirectorySecurity
    $acl.SetAccessRuleProtection($true, $false)
    foreach ($entry in @(@('S-1-5-18', 'FullControl'), @('S-1-5-32-544', 'FullControl'), @('S-1-5-32-545', 'ReadAndExecute'))) {
        $sid = New-Object Security.Principal.SecurityIdentifier($entry[0])
        $rule = New-Object Security.AccessControl.FileSystemAccessRule($sid, $entry[1], 'ContainerInherit,ObjectInherit', 'None', 'Allow')
        $acl.AddAccessRule($rule)
    }
    Set-Acl -LiteralPath $InstallPath -AclObject $acl

    foreach ($candidate in $engines) {
        try {
            Install-EngineFiles $candidate
            $newTask = $taskFolder.RegisterTaskDefinition($TaskName, $definitions[$candidate], 6, 'S-1-5-32-545', $null, 4)
        }
        catch {
            if ($candidate -eq $engines[-1]) { throw }
            Write-InstallLog 'WARN' ('Could not install the native monitor; switching to PowerShell: ' + $_.Exception.Message)
            continue
        }
        $registered = $true
        $engine = $candidate
        $startup = Start-USBLinkerSessions $newTask $candidate
        if ($startup -in @('Confirmed', 'Deferred')) { break }
        if ($candidate -ne $engines[-1]) {
            # Typically an antivirus blocking an unknown binary: the PowerShell monitor takes over.
            Write-Warning 'The native monitor did not confirm startup; switching to the PowerShell fallback.'
            Write-InstallLog 'WARN' 'The native monitor did not confirm startup; switching to the PowerShell fallback.'
            $newTask.Enabled = $false
            $newTask.Stop(0)
            Stop-USBLinkerProcess
        }
    }
    if ($startup -in @('LaunchFailed', 'Timeout')) {
        $startupWarning = 'Monitor did not confirm startup. See ' + $InstallLog + '.'
        # An upgrade returns to the version that worked; a first install has nothing better
        # to restore, so it keeps the task for the next logon (StartExperience reboots anyway).
        if (-not $freshInstall) { throw $startupWarning }
    }
    $success = $true
    $engineName = if ($engine -eq 'native') { 'native monitor' } else { 'PowerShell fallback monitor' }
    if ($startupWarning) {
        Write-Warning ($startupWarning + ' The task stays registered for the next logon.')
        Write-InstallLog 'WARN' ('Installed (' + $engineName + '), but ' + $startupWarning + ' The task stays registered for the next logon.')
    }
    elseif ($startup -eq 'Deferred') {
        Write-Host ('[OK] USBLinker installed (' + $engineName + '); no interactive session exists, so startup is deferred to the next user logon.') -ForegroundColor Green
        Write-InstallLog 'OK' ('Installed (' + $engineName + '); startup deferred to the next user logon.')
    }
    else {
        Write-Host ('[OK] USBLinker installed (' + $engineName + '); startup verified for available desktop sessions.') -ForegroundColor Green
        Write-InstallLog 'OK' ('Installed (' + $engineName + '); startup verified for available desktop sessions.')
    }
}
catch {
    $installFailure = $_
    Write-InstallLog 'ERROR' ('Installation failed: ' + $installFailure.Exception.Message)
    if ($replacementStarted) {
        try {
            if ($newTask) { $newTask.Enabled = $false; $newTask.Stop(0) }
            Stop-USBLinkerProcess
            foreach ($file in $managedFiles) {
                if ($null -ne $oldFiles[$file]) { [IO.File]::WriteAllBytes($file, $oldFiles[$file]) }
                elseif ([IO.File]::Exists($file)) { [IO.File]::Delete($file) }
                if ($oldFileAcls.ContainsKey($file)) { Set-Acl -LiteralPath $file -AclObject $oldFileAcls[$file] }
            }
            if ($oldAcl) { Set-Acl -LiteralPath $InstallPath -AclObject $oldAcl }
            if ($registered) {
                if ($oldDefinition) {
                    $principal = $oldDefinition.Principal
                    $account = if ($principal.GroupId) { $principal.GroupId } else { $principal.UserId }
                    $oldTask = $taskFolder.RegisterTaskDefinition($TaskName, $oldDefinition, 6, $account, $null, $principal.LogonType)
                }
                else { $taskFolder.DeleteTask($TaskName, 0) }
            }
            if ($oldTask) {
                $oldTask.Enabled = $oldEnabled
                if ($oldEnabled) { $null = $oldTask.Run($null) }
            }
        }
        catch {
            $rollbackComplete = $false
            Write-Warning "Rollback needs attention: $($_.Exception.Message). Recovery files: $stage"
            Write-InstallLog 'ERROR' "Rollback needs attention: $($_.Exception.Message). Recovery files: $stage"
        }
        if ($rollbackComplete) { Write-InstallLog 'INFO' 'Previous state restored.' }
    }
    throw $installFailure
}
finally {
    if ($stage -and $rollbackComplete) {
        # Exact staging files only: never recursively erase the component directory.
        foreach ($name in @('USB_Monitor.ps1', 'StartMonitor.vbs', 'USBLinker.exe', 'CheckVBScript.vbs', 'USB_Monitor.ps1.previous',
                'StartMonitor.vbs.previous', 'USBLinker.exe.previous', 'previous-task.xml')) {
            $file = Join-Path $stage $name
            if ([IO.File]::Exists($file)) { [IO.File]::Delete($file) }
        }
        if ([IO.Directory]::Exists($stage)) { [IO.Directory]::Delete($stage, $false) }
    }
    if ($installLock) { $installMutex.ReleaseMutex() }
    $installMutex.Dispose()
}

if ($success -and -not $KeepInstaller -and $PSCommandPath) {
    Remove-Item -LiteralPath $PSCommandPath -Force
}
