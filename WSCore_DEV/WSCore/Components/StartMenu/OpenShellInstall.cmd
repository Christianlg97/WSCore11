@echo off

:: ============================================================
:: Comprobar privilegios mediante NET SESSION y autoelevar
:: ============================================================

net session >nul 2>&1

if not "%errorlevel%"=="0" (
    echo Solicitando privilegios de administrador...

    powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
        "Start-Process -FilePath $env:ComSpec -ArgumentList '/d /c """"%~f0""""' -Verb RunAs"

    exit /b
)

:: === Matar el explorador de Windows para evitar el error 1603
taskkill /f /im explorer.exe >nul 2>&1
taskkill /f /im StartMenu.exe >nul 2>&1
timeout /t 1 /nobreak >nul

:: === Instalar sólo el menú de inicio de OpenShell en ruta personalizada de WinSlim
start /wait msiexec /i "%SystemDrive%\WSCore\Components\StartMenu\OpenShellSetup.msi" /qn ADDLOCAL=StartMenu APPLICATIONFOLDER="%SystemDrive%\WSCore\Components\StartMenu" ALLUSERS=1 /norestart

:: === Importar perfil visual desde XML
"%SystemDrive%\WSCore\Components\StartMenu\StartMenu.exe" -xml "%SystemDrive%\WSCore\Components\StartMenu\Settings.xml"

:: === Copiar accesos directos anclados
if not exist "%AppData%\OpenShell\Pinned" mkdir "%AppData%\OpenShell\Pinned"
xcopy "%SystemDrive%\WSCore\Components\Hooks\Shortcuts\*.lnk" "%AppData%\OpenShell\Pinned\" /Y /I >nul 2>&1

:: === Borrar únicamente el instalador
del /f /q "%SystemDrive%\WSCore\Components\StartMenu\OpenShellSetup.msi" >nul 2>&1

:: === Reiniciar el explorador
start explorer.exe

:: === Forzar aplicación de los cambios de shell para el usuario actual
rundll32.exe user32.dll,UpdatePerUserSystemParameters >nul 2>&1

exit /b