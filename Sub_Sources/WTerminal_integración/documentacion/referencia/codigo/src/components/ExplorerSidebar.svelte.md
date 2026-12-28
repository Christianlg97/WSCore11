# `src/components/ExplorerSidebar.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/ExplorerSidebar.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Lista y manipula archivos; sigue el cwd del tab activo y descarta respuestas antiguas.

**Lo que dice el propio archivo:**

> Explorador de archivos lateral.
>
> Port del `<aside id="explorer">` de `electron/renderer`. Es una barra
> lateral y no un panel desplegable como los otros cuatro: un explorador
> que se cierra al pulsar en la terminal no sirve para nada — la gracia es
> tenerlo a la vista mientras se trabaja.
>
> El backend no acepta rutas sueltas: solo se puede actuar sobre entradas
> directas de la carpeta que él está enseñando para esta pestaña. Por eso
> aquí no se compone ninguna ruta: se manda la que vino en el listado.

*Svelte 5 · 820 líneas*

## Eventos

- `winslim:explorer-cd` (escucha)
- `winslim:explorer-follow` (escucha)
- `winslim:terminal-focused` (escucha)

## Relaciones

**Usa:** [`src/components/BarItems.svelte`](BarItems.svelte.md), [`src/components/ControlFace.svelte`](ControlFace.svelte.md), [`src/components/MenuItems.svelte`](MenuItems.svelte.md), [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/keep-inside.ts`](../lib/keep-inside.ts.md), [`src/lib/localization.ts`](../lib/localization.ts.md), [`src/lib/skin-labels.ts`](../lib/skin-labels.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md)

## Textos traducidos

Usa 25 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`common.close` · `explorer.addFile` · `explorer.addFolder` · `explorer.cd` · `explorer.chooseManager` · `explorer.confirmTrash` · `explorer.create` · `explorer.delete` · `explorer.empty` · `explorer.enter` · `explorer.errorOpenFolder` · `explorer.failed` · `explorer.follow` · `explorer.hide` · `explorer.loading` · `explorer.noManager` · `explorer.noManagerAtAll` · `explorer.openHint` · `explorer.openInSystem` · `explorer.refresh` · `explorer.rememberManager` · `explorer.sizeFailed` · `explorer.sizeResult` · `explorer.truncated` · `explorer.up`

</details>
