# `scripts/test-e2e-suite.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/test-e2e-suite.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Prueba sin app del catálogo de suites, el ejecutor y la comparación de binarios del instalador.

**Lo que dice el propio archivo:**

> Comprueba el ejecutor de suites E2E sin lanzar la aplicación: catálogo,
> niveles de validación, argumentos, resumen y la comparación de binarios
> de la prueba del instalador.

*JavaScript (Node) · 188 líneas · lo ejecuta `npm run test:e2e-suite`*

## Relaciones

**Usa:** [`scripts/run-e2e-suite.mjs`](run-e2e-suite.mjs.md), [`scripts/test-installer.mjs`](test-installer.mjs.md), [`tests/e2e/powershell-profile-guard.mjs`](../tests/e2e/powershell-profile-guard.mjs.md), [`tests/e2e/run-scenario.mjs`](../tests/e2e/run-scenario.mjs.md), [`tests/e2e/suites.mjs`](../tests/e2e/suites.mjs.md), [`tests/e2e/windows-path-guard.mjs`](../tests/e2e/windows-path-guard.mjs.md)
