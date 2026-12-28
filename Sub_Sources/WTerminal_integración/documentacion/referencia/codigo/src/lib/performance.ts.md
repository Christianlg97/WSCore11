# `src/lib/performance.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/performance.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Marcas de tiempo y métricas `frontend.performance`.

*TypeScript · 103 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PerformanceDetails` | tipo | — |
| `sinceStartMs` | función | — |
| `record` | función | — |
| `mark` | función | — |
| `markOnce` | función | — |
| `start` | función | Registra cuánto tardó una operación iniciada ahora. |
| `timeTo` | función | Registra el tiempo desde que se cargó el frontend hasta un hito visible. |
| `timeToOnce` | función | — |
| `startPoint` | función | Guarda un punto de inicio local, útil para medir cada pestaña o descarga aunque comience después del arranque global de la interfaz. |
| `measureFrom` | función | — |

## Relaciones

**Usa:** [`src/lib/api.ts`](api.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md), [`src/components/FirstSteps.svelte`](../components/FirstSteps.svelte.md), [`src/components/Panel.svelte`](../components/Panel.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/lib/panels.svelte.ts`](panels.svelte.ts.md)
