# WTerminal · La pausa al terminar

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entorno y dependencias](README.md)

## 10. La pausa al terminar

Al terminar, cada acción espera a que se pulse Enter para que su salida se
pueda leer. «Pulsa Enter…» sale una sola vez: en el pie, y la espera es muda
(`pause >nul` en cmd, `$null = Read-Host` en PowerShell, `read` en bash, zsh y
sh); en fish lo dice su propio `read -P`. Hasta el 16-11 salía dos veces en
todas menos en cmd. El siguiente comando que escriba un panel cierra esa pausa antes de
ejecutarse, para que no se consuma como respuesta.

---

[← Los scripts de PowerShell lanzados desde cmd](los-scripts-de-powershell-lanzados-desde-cmd.md) · [Todo lo que se puede instalar (Windows) →](todo-lo-que-se-puede-instalar-windows/README.md)
