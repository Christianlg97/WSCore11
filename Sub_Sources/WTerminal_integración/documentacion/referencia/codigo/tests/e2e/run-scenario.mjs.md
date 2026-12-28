# `tests/e2e/run-scenario.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `tests/e2e/run-scenario.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Lanza un escenario del smoke con informe, log y límite de tiempo; sus capturas y vídeo van a `<id>-captures` junto al informe (`E2E_CAPTURE_DIR`).

**Lo que dice el propio archivo:**

> Ejecuta un escenario de `tests/e2e/smoke.mjs` contra un binario concreto
> y devuelve un resultado normalizado. Lo comparten `scripts/run-e2e-suite.mjs`
> y `scripts/test-installer.mjs`: cada ejecución deja su salida, su informe
> JSON y su log de la aplicación en la carpeta indicada, con un tiempo límite
> que mata el árbol de procesos si el escenario se queda colgado.

*JavaScript (Node) · 109 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `scenarioSummaryLine` | función | Última línea útil de la salida: el «E2E ... OK» final o el error. Con `failure` (el escenario ha fallado) manda su motivo: un «OK» seguido de una comprobación final en rojo salía como «FALLO … OK» (26-12). |
| `runSmokeScenario` | función | @param {object} options @param {string} options.projectRoot raíz del repositorio (donde está tests/e2e/smoke.mjs) @param {string} options.binary wterminal.exe que se prueba @param {string} options.id identificador del escenario (nombre de sus archivos) @param {Record<string,string>} options.env variables E2E_* que seleccionan el escenario @param {number} options.timeoutMs tiempo máximo antes de matar el escenario @param {string} options.outDir carpeta de resultados |

## Relaciones

**Lo usan:** [`scripts/dev-test.mjs`](../../scripts/dev-test.mjs.md), [`scripts/run-e2e-suite.mjs`](../../scripts/run-e2e-suite.mjs.md), [`scripts/test-e2e-suite.mjs`](../../scripts/test-e2e-suite.mjs.md), [`scripts/test-installer.mjs`](../../scripts/test-installer.mjs.md)
