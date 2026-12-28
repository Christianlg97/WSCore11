# `scripts/verify-e2e-report.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/verify-e2e-report.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Estructura y coherencia del informe E2E.

*JavaScript (Node) · 1041 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `wslCoverageValid` | función | — |
| `validAdminPermissions` | función | Permisos de administrador: la sección coincide con el backend, el arranque elevado viene apagado y persiste, NSudo cuadra con su lanzador y el ejecutable no lleva la marca RUNASADMIN. |

## Relaciones

**Usa:** [`tests/e2e/toolbar-layout.mjs`](../tests/e2e/toolbar-layout.mjs.md)
