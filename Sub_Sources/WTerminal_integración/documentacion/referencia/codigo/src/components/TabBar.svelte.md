# `src/components/TabBar.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/TabBar.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Activación, creación, cierre y orden de pestañas.

**Lo que dice el propio archivo:**

> La tira de pestañas y el botón de abrir una nueva.
> Port de `renderTabStrip` en renderer.js.

*Svelte 5 · 873 líneas*

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`agentChat`, `lowPowerMode`, `showAgentChatButton`, `showExplorerPanel`

## Relaciones

**Usa:** [`src/components/BarItems.svelte`](BarItems.svelte.md), [`src/components/ControlFace.svelte`](ControlFace.svelte.md), [`src/components/MenuItems.svelte`](MenuItems.svelte.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/keep-inside.ts`](../lib/keep-inside.ts.md), [`src/lib/terminalRegistry.ts`](../lib/terminalRegistry.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md)

## Textos traducidos

Usa 33 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`skin.control.new-tab` · `skin.control.split` · `skin.control.unsplit` · `tabs.busyDone` · `tabs.busyFailed` · `tabs.busyRunning` · `tabs.close` · `tabs.colorBlue` · `tabs.colorCyan` · `tabs.colorGreen` · `tabs.colorNone` · `tabs.colorOrange` · `tabs.colorPink` · `tabs.colorPurple` · `tabs.colorRed` · `tabs.colorYellow` · `tabs.dragHint` · `tabs.explorerTitle` · `tabs.menu` · `tabs.menuAddToSplit` · `tabs.menuColor` · `tabs.menuRemoveFromSplit` · `tabs.menuRename` · `tabs.new` · `tabs.rename` · `tabs.splitAddTitle` · `tabs.splitBackTitle` · `tabs.unsplit` · `tabs.watchRunning` · `tabs.watchRunningHint` · `toolbar.agentChat` · `toolbar.agentChatHint` · `toolbar.explorer`

</details>
