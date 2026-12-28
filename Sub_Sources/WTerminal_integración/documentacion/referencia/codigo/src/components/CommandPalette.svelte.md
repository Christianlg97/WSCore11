# `src/components/CommandPalette.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/CommandPalette.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Paleta de comandos (`Ctrl+Shift+P`): diálogo modal con un `combobox` que controla un `listbox` agrupado (`role="group"` por sección) y anuncia la opción activa con `aria-activedescendant`, así el foco no sale del buscador. Flechas, RePág/AvPág, Intro y Escape (que no cierra el panel de detrás); Tab no escapa del diálogo. Pide el catálogo de LTools con una caché de 60 s (`LTOOLS_CACHE_MS`) y resuelve las fijadas con los helpers de `ltools-selection.ts`. Al cerrar devuelve el foco a donde estaba (cancelar) o a la terminal activa (ejecutar), salvo que la acción se lo haya llevado a un panel o al buscador. Con la misma búsqueda, las filas ya pintadas no se mueven (`keepShownOrder`): los entornos que llegan con la paleta abierta van al final y la fila resaltada, que es un índice, sigue siendo la misma.

*Svelte 5 · 544 líneas*

## Propiedades del componente

`onRun`, `onClose`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`ltoolsEnabled`

## Relaciones

**Usa:** [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/command-palette.ts`](../lib/command-palette.ts.md), [`src/lib/localization.ts`](../lib/localization.ts.md), [`src/lib/ltools-selection.ts`](../lib/ltools-selection.ts.md), [`src/lib/terminalRegistry.ts`](../lib/terminalRegistry.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md)

## Textos traducidos

Usa 7 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`palette.current` · `palette.empty` · `palette.hint` · `palette.ltoolsLoading` · `palette.placeholder` · `palette.resultCount` · `palette.title`

</details>
