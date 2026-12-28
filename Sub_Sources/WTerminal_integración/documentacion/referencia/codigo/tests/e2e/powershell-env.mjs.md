# `tests/e2e/powershell-env.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `tests/e2e/powershell-env.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Quita el `PSModulePath` heredado de PowerShell 7 (`dropPowerShell7ModulePath`, `windowsPowerShellEnvironment`) para que los `powershell.exe` 5.1 que lanzan las pruebas carguen sus propios módulos.

**Lo que dice el propio archivo:**

> Windows PowerShell 5.1 hereda el PSModulePath del proceso que lo lanza. Si
> la suite o el smoke se ejecutan desde PowerShell 7, esa variable apunta
> primero a los módulos de 7 y 5.1 ya no puede cargar los suyos: el
> `Get-AuthenticodeSignature` de la preparación de PSReadLine devolvía una
> firma vacía y shell-assist fallaba antes de abrir la app. Sin la variable,
> cada PowerShell usa sus rutas de siempre (la app hace lo mismo con sus
> pestañas: `process::windows_powershell_module_path`).

*JavaScript (Node) · 32 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `dropPowerShell7ModulePath` | función | Quita de `env` un PSModulePath heredado de PowerShell 7. Devuelve si lo quitó. Recorre las claves porque una copia de `process.env` conserva la mayúscula original y deja de ser insensible a mayúsculas. |
| `windowsPowerShellEnvironment` | función | Un entorno para lanzar `powershell.exe` 5.1 desde Node. |

## Relaciones

**Lo usan:** [`scripts/prepare-e2e-shell-tools.mjs`](../../scripts/prepare-e2e-shell-tools.mjs.md), [`scripts/run-e2e-suite.mjs`](../../scripts/run-e2e-suite.mjs.md), [`scripts/test-installer.mjs`](../../scripts/test-installer.mjs.md), [`tests/e2e/smoke.mjs`](smoke.mjs.md)
