# `src/lib/keyed-serial-queue.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/keyed-serial-queue.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Cola serial por clave para operaciones concurrentes.

**Lo que dice el propio archivo:**

> Ejecuta las operaciones de cada clave en orden sin bloquear claves distintas.

*TypeScript · 18 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `createKeyedSerialQueue` | función | Ejecuta las operaciones de cada clave en orden sin bloquear claves distintas. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/lib/appState.svelte.ts`](appState.svelte.ts.md)
