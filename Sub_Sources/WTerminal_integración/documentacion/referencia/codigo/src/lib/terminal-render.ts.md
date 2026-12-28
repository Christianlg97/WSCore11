# `src/lib/terminal-render.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/terminal-render.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Planificación y refresco final del renderer xterm.

*TypeScript · 68 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `TerminalRefreshTarget` | interfaz | — |
| `createTerminalRefreshScheduler` | función | Agrupa los repintados solicitados durante un frame y refresca las filas visibles, sin invalidar el atlas ni alterar el scroll del usuario. La finalización se anuncia en el frame siguiente, dando tiempo al renderer canvas para presentar la imagen solicitada. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/App.svelte`](../App.svelte.md)
