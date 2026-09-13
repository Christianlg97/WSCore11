@echo off
title Reparar Git - Limpiar desktop.ini
cd /d "%~dp0"

if not exist ".git" goto :no_git

echo ========================================================
echo       Reparador de Git - Limpieza de desktop.ini
echo ========================================================
echo.
echo [1/2] Buscando y eliminando desktop.ini dentro de .git...

:: Quitar atributos y eliminar con del nativo
attrib -h -r -s /s ".git\desktop.ini" >nul 2>&1
del /f /s /q /a:h /a:s /a:r /a ".git\desktop.ini" >nul 2>&1

:: Verificar con PowerShell si queda alguno o confirmar limpieza
powershell -NoProfile -ExecutionPolicy Bypass -Command "$files = Get-ChildItem -Path '.git' -Filter 'desktop.ini' -Recurse -Force -ErrorAction SilentlyContinue; if ($files) { $count = $files.Count; $files | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue; Write-Host ('  [ELIMINADO] ' + $_.FullName) -ForegroundColor Yellow }; Write-Host ('[OK] Se eliminaron ' + $count + ' archivo(s) restantes de .git.') -ForegroundColor Green } else { Write-Host '  [OK] Carpeta .git limpia. No quedan archivos desktop.ini.' -ForegroundColor Green }"

echo.
echo [2/2] Verificando estado del repositorio Git...
echo --------------------------------------------------------
git status
echo --------------------------------------------------------
echo.
echo Operacion finalizada. Presiona cualquier tecla para salir...
pause >nul
goto :eof

:no_git
echo [ERROR] No se encontro la carpeta .git en este directorio.
echo Asegurate de ejecutar este script desde la raiz del repositorio.
echo.
pause
exit /b 1
