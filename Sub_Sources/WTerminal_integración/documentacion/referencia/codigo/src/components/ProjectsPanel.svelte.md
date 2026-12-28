# `src/components/ProjectsPanel.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/ProjectsPanel.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Busca repositorios, gestiona favoritos, releases y acciones de proyecto.

**Lo que dice el propio archivo:**

> Panel de proyectos y repositorios de GitHub.
>
> Port del `#projects-panel` de `electron/renderer`, con un modo más:
> «Descargados», que enseña lo que ya está clonado en el disco recorriendo
> la carpeta de proyectos. Ese modo no consulta a GitHub, así que funciona
> sin red y sin gastar el límite de consultas públicas.
>
> Los modos comparten la misma fila de repositorio, y las acciones se
> reparten entre las dos habituales (visibles) y el resto (en un plegable):
> cinco botones por fila no caben cuando el panel se estrecha.
>
> «Mi GitHub» trabaja con la cuenta de GitHub CLI (`gh`): iniciar sesión
> con el navegador en una terminal visible, crear repositorios y cambiar
> su visibilidad, archivarlos, renombrarlos o borrarlos. WTerminal no
> guarda tokens: la sesión es la de `gh`.

*Svelte 5 · 1299 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `load` | función | — |

## Eventos

- `winslim:open-panel` (emite)

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`exclusiveAccordionGroups`

## Relaciones

**Usa:** [`src/components/GithubRepoManager.svelte`](GithubRepoManager.svelte.md), [`src/components/Panel.svelte`](Panel.svelte.md), [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/panels.svelte.ts`](../lib/panels.svelte.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md)

## Textos traducidos

Usa 94 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`common.cancel` · `common.close` · `ghm.manage` · `projects.cd` · `projects.chooseFolder` · `projects.clone` · `projects.cloneHint` · `projects.conflict` · `projects.developer` · `projects.downloaded` · `projects.explore` · `projects.failed` · `projects.filterPlaceholder` · `projects.forget` · `projects.forgotten` · `projects.ghArchive` · `projects.ghArchiveHint` · `projects.ghArchivedTag` · `projects.ghChanged` · `projects.ghCheck` · `projects.ghCloneAfter` · `projects.ghCreate` · `projects.ghCreated` · `projects.ghDelete` · `projects.ghDeleteForever` · `projects.ghDeleteHint` · `projects.ghDeleteTitle` · `projects.ghDeleted` · `projects.ghEmpty` · `projects.ghGrantDelete` · `projects.ghInstall` · `projects.ghLoggedOut` · `projects.ghLogin` · `projects.ghLogout` · `projects.ghMakePrivate` · `projects.ghMakePublic` · `projects.ghMissing` · `projects.ghNew` · `projects.ghNewDescription` · `projects.ghNewName` · `projects.ghPrivate` · `projects.ghPublic` · `projects.ghReadme` · `projects.ghRename` · `projects.ghRenameHint` · `projects.ghRenamed` · `projects.ghSession` · `projects.ghUnarchive` · `projects.ghVisibility` · `projects.ghVisibilityHint` · `projects.gitChanges` · `projects.gitChecking` · `projects.gitClean` · `projects.gitNoBranch` · `projects.gitStateHint` · `projects.gitStates` · `projects.github` · `projects.import` · `projects.importFailed` · `projects.importHint` · `projects.imported` · `projects.importedBadge` · `projects.loading` · `projects.lookupFailed` · `projects.manageHint` · `projects.more` · `projects.myGithub` · `projects.noAssets` · `projects.noDownloaded` · `projects.noFilterMatch` · `projects.noPins` · `projects.noRelease` · `projects.official` · `projects.openFolder` · `projects.openFolderFailed` · `projects.openFolderTitle` · `projects.pin` · `projects.pinHint` · `projects.pinned` · `projects.projectLeadCreator` · `projects.pullHint` · `projects.refresh` · `projects.release` · `projects.releaseFailed` · `projects.releaseHint` · `projects.search` · `projects.searchHint` · `projects.subtitle` · `projects.targetPlaceholder` · `projects.unpin` · `projects.update` · `projects.viewRepos` · `projects.working` · `toolbar.projects`

</details>
