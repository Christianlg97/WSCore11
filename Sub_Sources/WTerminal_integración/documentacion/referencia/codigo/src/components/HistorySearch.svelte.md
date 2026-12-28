# `src/components/HistorySearch.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/HistorySearch.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Búsqueda en las órdenes escritas (`Ctrl+Shift+R`): diálogo como la paleta (`combobox` + `listbox`) sobre `app.commandHistory`; Intro deja la orden escrita sin ejecutarla con `insertLine` y un rechazo (`draft`, `busy`) se enseña sin cerrar.

**Lo que dice el propio archivo:**

> Búsqueda en las órdenes escritas (Ctrl+Shift+R de fábrica): un diálogo
> como la paleta de comandos. Intro deja la orden escrita en el prompt de
> la pestaña activa, sin ejecutarla, para revisarla o cambiarla. Qué
> órdenes entran en el historial lo explica `lib/command-history.ts`.

*Svelte 5 · 266 líneas*

## Propiedades del componente

`onInsert`, `onClose`

## Relaciones

**Usa:** [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/command-history.ts`](../lib/command-history.ts.md), [`src/lib/command-palette.ts`](../lib/command-palette.ts.md), [`src/lib/terminalRegistry.ts`](../lib/terminalRegistry.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md)

## Textos traducidos

Usa 5 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`history.hint` · `history.noMatches` · `history.none` · `history.placeholder` · `history.title`

</details>
