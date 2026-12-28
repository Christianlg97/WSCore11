# `src/components/GithubRepoManager.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/GithubRepoManager.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): «Gestionar…» de un repositorio de «Mi GitHub»: detalles, releases (crear con adjuntos, subir, publicar, borrar), git local (commit, ramas, push/pull en la terminal), pull requests, issues y Actions.

**Lo que dice el propio archivo:**

> «Gestionar…» de un repositorio de «Mi GitHub»: detalles, releases, git
> en la copia local, pull requests, issues y Actions. Todo pasa por el
> backend (`gh_manage.rs`, `git_local.rs`), que solo actúa sobre
> repositorios del listado de la cuenta; lo que puede pedir credenciales
> (push, pull, publicar rama) va a una pestaña visible.

*Svelte 5 · 1046 líneas*

## Relaciones

**Usa:** [`src/components/GithubAdmin.svelte`](GithubAdmin.svelte.md), [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/components/ProjectsPanel.svelte`](ProjectsPanel.svelte.md)

## Textos traducidos

Usa 109 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`common.cancel` · `common.close` · `ghm.addFile` · `ghm.approve` · `ghm.base` · `ghm.branch` · `ghm.branchCreateHint` · `ghm.branchDeleteHint` · `ghm.changes` · `ghm.cleanupTag` · `ghm.close` · `ghm.closeIssue` · `ghm.codeBinary` · `ghm.codeBranch` · `ghm.codeBranchCreateHint` · `ghm.codeBranches` · `ghm.codeCommits` · `ghm.codeCompare` · `ghm.codeConfirm` · `ghm.codeDefault` · `ghm.codeDelete` · `ghm.codeDeleteBranch` · `ghm.codeFiles` · `ghm.codeFrom` · `ghm.codeNewBranch` · `ghm.codeNoChanges` · `ghm.codeRef` · `ghm.codeTags` · `ghm.codeTruncated` · `ghm.codeUp` · `ghm.comment` · `ghm.commentPlaceholder` · `ghm.commit` · `ghm.commitHint` · `ghm.commitMessage` · `ghm.commitMessagePlaceholder` · `ghm.defaultBranch` · `ghm.deleteBranch` · `ghm.deleteReleaseHint` · `ghm.description` · `ghm.draft` · `ghm.empty` · `ghm.expand` · `ghm.filePath` · `ghm.files` · `ghm.generateNotes` · `ghm.head` · `ghm.homepage` · `ghm.issueState` · `ghm.issues` · `ghm.issuesAll` · `ghm.issuesClosed` · `ghm.issuesOpen` · `ghm.latest` · `ghm.logEmpty` · `ghm.merge` · `ghm.newBranch` · `ghm.newIssue` · `ghm.newPull` · `ghm.newRelease` · `ghm.noChanges` · `ghm.notCloned` · `ghm.notes` · `ghm.pickFiles` · `ghm.prFiles` · `ghm.prerelease` · `ghm.publish` · `ghm.publishBranch` · `ghm.publishBranchHint` · `ghm.pull` · `ghm.push` · `ghm.pushHint` · `ghm.ready` · `ghm.refresh` · `ghm.reopen` · `ghm.requestChanges` · `ghm.rerun` · `ghm.reviewPlaceholder` · `ghm.runCancel` · `ghm.runLog` · `ghm.save` · `ghm.shrink` · `ghm.switch` · `ghm.switchHint` · `ghm.tabAccount` · `ghm.tabActionsAdmin` · `ghm.tabCode` · `ghm.tabCommunity` · `ghm.tabDetails` · `ghm.tabGit` · `ghm.tabIssues` · `ghm.tabPulls` · `ghm.tabReleases` · `ghm.tabRuns` · `ghm.tabSecurity` · `ghm.tabSettings` · `ghm.tag` · `ghm.target` · `ghm.title` · `ghm.topics` · `ghm.upload` · `ghm.view` · `ghm.wiki` · `projects.failed` · `projects.ghCreate` · `projects.ghDelete` · `projects.ghDeleteForever` · `projects.gitStateHint` · `projects.pullHint`

</details>
