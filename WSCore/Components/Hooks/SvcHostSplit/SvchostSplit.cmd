@echo off
setlocal EnableExtensions

title WinSlim - Dynamic SvcHostSplitThresholdInKB

echo.
echo ============================================================
echo  WinSlim 11 - Dynamic SvcHostSplitThresholdInKB
echo ============================================================
echo.

net session >nul 2>&1

if not "%errorlevel%"=="0" (
    echo Solicitando privilegios de administrador...

    powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
        "Start-Process -FilePath $env:ComSpec -ArgumentList '/d /c """"%~f0""""' -Verb RunAs"

    exit /b
)

:: Detectar RAM física total en bytes y convertir a KB
for /f %%A in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "[math]::Floor((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1KB)"') do (
    set "RAM_KB=%%A"
)

if not defined RAM_KB (
    echo [ERROR] No se pudo detectar la RAM instalada.
    echo.
    exit /b 1
)

:: Calcular equivalente hexadecimal solo para mostrarlo bonito
for /f %%A in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "'0x{0:X8}' -f [uint32]%RAM_KB%"') do (
    set "RAM_HEX=%%A"
)

echo RAM detectada en KB : %RAM_KB%
echo Valor hexadecimal   : %RAM_HEX%
echo.

:: Aplicar valor al registro
reg add "HKLM\SYSTEM\CurrentControlSet\Control" /v "SvcHostSplitThresholdInKB" /t REG_DWORD /d "%RAM_KB%" /f >nul

if "%errorlevel%"=="0" (
    echo [OK] SvcHostSplitThresholdInKB aplicado correctamente.
    echo.
    reg query "HKLM\SYSTEM\CurrentControlSet\Control" /v "SvcHostSplitThresholdInKB"
) else (
    echo [ERROR] No se pudo escribir el valor en el registro.
    echo.
    exit /b 1
)

echo.
echo Reinicia Windows para que el cambio tenga efecto completo.
echo.
exit /b 0