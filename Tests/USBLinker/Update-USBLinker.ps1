#Requires -Version 5.1
<#
Replaces the USBLinker installed on this WinSlim system with the version in the source
tree. The installer copies USBLinker.exe from alongside its script and handles replacement
and rollback. The first run keeps a backup of the original v23.3 installation.

  Install or reinstall : powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Tests\USBLinker\Update-USBLinker.ps1
  Back to the original : ... -File .\Tests\USBLinker\Update-USBLinker.ps1 -Restore
  Status only          : ... -File .\Tests\USBLinker\Update-USBLinker.ps1 -Status

Elevates itself when needed. Desktop and per-user state are those of the account that
launches the script; other accounts are left as they are.
#>
[CmdletBinding(DefaultParameterSetName = 'Install')]
param(
    [Parameter(ParameterSetName = 'Install')][string]$InstallerPath,
    [Parameter(ParameterSetName = 'Restore', Mandatory = $true)][switch]$Restore,
    [Parameter(ParameterSetName = 'Status', Mandatory = $true)][switch]$Status,
    [string]$UserDesktop = [Environment]::GetFolderPath([Environment+SpecialFolder]::DesktopDirectory),
    [string]$UserLocalAppData = [Environment]::GetFolderPath([Environment+SpecialFolder]::LocalApplicationData),
    [switch]$Relaunched
)

$ErrorActionPreference = 'Stop'
$ExpectedVersion = '25.0'
$InstallPath = Join-Path $env:SystemDrive 'WSCore\Components\Hooks\USBLinker'
$MonitorExe = Join-Path $InstallPath 'USBLinker.exe'
$MonitorScript = Join-Path $InstallPath 'USB_Monitor.ps1'
$LauncherVBS = Join-Path $InstallPath 'StartMonitor.vbs'
$TaskName = 'WinSlim_USB_Monitor'
$BackupPath = Join-Path $env:SystemDrive 'WSCore\Backups\USBLinker\original'
$InstallLog = Join-Path $env:SystemDrive 'WSCore\Logs\USBLinker_Install.log'
$StateDirectory = Join-Path $UserLocalAppData 'WinSlim\USBLinker'
$PowerShellPath = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
$ExplorerPath = Join-Path $env:WINDIR 'explorer.exe'

function Write-Step([string]$Text) { Write-Host ('>> ' + $Text) -ForegroundColor Cyan }
function Write-Check([bool]$Ok, [string]$Text) {
    if ($Ok) { Write-Host ('   [OK]    ' + $Text) -ForegroundColor Green }
    else { Write-Host ('   [FALLO] ' + $Text) -ForegroundColor Red }
    return $Ok
}

function Test-Elevated {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try { return (New-Object Security.Principal.WindowsPrincipal($identity)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) }
    finally { $identity.Dispose() }
}

function ConvertTo-Sid([string]$Account) {
    # Task Scheduler may report a principal by SID or by localized name ("Usuarios").
    if ([string]::IsNullOrEmpty($Account) -or $Account -match '^S-1-') { return $Account }
    try { return (New-Object Security.Principal.NTAccount($Account)).Translate([Security.Principal.SecurityIdentifier]).Value }
    catch { return $Account }
}

function Test-NativeTask {
    # The scheduled task tells which engine is installed: the binary itself, or the VBS launcher.
    $task = Get-ScheduledTask -TaskName $TaskName -TaskPath '\' -ErrorAction SilentlyContinue
    return ($null -ne $task -and [string](@($task.Actions)[0].Execute) -ieq $MonitorExe -and [IO.File]::Exists($MonitorExe))
}

function Get-InstalledVersion {
    if (Test-NativeTask) {
        $info = [Diagnostics.FileVersionInfo]::GetVersionInfo($MonitorExe)
        return ('{0}.{1}' -f $info.FileMajorPart, $info.FileMinorPart)
    }
    if (-not [IO.File]::Exists($MonitorScript)) { return $null }
    if ([IO.File]::ReadAllText($MonitorScript) -match '# WinSlim USBLinker monitor (\d+\.\d+)') { return $Matches[1] }
    return 'v23.3' # Versions before 24.0 carry no header.
}

