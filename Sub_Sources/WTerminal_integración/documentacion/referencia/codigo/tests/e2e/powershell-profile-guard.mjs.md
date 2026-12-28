# `tests/e2e/powershell-profile-guard.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `tests/e2e/powershell-profile-guard.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Copia y restauración de los dos `profile.ps1` del usuario: las suites comprueban que no cambian.

**Lo que dice el propio archivo:**

> Copia exacta de los dos `profile.ps1` del usuario (Windows PowerShell 5 y
> PowerShell 7). La app los pone al día al rato de arrancar: una copia de prueba
> no puede dejar en ellos la ruta de su carpeta de datos temporal.

*JavaScript (Node) · 48 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `readPowerShellProfiles` | función | Los perfiles de esa carpeta Documentos: ruta y contenido (`null` si no existe). |
| `snapshotPowerShellProfiles` | función | Devuelve la copia, vacía fuera de Windows. |
| `restorePowerShellProfiles` | función | Deja los perfiles como en la copia y devuelve los que habían cambiado. |

## Relaciones

**Lo usan:** [`scripts/run-e2e-suite.mjs`](../../scripts/run-e2e-suite.mjs.md), [`scripts/test-e2e-suite.mjs`](../../scripts/test-e2e-suite.mjs.md), [`scripts/test-installer.mjs`](../../scripts/test-installer.mjs.md)
