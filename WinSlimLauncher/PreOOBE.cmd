@echo off
setlocal EnableExtensions

title WinSlim - WINSLIM 11 INSTALLER
color 0B
mode con cols=76 lines=15 >nul 2>&1
cls

echo.
echo   =======================================================================
echo.
echo                       ###  WINSLIM 11 - INSTALLER ### 
echo.
echo.
echo                           Bienvenido a WinSlim 11
echo.
echo         Estamos preparando la instalacion y optimizacion del sistema.
echo.
echo         El proceso continuara automaticamente en el siguiente reinicio.
echo.
echo   ========================================================================

:: Exclusión de la carpeta en Defender
powershell.exe -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass ^
 -Command "if (Get-Command Add-MpPreference -ErrorAction SilentlyContinue) { Add-MpPreference -ExclusionPath 'C:\WSCore' -ErrorAction SilentlyContinue }" ^
 >nul 2>&1

:: Exclusión específica de DefenderOFF.exe
powershell.exe -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass ^
 -Command "if (Get-Command Add-MpPreference -ErrorAction SilentlyContinue) { Add-MpPreference -ExclusionPath 'C:\WSCore\Components\Hooks\DefenderControl\DefenderOFF.exe' -ErrorAction SilentlyContinue }" ^
 >nul 2>&1

:: Exclusión específica de DefenderON.exe
powershell.exe -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass ^
 -Command "if (Get-Command Add-MpPreference -ErrorAction SilentlyContinue) { Add-MpPreference -ExclusionPath 'C:\WSCore\Components\Hooks\DefenderControl\DefenderON.exe' -ErrorAction SilentlyContinue }" ^
 >nul 2>&1

:: Evitar ventana de descubrimiento y usar categoría privada por defecto
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Network" ^
 /v "NewNetworkWindowOff" /t REG_DWORD /d 1 /f ^
 >nul 2>&1

reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\NetworkListManager" ^
 /v "HideNewNetworkDialog" /t REG_DWORD /d 1 /f ^
 >nul 2>&1

reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\NetworkListManager" ^
 /v "DefaultNetworkCategory" /t REG_DWORD /d 1 /f ^
 >nul 2>&1

:: Evitar que el menú Inicio se abra automáticamente
:: durante el primer inicio de sesión de Windows 11
reg load "HKU\WinSlimDefault" "C:\Users\Default\NTUSER.DAT" ^
 >nul 2>&1

if not errorlevel 1 (
    reg add "HKU\WinSlimDefault\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" ^
     /v "StartShownOnUpgrade" /t REG_DWORD /d 1 /f ^
     >nul 2>&1

    reg unload "HKU\WinSlimDefault" ^
     >nul 2>&1
)

:: Aplicar también al usuario que ejecuta actualmente el script
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" ^
 /v "StartShownOnUpgrade" /t REG_DWORD /d 1 /f ^
 >nul 2>&1

:: Registro de WSLauncher en RunOnce para el siguiente inicio de sesión
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce" ^
 /v "WSLauncher" /t REG_SZ ^
 /d "wscript.exe C:\WSCore\Components\Hooks\WSLauncher\wslauncher2.vbs" /f ^
 >nul 2>&1

cls

echo.
echo   ========================================================================
echo.
echo                                 COMPLETADO!
echo.
echo                      Tu equipo se reiniciara en breve.
echo.
echo   ========================================================================

timeout /t 2 /nobreak >nul 2>&1

endlocal
exit /b 0