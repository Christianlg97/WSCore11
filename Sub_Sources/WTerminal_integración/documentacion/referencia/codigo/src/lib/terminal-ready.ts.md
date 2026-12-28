# `src/lib/terminal-ready.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/terminal-ready.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Reintento acotado del handshake de disponibilidad.

*TypeScript · 29 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `RetryUntilReadyOptions` | interfaz | — |
| `retryUntilReady` | función | Reintenta una comprobación asíncrona con límite y sin bloquear el hilo UI. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md)
