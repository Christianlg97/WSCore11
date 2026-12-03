@echo off
setlocal EnableExtensions

:: Carpeta donde está ubicado este script
set "ROOT=%~dp0"

echo Eliminando archivos desktop.ini de:
echo "%ROOT%"
echo.

for /r "%ROOT%" %%F in (desktop.ini) do (
    if exist "%%~fF" (
        attrib -h -s -r "%%~fF" >nul 2>&1
        del /f /q /a "%%~fF" >nul 2>&1

        if not exist "%%~fF" (
            echo [ELIMINADO] %%~fF
        ) else (
            echo [ERROR]     %%~fF
        )
    )
)

echo.
echo Proceso terminado.
pause