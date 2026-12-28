# `tests/e2e/windows-path-guard.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `tests/e2e/windows-path-guard.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Copia y restauración exacta del PATH del usuario y del estado de la integración (HKCU).

**Lo que dice el propio archivo:**

> Copia exacta del PATH del usuario, del estado de «Invocar WTerminal desde el
> PATH» y de las variables que publicó (HKCU). El perfil aislado del E2E no
> cubre el registro: cualquier prueba que toque la integración debe guardar
> esta copia antes y reponerla después, y las suites comprueban al final que
> no cambió nada.

*JavaScript (Node) · 110 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `WINDOWS_PATH_STATE_KEY` | constante | — |
| `snapshotWindowsPathIntegration` | función | Devuelve la copia, o `null` fuera de Windows. |
| `sameWindowsPathSnapshot` | función | — |
| `describeWindowsPathChange` | función | Qué cambió entre dos copias, en una línea: entradas del PATH añadidas y quitadas, tipo del valor y estado de la integración. Sin esto, «el PATH cambió» no decía qué prueba ni qué carpeta (pasó con el instalador en la VM con todo el catálogo). |
| `restoreWindowsPathIntegration` | función | Repone la copia y comprueba que el registro quedó exactamente igual. |

## Relaciones

**Lo usan:** [`scripts/run-e2e-suite.mjs`](../../scripts/run-e2e-suite.mjs.md), [`scripts/test-e2e-suite.mjs`](../../scripts/test-e2e-suite.mjs.md), [`scripts/test-installer.mjs`](../../scripts/test-installer.mjs.md), [`tests/e2e/smoke.mjs`](smoke.mjs.md)
