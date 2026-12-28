# `scripts/capture-installer-pages.ps1`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/capture-installer-pages.ps1`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Pasada visible del instalador y del desinstalador NSIS: se eleva si hace falta, avanza cada página con su botón por defecto (id 1) y guarda una captura PNG por página en la carpeta indicada, más `pages.json`. Marca un programa, comprueba `first-run.json`, el primer arranque y que el desinstalador enseña lo del informe. La lanza `test-installer.mjs` tras la instalación silenciosa, y sus capturas van al informe.

*PowerShell · 452 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Get-ProcessTreeIds` | función | — |
| `Save-WindowCapture` | función | — |
| `Get-WizardControl` | función | Un control de la página, que NSIS mete en un diálogo dentro del asistente. |
| `Switch-Component` | función | Marca o desmarca una fila: elegirla y la barra espaciadora, como a mano. |
| `Push-NextButton` | función | Pulsa el botón por defecto de la página (id 1 en NSIS: Siguiente, Instalar, Desinstalar, Terminar) en cuanto está activo. |
| `Invoke-WizardCapture` | función | — |
| `Get-UninstallEntry` | función | — |
| `Read-UninstallReport` | función | Lee el informe INI que da la app al desinstalador (UTF-16 con BOM). |