function Get-ShortcutKind([string]$Path, $Shell) {
    $shortcut = $Shell.CreateShortcut($Path)
    try {
        if ($shortcut.Description -like 'WinSlim.USBLinker:*') { return '24' }
        if ($shortcut.TargetPath -eq $ExplorerPath -and $shortcut.Arguments -match '^[A-Z]:\\$' -and
            [string]::IsNullOrEmpty($shortcut.Description) -and $shortcut.IconLocation -match 'imageres\.dll,-35$') { return 'v23.3' }
        return $null
    }
    finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shortcut) }
}

function Get-MonitorProcesses {
    # Exact launcher, monitor and binary paths, so unrelated PowerShell, WSH or copies never match.
    $pattern = '(?i)' + [regex]::Escape($MonitorScript) + '|' + [regex]::Escape($LauncherVBS)
    @(Get-CimInstance Win32_Process -Filter "Name='powershell.exe' OR Name='wscript.exe' OR Name='USBLinker.exe'" |
        Where-Object { $_.ProcessId -ne $PID -and ([string]$_.CommandLine -match $pattern -or [string]$_.ExecutablePath -ieq $MonitorExe) })
}

function Stop-MonitorProcesses {
    # Launchers first, so none of them can restart a monitor stopped here.
    foreach ($process in @(Get-MonitorProcesses | Sort-Object { $_.Name -ine 'wscript.exe' })) {
        try { Stop-Process -Id $process.ProcessId -Force -ErrorAction Stop } catch { }
    }
    $deadline = [DateTime]::UtcNow.AddSeconds(10)
    while (@(Get-MonitorProcesses).Count -gt 0) {
        if ([DateTime]::UtcNow -ge $deadline) { throw 'Los procesos de USBLinker no se detuvieron en 10 segundos.' }
        Start-Sleep -Milliseconds 250
    }
}

