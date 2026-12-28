# `src/components/GithubAdmin.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/GithubAdmin.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Las áreas de `gh_admin.rs` dentro de «Gestionar…» (Actions: más, Configuración, Seguridad, Comunidad y Cuenta): lista de cada área con sus acciones, formularios, borrar con dos pulsaciones y «Pedir permisos».

**Lo que dice el propio archivo:**

> Áreas de «Gestionar…» que faltaban del diseño del 23-10 (`gh_admin.rs`):
> el resto de Actions, Configuración, Seguridad, Comunidad y Cuenta. Cada
> área es una lista con sus acciones; los formularios solo recogen datos,
> y el backend los valida y los convierte en órdenes `gh` fijas.

*Svelte 5 · 488 líneas*

## Relaciones

**Usa:** [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/components/GithubRepoManager.svelte`](GithubRepoManager.svelte.md)

## Textos traducidos

Usa 39 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`ghm.alertsOff` · `ghm.alertsOn` · `ghm.branch` · `ghm.collaboratorLogin` · `ghm.collaboratorPush` · `ghm.confirmAgain` · `ghm.delete` · `ghm.disable` · `ghm.download` · `ghm.empty` · `ghm.enable` · `ghm.enforceAdmins` · `ghm.grantAdmin` · `ghm.grantFailed` · `ghm.hookCreate` · `ghm.invite` · `ghm.keyAdd` · `ghm.keyReadOnly` · `ghm.keyTitle` · `ghm.linearHistory` · `ghm.needsAdminScope` · `ghm.pagesDisable` · `ghm.pagesEnable` · `ghm.protect` · `ghm.protectKeeps` · `ghm.read` · `ghm.remove` · `ghm.requirePullRequest` · `ghm.reviews` · `ghm.save` · `ghm.secretName` · `ghm.secretShow` · `ghm.secretValue` · `ghm.unprotect` · `ghm.variableName` · `ghm.variableValue` · `ghm.workflowInputs` · `ghm.workflowLaunch` · `ghm.workflowRun`

</details>
