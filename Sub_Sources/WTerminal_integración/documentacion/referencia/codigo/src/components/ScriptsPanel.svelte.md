# `src/components/ScriptsPanel.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/ScriptsPanel.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Biblioteca de scripts, filtros, LTools, argumentos y ejecución opcional elevada. La selección, el nombre y la confirmación de las acciones de LTools salen de `ltools-selection.ts`, igual que en la paleta de comandos. Los tipos de archivo llegan del backend (`filters`) y cuáles están marcados lo lleva `script-types.ts`. La lista de tipos usa `bind:open` (`typesOpen`): con `open={…}` Svelte reescribía `open` en el mismo efecto que el contador del resumen y la lista se cerraba tras cada casilla.

**Lo que dice el propio archivo:**

> Panel de scripts y archivos ejecutables.
>
> Port de `renderScripts` y `buildScriptItem` de `electron/renderer`.
>
> Dos ámbitos: la Biblioteca (la carpeta persistente del usuario) y «Aquí»
> (la carpeta de la pestaña activa y sus subcarpetas). Encima de los dos,
> los anclados, que se ven siempre. Las operaciones de sistema llegan del
> catálogo declarativo de LTools, no como scripts duplicados de la release.
>
> El escaneo lo hace el backend y puede tardar segundos en «Aquí»: por eso
> hay un estado de carga explícito. El filtro de texto, en cambio, es local
> sobre lo último escaneado — no vuelve a recorrer el disco.

*Svelte 5 · 1511 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `load` | función | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`autoOpenFirstGroup`, `exclusiveAccordionGroups`, `ltoolsEnabled`

## Relaciones

**Usa:** [`src/components/Panel.svelte`](Panel.svelte.md), [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/localization.ts`](../lib/localization.ts.md), [`src/lib/ltools-selection.ts`](../lib/ltools-selection.ts.md), [`src/lib/panels.svelte.ts`](../lib/panels.svelte.ts.md), [`src/lib/script-types.ts`](../lib/script-types.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md)

## Textos traducidos

Usa 64 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`common.clearFilter` · `common.close` · `error.writeFailed` · `explorer.errorOpenFolder` · `explorer.openInSystem` · `scripts.args` · `scripts.argsPlaceholder` · `scripts.cd` · `scripts.cdTitle` · `scripts.currentPath` · `scripts.depthTitle` · `scripts.fileTypes` · `scripts.filesSection` · `scripts.filter.extensionsTitle` · `scripts.filter.noExtensionTitle` · `scripts.filterCount` · `scripts.filterPlaceholder` · `scripts.here` · `scripts.hereLimited` · `scripts.hereNote` · `scripts.hereTitle` · `scripts.levels` · `scripts.library` · `scripts.libraryNote` · `scripts.libraryTitle` · `scripts.ltools.available` · `scripts.ltools.choose` · `scripts.ltools.configure` · `scripts.ltools.confirm` · `scripts.ltools.detected` · `scripts.ltools.detecting` · `scripts.ltools.filterPlaceholder` · `scripts.ltools.get` · `scripts.ltools.getFailed` · `scripts.ltools.missing` · `scripts.ltools.noPackage` · `scripts.ltools.noSelected` · `scripts.ltools.notInstalled` · `scripts.ltools.notStarted` · `scripts.ltools.note` · `scripts.ltools.ready` · `scripts.ltools.runFailed` · `scripts.ltools.title` · `scripts.noFilterMatch` · `scripts.noPinnedYet` · `scripts.noTypeSelected` · `scripts.noneInScope` · `scripts.open` · `scripts.openFailed` · `scripts.pin` · `scripts.preparing` · `scripts.quickAccess` · `scripts.refresh` · `scripts.run` · `scripts.runAdmin` · `scripts.runAdminTitle` · `scripts.runFailed` · `scripts.scanning` · `scripts.typesAll` · `scripts.typesDefaults` · `scripts.typesNone` · `scripts.typesSubtypes` · `scripts.unpin` · `toolbar.scripts`

</details>