function Show-Status {
    # Returns $true when the new version is installed and serving this user.
    $healthy = $true
    $version = Get-InstalledVersion
    $engine = if (-not $version) { '' } elseif (Test-NativeTask) { ' (motor nativo, USBLinker.exe)' } else { ' (motor PowerShell)' }
    Write-Step 'Estado de USBLinker'
    Write-Host ('   Versión instalada : ' + $(if ($version) { $version + $engine } else { 'ninguna' }))

    $task = Get-ScheduledTask -TaskName $TaskName -TaskPath '\' -ErrorAction SilentlyContinue
    if ($task) {
        $principal = if ($task.Principal.GroupId) { 'grupo ' + $task.Principal.GroupId } else { 'usuario ' + $task.Principal.UserId }
        Write-Host ('   Tarea             : {0}, nivel {1}, estado {2}' -f $principal, $task.Principal.RunLevel, $task.State)
    }
    else { Write-Host '   Tarea             : no existe' }

    $processes = @(Get-MonitorProcesses)
    Write-Host ('   Procesos          : ' + $(if ($processes.Count) { ($processes | ForEach-Object { '{0} {1}' -f $_.ProcessId, $_.Name }) -join ', ' } else { 'ninguno visible' }))
    if (-not (Test-Elevated)) { Write-Host '                       (sin elevar no se ven los procesos elevados de la v23.3)' -ForegroundColor DarkGray }

    $ready = $null
    $readyPath = Join-Path $StateDirectory 'ready.json'
    if ([IO.File]::Exists($readyPath)) { try { $ready = [IO.File]::ReadAllText($readyPath) | ConvertFrom-Json } catch { } }
    $monitorAlive = $null -ne $ready -and $null -ne (Get-Process -Id $ready.PID -ErrorAction SilentlyContinue)
    $readyEngine = if ($ready -and $ready.Engine) { $ready.Engine } else { 'powershell' } # 24.0 wrote no engine.
    Write-Host ('   Monitor del usuario: ' + $(if ($monitorAlive) { 'activo, PID {0}, versión {1}, motor {2}' -f $ready.PID, $ready.Version, $readyEngine } else { 'sin monitor activo' }))
    if ($monitorAlive) {
        $memory = Get-Process -Id $ready.PID -ErrorAction SilentlyContinue
        if ($memory) { Write-Host ('   Memoria privada   : {0:N1} MB' -f ($memory.PrivateMemorySize64 / 1MB)) }
    }

    $shell = New-Object -ComObject WScript.Shell
    $kinds = @{ '24' = 0; 'v23.3' = 0 }
    try {
        foreach ($link in @(Get-ChildItem -LiteralPath $UserDesktop -Filter '*.lnk' -File -Force -ErrorAction SilentlyContinue)) {
            $kind = Get-ShortcutKind $link.FullName $shell
            if ($kind) { $kinds[$kind]++ }
        }
    }
    finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shell) }
    Write-Host ('   Escritorio        : {0} accesos propios (24.0+), {1} de la v23.3 ({2})' -f $kinds['24'], $kinds['v23.3'], $UserDesktop)
    Write-Host ('   Migración v23.3   : ' + $(if ([IO.File]::Exists((Join-Path $StateDirectory 'legacy-v23.done'))) { 'hecha' } else { 'pendiente' }))
    Write-Host ('   Copia original    : ' + $(if ([IO.Directory]::Exists($BackupPath)) { $BackupPath } else { 'no existe' }))

    if ($version -eq $ExpectedVersion) {
        $healthy = (Write-Check ($null -ne $task -and (ConvertTo-Sid $task.Principal.GroupId) -eq 'S-1-5-32-545' -and [string]$task.Principal.RunLevel -eq 'Limited') 'Tarea por usuario sin privilegios elevados') -and $healthy
        $healthy = (Write-Check ($monitorAlive -and $ready.Version -eq $ExpectedVersion) ('Monitor ' + $ExpectedVersion + ' en ejecución para este usuario')) -and $healthy
        $healthy = (Write-Check ($kinds['v23.3'] -eq 0) 'Sin accesos antiguos duplicados en el escritorio') -and $healthy
    }
    else { $healthy = $false }

    foreach ($log in @($InstallLog, (Join-Path $StateDirectory 'monitor.log'))) {
        if ([IO.File]::Exists($log)) {
            Write-Host ('   --- ' + $log) -ForegroundColor DarkGray
            Get-Content -LiteralPath $log -Encoding UTF8 -Tail 8 | ForEach-Object { Write-Host ('   ' + $_) -ForegroundColor DarkGray }
        }
    }
    return $healthy
}

