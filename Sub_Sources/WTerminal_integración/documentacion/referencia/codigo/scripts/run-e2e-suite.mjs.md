# `scripts/run-e2e-suite.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/run-e2e-suite.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Ejecuta suites contra un binario y escribe `summary.json`/`summary.md`.

**Lo que dice el propio archivo:**

> Ejecuta las suites E2E estandarizadas de tests/e2e/suites.mjs contra un
> binario y deja un resumen comparable. Uso:
>   node scripts/run-e2e-suite.mjs --binary src-tauri/target/dist/WTerminal-X/wterminal.exe
>        [--suite focused,video | --level full|release|quick] [--quick]
>        [--installer release/WTerminal-X-x64-setup.exe] [--out carpeta]
>        [--only escenario1,escenario2] [--fail-fast] [--list]
>
> No se detiene en el primer fallo (salvo --fail-fast): cada escenario deja
> su salida, informe JSON y log de la aplicación, y al final se escriben
> summary.json y summary.md. Antes avisa si el equipo está cargado (los E2E
> dependen de tiempos) y al terminar comprueba que el PATH del usuario quedó
> exactamente igual. El código de salida es 1 si algo falló.

*JavaScript (Node) · 252 líneas · lo ejecuta `npm run e2e:suite`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `parseSuiteArgs` | función | — |
| `formatSummaryMarkdown` | función | Resumen en Markdown (lo publica el build junto a sus artefactos). |
| `runSuites` | función | — |

## Relaciones

**Usa:** [`scripts/test-installer.mjs`](test-installer.mjs.md), [`tests/e2e/powershell-env.mjs`](../tests/e2e/powershell-env.mjs.md), [`tests/e2e/powershell-profile-guard.mjs`](../tests/e2e/powershell-profile-guard.mjs.md), [`tests/e2e/run-scenario.mjs`](../tests/e2e/run-scenario.mjs.md), [`tests/e2e/suites.mjs`](../tests/e2e/suites.mjs.md), [`tests/e2e/windows-path-guard.mjs`](../tests/e2e/windows-path-guard.mjs.md)

**Lo usan:** [`scripts/test-e2e-suite.mjs`](test-e2e-suite.mjs.md)
