# `src/components/SkinPreview.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/SkinPreview.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): La vista previa del editor: la ventana o una de sus partes en pequeño, con el mismo CSS que la de verdad. Pulsar una pieza la elige y arrastrar un botón lo mueve en su barra.

**Lo que dice el propio archivo:**

> La ventana en pequeño del editor de temas: las mismas piezas (`data-part` y
> `data-control`) y el mismo CSS que tendrá la de verdad, sin nada detrás.
> Pulsar una pieza la elige; arrastrar un botón lo cambia de sitio en su barra.
> Va dentro de `data-protected` para que el tema puesto no la pinte a ella.

*Svelte 5 · 423 líneas*

## Propiedades del componente

`skin`, `style`, `view`, `preferences`, `selected`, `onselect`, `onmove`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`terminalBackground`, `terminalCursorColor`, `terminalForeground`, `terminalMenuHidden`, `terminalSelectionColor`

## Relaciones

**Usa:** [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/skin-labels.ts`](../lib/skin-labels.ts.md), [`src/lib/skin-parts.ts`](../lib/skin-parts.ts.md), [`src/lib/skin.ts`](../lib/skin.ts.md), [`src/lib/terminal-menu.ts`](../lib/terminal-menu.ts.md), [`src/lib/theme.ts`](../lib/theme.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/components/SkinEditor.svelte`](SkinEditor.svelte.md), [`src/components/ThemeEditor.svelte`](ThemeEditor.svelte.md)

## Textos traducidos

Usa 7 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`agentChat.placeholder` · `common.close` · `explorer.open` · `skin.edit.menuOff` · `suggestion.dismiss` · `suggestion.install` · `suggestion.missing`

</details>
