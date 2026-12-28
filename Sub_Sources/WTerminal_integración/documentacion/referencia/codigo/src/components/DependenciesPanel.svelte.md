# `src/components/DependenciesPanel.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/DependenciesPanel.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Muestra secciones y acciones, combina catálogo con estado cacheado, consulta acciones pendientes y solicita refresco o ejecución.

**Lo que dice el propio archivo:**

> Panel de entorno y dependencias adicionales.
>
> Port de `renderDepsPanel` de `electron/renderer/renderer.js`. Enseña las
> acciones aplicables a este sistema, agrupadas en dos niveles: el
> apartado (Shells, Lenguajes, Docker...) y,
> dentro, cada herramienta con sus cuatro acciones plegadas bajo su nombre.
>
> Ninguna acción se ejecuta aquí: el backend escribe el comando en la
> terminal visible y el usuario decide. Por eso el panel se cierra al
> pulsar, en vez de quedarse esperando un resultado que no va a llegar.

*Svelte 5 · 1875 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `load` | función | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`autoOpenFirstGroup`, `exclusiveAccordionGroups`, `lowDiskWarnGb`

## Relaciones

**Usa:** [`src/components/Panel.svelte`](Panel.svelte.md), [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/dependency-check.ts`](../lib/dependency-check.ts.md), [`src/lib/localization.ts`](../lib/localization.ts.md), [`src/lib/low-disk.ts`](../lib/low-disk.ts.md), [`src/lib/panels.svelte.ts`](../lib/panels.svelte.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md)

## Textos traducidos

Usa 58 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`deps.actionFailed` · `deps.adminHint` · `deps.allReady` · `deps.check` · `deps.checkAgain` · `deps.checking` · `deps.checkingUpdate` · `deps.detectFailed` · `deps.detectingAction` · `deps.detectingAgain` · `deps.detectingAgainButton` · `deps.detectingAll` · `deps.detectingSection` · `deps.detectionHint` · `deps.detectionUnknownHint` · `deps.filterAll` · `deps.filterInstalled` · `deps.filterMissing` · `deps.filterStatus` · `deps.group.updates` · `deps.loading` · `deps.onlyApplicable` · `deps.preparing` · `deps.repeatDetection` · `deps.search` · `deps.section.aiHint` · `deps.section.development` · `deps.section.developmentHint` · `deps.section.environments` · `deps.section.environmentsHint` · `deps.section.other` · `deps.section.otherHint` · `deps.section.platforms` · `deps.section.platformsHint` · `deps.stage.now` · `deps.upToDate` · `deps.updateApp` · `deps.updateManual` · `deps.updateUnknown` · `deps.updating` · `deps.visibleComponents` · `group.ai` · `group.androidShort` · `group.docker` · `group.dockerShort` · `group.frameworks` · `group.languagesShort` · `group.shells` · `group.tools` · `group.updates` · `group.viewers` · `group.wslShort` · `toolbar.deps` · `update.available` · `update.failed` · `update.into` · `verb.install` · `verb.update`

</details>
