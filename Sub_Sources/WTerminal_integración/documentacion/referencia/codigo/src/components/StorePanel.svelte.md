# `src/components/StorePanel.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/StorePanel.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Vista propia de la carpeta propia (panel `store`, se abre desde Ajustes con «Gestionar la carpeta propia…»): carpeta de cada categoría, interruptor por elemento, «Traer lo ya instalado» con progreso, confirmar y deshacer, y exportar o importar la lista con «Instalar» para lo que falte.

**Lo que dice el propio archivo:**

> Vista propia de la carpeta propia (fuera de Ajustes, donde se queda el
> interruptor general y la carpeta raíz): la carpeta de cada categoría,
> cada elemento con su interruptor, «Traer lo ya instalado» con vista
> previa, copia, confirmación y vuelta atrás (`config::store_adopt`), y
> exportar o importar la lista para llevarla a otro equipo.

*Svelte 5 · 549 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `load` | función | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`toolchainStoreCategoryDirs`, `toolchainStoreDisabled`

## Relaciones

**Usa:** [`src/components/Panel.svelte`](Panel.svelte.md), [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/panels.svelte.ts`](../lib/panels.svelte.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md)

## Textos traducidos

Usa 46 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`deps.actionFailed` · `settings.toolchainStoreCalculating` · `store.adopt` · `store.adoptHint` · `store.adoptSelected` · `store.blocked` · `store.categoryDirs` · `store.categoryDirsHint` · `store.choose` · `store.confirm` · `store.confirmRetry` · `store.confirmSure` · `store.confirmed` · `store.confirmedMessage` · `store.confirmingState` · `store.copying` · `store.default` · `store.done` · `store.entries` · `store.entriesHint` · `store.export` · `store.exported` · `store.failed` · `store.import` · `store.importFailed` · `store.importUnknown` · `store.imported` · `store.importedMissing` · `store.inUse` · `store.install` · `store.methodJunction` · `store.methodJunctionAdmin` · `store.methodProfile` · `store.methodVariable` · `store.nothing` · `store.off` · `store.pathWarning` · `store.search` · `store.searching` · `store.searchingShort` · `store.started` · `store.title` · `store.transfer` · `store.transferHint` · `store.undo` · `store.undone`

</details>
