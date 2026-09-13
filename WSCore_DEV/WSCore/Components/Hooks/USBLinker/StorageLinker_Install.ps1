# =========================================================================================
# Script: Instalar_Unidades_a_Escritorio.ps1 (V23.3 - WinSlim Precision)
# Objetivo: <20MB RAM, Icono imageres,35, Filtro VTOYEFI y Limpieza Profunda.
# Autor: Antigravity (Powered by WinSlim 2026)
# =========================================================================================

$InstallPath = "C:\WSCore\Components\Hooks\USBLinker"
$MonitorScript = "$InstallPath\USB_Monitor.ps1"
$LauncherVBS = "$InstallPath\StartMonitor.vbs"

Write-Host "--- APLICANDO V23.3: FILTRO VTOYEFI + ICONO 35 + LIMPIEZA ---" -ForegroundColor Cyan

# 1. DESINSTALACIÓN Y LIMPIEZA PROFUNDA (VERSIÓN ANTERIOR)
Get-Process powershell -ErrorAction SilentlyContinue | Where-Object { 
    $c = "" ; try { $c = $_.CommandLine } catch {}
    $c -like "*USB_Monitor*"
} | Stop-Process -Force -ErrorAction SilentlyContinue

schtasks /delete /tn "WinSlim_USB_Monitor" /f 2>$null
Get-EventSubscriber | Unregister-Event -Force -ErrorAction SilentlyContinue

$desktop = [System.IO.Path]::Combine($env:USERPROFILE, "Desktop")
$ws = New-Object -ComObject WScript.Shell
Get-ChildItem "$desktop\*.lnk" -ErrorAction SilentlyContinue | ForEach-Object {
    try {
        $sc = $ws.CreateShortcut($_.FullName)
        if ($sc.Arguments -match '^[A-Z]:\\' -or $sc.TargetPath -match '^[A-Z]:\\') {
            Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue
        }
    }
    catch {}
}

if (Test-Path $InstallPath) { Remove-Item $InstallPath -Recurse -Force -ErrorAction SilentlyContinue }
New-Item -ItemType Directory -Path $InstallPath -Force | Out-Null

# 2. GENERAR MOTOR: MONITOR V23.3 (CON FILTRO VTOYEFI)
$MonitorContent = @'
Add-Type -TypeDefinition '
using System;
using System.Runtime.InteropServices;
public class WinSlimAPI {
    [DllImport("kernel32.dll")]
    public static extern bool SetProcessWorkingSetSize(IntPtr proc, int min, int max);
    [DllImport("shell32.dll")]
    public static extern void SHChangeNotify(int wEventId, int uFlags, IntPtr dwItem1, IntPtr dwItem2);
}'

$desktop = [System.IO.Path]::Combine($env:USERPROFILE, "Desktop")
$wsIn = New-Object -ComObject WScript.Shell
$lastHash = ""
$proc = [System.Diagnostics.Process]::GetCurrentProcess()

while ($true) {
    # Filtro: Removibles o Fixed (no C:), que estén Ready y que NO se llamen VTOYEFI
    $allDrives = [System.IO.DriveInfo]::GetDrives() | Where-Object { 
        ($_.DriveType -eq "Removable" -or ($_.DriveType -eq "Fixed" -and $_.Name -ne "C:\")) -and 
        $_.IsReady -and 
        $_.VolumeLabel -ne "VTOYEFI"
    }

    $hash = ($allDrives | ForEach-Object { $_.Name + $_.VolumeLabel }) -join ""
    
    if ($hash -ne $lastHash) {
        $validFiles = @()
        foreach ($d in $allDrives) {
            $letter = $d.Name.Substring(0,2)
            $label = if ($d.VolumeLabel) { $d.VolumeLabel } else { "Unidad " }
            $fileName = "$label ($($letter[0])).lnk"
            $validFiles += $fileName
            $path = [System.IO.Path]::Combine($desktop, $fileName)
            
            if (-not (Test-Path $path)) {
                $s = $wsIn.CreateShortcut($path)
                $s.TargetPath = "explorer.exe"
                $s.Arguments = "$letter\"
                $s.IconLocation = "imageres.dll,-35"
                $s.Save()
            }
        }

        # Limpieza de iconos cuando la unidad se desconecta
        Get-ChildItem "$desktop\*.lnk" -ErrorAction SilentlyContinue | ForEach-Object {
            try {
                $sc = $wsIn.CreateShortcut($_.FullName)
                if ($sc.Arguments -match '^[A-Z]:\\' -and $validFiles -notcontains $_.Name) {
                    Remove-Item $_.FullName -Force
                }
            } catch {}
        }
        
        # Refresco de Shell (0x00001000 = SHCNE_UPDATEDIR)
        [WinSlimAPI]::SHChangeNotify(0x00001000, 0x0001, [IntPtr]::Zero, [IntPtr]::Zero)
        $lastHash = $hash
        
        # Trim de memoria post-acción
        [System.GC]::Collect()
        [WinSlimAPI]::SetProcessWorkingSetSize($proc.Handle, -1, -1)
    }

    Start-Sleep -Seconds 5
}
'@

[System.IO.File]::WriteAllText($MonitorScript, $MonitorContent)

# 3. LANZADOR VBS
$VBSContent = 'CreateObject("WScript.Shell").Run "powershell.exe -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File ""' + $MonitorScript + '""", 0, False'
[System.IO.File]::WriteAllText($LauncherVBS, $VBSContent)

# 4. INSTALACIÓN DE TAREA E INICIO
schtasks /create /tn "WinSlim_USB_Monitor" /tr "wscript.exe `"$LauncherVBS`"" /sc onlogon /rl HIGHEST /f | Out-Null
Start-Process "wscript.exe" -ArgumentList "`"$LauncherVBS`""

Write-Host ""
Write-Host "[OK] V23.3 DESPLEGADA." -ForegroundColor Green
Write-Host "[!] Filtro activo: Se ignoran unidades 'VTOYEFI'." -ForegroundColor Yellow
Write-Host "[!] Icono forzado: imageres,35." -ForegroundColor White

# 5. AUTO-ELIMINACIÓN (Esto cierra el flujo del archivo)
Remove-Item $PSCommandPath -Force