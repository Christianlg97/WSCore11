@echo off
setlocal EnableExtensions EnableDelayedExpansion

title WinSlim - Dynamic SvcHostSplitThresholdInKB

echo.
echo ============================================================
echo  WinSlim 11 - Dynamic SvcHostSplitThresholdInKB
echo ============================================================
echo.

:: ============================================================
:: Comprobar privilegios de administrador
:: ============================================================

net session >nul 2>&1

if not "%errorlevel%"=="0" (
    echo Solicitando privilegios de administrador...

    powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
        "Start-Process -FilePath $env:ComSpec -ArgumentList '/d /c """"%~f0""""' -Verb RunAs"

    exit /b
)

:: ============================================================
:: Detectar RAM total
:: ============================================================

for /f %%A in ('powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
    "$bytes=(Get-CimInstance -ClassName Win32_ComputerSystem).TotalPhysicalMemory; if($bytes -gt 0){[uint64]([math]::Ceiling($bytes / 1GB) * 1GB / 1KB)}"') do (
    set "RAM_KB=%%A"
)

if not defined RAM_KB (
    echo [ERROR] No se pudo detectar correctamente la RAM instalada.
    exit /b 1
)

if "%RAM_KB%"=="0" (
    echo [ERROR] Windows ha devuelto 0 KB de memoria.
    exit /b 1
)

:: ============================================================
:: Añadir 1 GiB de margen
:: ============================================================

for /f %%A in ('powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
    "[uint64]%RAM_KB% + 1048576"') do (
    set "THRESHOLD_KB=%%A"
)

if not defined THRESHOLD_KB (
    echo [ERROR] No se pudo calcular el threshold.
    exit /b 1
)

:: ============================================================
:: Convertir valores a GiB para mostrar información
:: ============================================================

for /f %%A in ('powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
    "'{0:N0}' -f ([uint64]%RAM_KB% / 1MB)"') do (
    set "RAM_GB=%%A"
)

for /f %%A in ('powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
    "'{0:N0}' -f ([uint64]%THRESHOLD_KB% / 1MB)"') do (
    set "THRESHOLD_GB=%%A"
)

:: ============================================================
:: Convertir threshold a hexadecimal
:: ============================================================

for /f %%A in ('powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
    "'0x{0:X8}' -f [uint32]%THRESHOLD_KB%"') do (
    set "THRESHOLD_HEX=%%A"
)

echo RAM instalada        : %RAM_KB% KB ^(%RAM_GB% GiB^)
echo Threshold aplicado   : %THRESHOLD_KB% KB ^(%THRESHOLD_GB% GiB^)
echo Valor hexadecimal    : %THRESHOLD_HEX%
echo.

:: ============================================================
:: Comprobación de seguridad
:: ============================================================

if %THRESHOLD_KB% LEQ %RAM_KB% (
    echo [ERROR] El threshold calculado no es superior a la RAM.
    echo No se realizara ningun cambio.
    exit /b 1
)

:: ============================================================
:: Aplicar al registro
:: ============================================================

reg add "HKLM\SYSTEM\CurrentControlSet\Control" ^
    /v "SvcHostSplitThresholdInKB" ^
    /t REG_DWORD ^
    /d "%THRESHOLD_KB%" ^
    /f >nul

if errorlevel 1 (
    echo [ERROR] No se pudo escribir SvcHostSplitThresholdInKB.
    exit /b 1
)

echo [OK] SvcHostSplitThresholdInKB aplicado correctamente.
echo.

reg query "HKLM\SYSTEM\CurrentControlSet\Control" ^
    /v "SvcHostSplitThresholdInKB"

echo.
echo Reinicia Windows para aplicar completamente el cambio.
echo.

exit /b 0