function Save-OriginalBackup {
    if ([IO.Directory]::Exists($BackupPath)) { Write-Host ('   Se conserva la copia original existente: ' + $BackupPath); return }
    if ((Get-InstalledVersion) -ne 'v23.3') { Write-Host '   No hay una versión original que guardar.'; return }
    # Built under a temporary name so an interrupted copy is never taken for a complete one.
    $partial = $BackupPath + '.partial'
    if ([IO.Directory]::Exists($partial)) { [IO.Directory]::Delete($partial, $true) }
    [void][IO.Directory]::CreateDirectory((Join-Path $partial 'files'))
    [void][IO.Directory]::CreateDirectory((Join-Path $partial 'desktop'))
    foreach ($file in @($MonitorScript, $LauncherVBS)) {
        if ([IO.File]::Exists($file)) { Copy-Item -LiteralPath $file -Destination (Join-Path $partial ('files\' + [IO.Path]::GetFileName($file))) }
    }
    if (Get-ScheduledTask -TaskName $TaskName -TaskPath '\' -ErrorAction SilentlyContinue) {
        [IO.File]::WriteAllText((Join-Path $partial 'task.xml'), (Export-ScheduledTask -TaskName $TaskName -TaskPath '\'), [Text.Encoding]::Unicode)
    }
    $shell = New-Object -ComObject WScript.Shell
    try {
        foreach ($link in @(Get-ChildItem -LiteralPath $UserDesktop -Filter '*.lnk' -File -Force -ErrorAction SilentlyContinue)) {
            if ((Get-ShortcutKind $link.FullName $shell) -eq 'v23.3') { Copy-Item -LiteralPath $link.FullName -Destination (Join-Path $partial 'desktop') }
        }
    }
    finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($shell) }
    [IO.Directory]::Move($partial, $BackupPath)
    Write-Host ('   Copia original guardada en ' + $BackupPath)
}

function Install-NewVersion {
    if (-not $InstallerPath) { $InstallerPath = Join-Path $PSScriptRoot '..\..\WSCore\Components\Hooks\USBLinker\StorageLinker_Install.ps1' }
    $InstallerPath = (Resolve-Path -LiteralPath $InstallerPath).Path
    $errors = $null
    $null = [Management.Automation.Language.Parser]::ParseFile($InstallerPath, [ref]$null, [ref]$errors)
    if (@($errors).Count) { throw ('El instalador tiene errores de sintaxis: ' + ($errors -join '; ')) }

    Write-Step ('Versión instalada: ' + $(if (Get-InstalledVersion) { Get-InstalledVersion } else { 'ninguna' }) + ' -> instalando la del código fuente')
    Write-Step 'Copia de seguridad'
    Save-OriginalBackup

    # Let the installer back up the running version before replacing its binary or stopping it.
    Write-Step 'Ejecutando el instalador de USBLinker'
    # Out-Host keeps the installer's output out of this function's return value.
    & $PowerShellPath -NoProfile -ExecutionPolicy Bypass -File $InstallerPath -KeepInstaller | Out-Host
    $exitCode = $LASTEXITCODE

    Write-Step 'Verificación'
    $ok = Write-Check ($exitCode -eq 0) ('Código de salida del instalador: ' + $exitCode)
    $ok = (Show-Status) -and $ok
    return $ok
}

function Restore-OriginalVersion {
    if (-not [IO.File]::Exists((Join-Path $BackupPath 'task.xml'))) { throw ('No hay copia original completa en ' + $BackupPath) }
    Write-Step ('Restaurando la versión original desde ' + $BackupPath)

    $task = Get-ScheduledTask -TaskName $TaskName -TaskPath '\' -ErrorAction SilentlyContinue
    if ($task) { $null = $task | Disable-ScheduledTask; $null = $task | Stop-ScheduledTask -ErrorAction SilentlyContinue }
    Stop-MonitorProcesses
    if ([IO.File]::Exists($MonitorExe)) { [IO.File]::Delete($MonitorExe) } # The original had no binary.
    Write-Host '   Tarea y monitor detenidos.'

    # Remove only shortcuts whose bytes still match what 24.0+ recorded; the original
    # monitor recreates its own for connected drives within five seconds.
    $statePath = Join-Path $StateDirectory 'state.json'
    $removed = 0
    if ([IO.File]::Exists($statePath)) {
        foreach ($record in @(([IO.File]::ReadAllText($statePath) | ConvertFrom-Json).Records)) {
            if ([IO.File]::Exists($record.Path) -and (Get-FileHash -LiteralPath $record.Path -Algorithm SHA256).Hash -eq $record.Hash) {
                Remove-Item -LiteralPath $record.Path -Force
                $removed++
            }
        }
    }
    # Forget 24.0+ state so a later reinstall migrates the original shortcuts again.
    foreach ($name in @('state.json', 'ready.json', 'legacy-v23.done')) {
        $file = Join-Path $StateDirectory $name
        if ([IO.File]::Exists($file)) { [IO.File]::Delete($file) }
    }
    Write-Host ('   Accesos propios (24.0+) retirados: ' + $removed + '. Estado por usuario reiniciado (monitor.log se conserva).')

    foreach ($file in @($MonitorScript, $LauncherVBS)) {
        $saved = Join-Path $BackupPath ('files\' + [IO.Path]::GetFileName($file))
        if ([IO.File]::Exists($saved)) { Copy-Item -LiteralPath $saved -Destination $file -Force }
    }
    # 24.0 protects the folder with an explicit ACL; the original inherited it from C:\WSCore.
    $null = & icacls.exe $InstallPath /reset /T /Q
    if ($LASTEXITCODE -ne 0) { throw 'icacls no pudo restablecer los permisos heredados.' }
    Write-Host '   Archivos originales y permisos heredados restaurados.'

    if ($task) { $null = Unregister-ScheduledTask -TaskName $TaskName -TaskPath '\' -Confirm:$false }
    $null = Register-ScheduledTask -TaskName $TaskName -TaskPath '\' -Xml ([IO.File]::ReadAllText((Join-Path $BackupPath 'task.xml')))
    $null = Start-ScheduledTask -TaskName $TaskName -TaskPath '\'
    Write-Host '   Tarea original registrada e iniciada.'

    Write-Step 'Verificación'
    Start-Sleep -Seconds 6
    $ok = Write-Check ((Get-InstalledVersion) -eq 'v23.3') 'Archivos de la versión original en su sitio'
    $ok = (Write-Check (@(Get-MonitorProcesses | Where-Object Name -eq 'powershell.exe').Count -gt 0) 'Monitor original en ejecución') -and $ok
    $null = Show-Status
    Write-Host ('   Los accesos v23.3 guardados siguen en ' + (Join-Path $BackupPath 'desktop') + ' por si quieres copiarlos a mano.')
    return $ok
}

if ($Status) { $null = Show-Status; exit 0 }

if (-not (Test-Elevated)) {
    # Stage locally: user-session drives such as Google Drive may be invisible to the elevated token.
    $stage = Join-Path $env:TEMP 'USBLinker-Update'
    [void][IO.Directory]::CreateDirectory($stage)
    $script = Join-Path $stage 'Update-USBLinker.ps1'
    Copy-Item -LiteralPath $PSCommandPath -Destination $script -Force
    $arguments = '-NoProfile -ExecutionPolicy Bypass -File "{0}" -Relaunched -UserDesktop "{1}" -UserLocalAppData "{2}"' -f $script, $UserDesktop, $UserLocalAppData
    if ($Restore) { $arguments += ' -Restore' }
    else {
        if (-not $InstallerPath) { $InstallerPath = Join-Path $PSScriptRoot '..\..\WSCore\Components\Hooks\USBLinker\StorageLinker_Install.ps1' }
        $sourceInstaller = (Resolve-Path -LiteralPath $InstallerPath).Path
        $stagedInstaller = Join-Path $stage 'StorageLinker_Install.ps1'
        Copy-Item -LiteralPath $sourceInstaller -Destination $stagedInstaller -Force
        # The binary travels with the installer, as in the image.
        $sourceExe = Join-Path (Split-Path -Parent $sourceInstaller) 'USBLinker.exe'
        $stagedExe = Join-Path $stage 'USBLinker.exe'
        if ([IO.File]::Exists($sourceExe)) { Copy-Item -LiteralPath $sourceExe -Destination $stagedExe -Force }
        elseif ([IO.File]::Exists($stagedExe)) { Remove-Item -LiteralPath $stagedExe -Force }
        $arguments += ' -InstallerPath "' + $stagedInstaller + '"'
    }
    Write-Host 'Solicitando permisos de administrador...'
    $elevated = Start-Process -FilePath $PowerShellPath -ArgumentList $arguments -Verb RunAs -Wait -PassThru
    exit $elevated.ExitCode
}

$exitCode = 1
try {
    $ok = if ($Restore) { Restore-OriginalVersion } else { Install-NewVersion }
    if ($ok) { $exitCode = 0; Write-Host 'Completado correctamente.' -ForegroundColor Green }
    else { Write-Host 'Terminado con fallos; revisa las comprobaciones y los logs anteriores.' -ForegroundColor Yellow }
}
catch { Write-Host ('ERROR: ' + $_.Exception.Message) -ForegroundColor Red }
finally {
    if ($Relaunched) { $null = Read-Host 'Pulsa Enter para cerrar' }
}
exit $exitCode
