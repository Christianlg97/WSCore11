# WTerminal · Los scripts de PowerShell lanzados desde cmd

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entorno y dependencias](README.md)

## 9. Los scripts de PowerShell lanzados desde cmd

Las acciones que son scripts de PowerShell (las instalaciones con WinGet, por
ejemplo) no viajan dentro de la línea de cmd: cmd no sabe escapar comillas
dentro de comillas, y un `|` o un `>` del script partía la orden («"Out-Null"
no se reconoce» al instalar GitHub CLI desde una pestaña cmd). El script se
escribe en `ps-N.ps1` de la misma carpeta de sesión, en UTF-8 con BOM, y la
orden real es `powershell -NoProfile -ExecutionPolicy Bypass -File
"%WSTERM_UI%\ps-N.ps1"`. El archivo termina con el mismo veredicto que en una
pestaña PowerShell (`$?` y `$LASTEXITCODE` a 0) y sale con un código positivo
si falla, para que `if errorlevel 1` vea también los códigos negativos de
WinGet. Sin carpeta de sesión, el script va en `-EncodedCommand`.

---

[← Cómo se escribe cada acción en la terminal](como-se-escribe-cada-accion-en-la-terminal.md) · [La pausa al terminar →](la-pausa-al-terminar.md)
