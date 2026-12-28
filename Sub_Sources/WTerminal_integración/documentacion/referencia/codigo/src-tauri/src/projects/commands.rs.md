# `src-tauri/src/projects/commands.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/projects/commands.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): IPC de proyectos, favoritos, descarga, CD y ejecución.

**Lo que dice el propio archivo:**

> Los comandos del panel de Proyectos y repositorios de GitHub.
>
> Port de los canales `projects:*` de `electron/main.js`. La lógica (la API,
> el catálogo, los comandos de git y de descompresión) está en `github`; aquí
> está lo que hace falta para atenderlos desde el frontend.
>
> Regla que atraviesa el módulo, igual que en los otros paneles: el frontend
> nunca manda un repositorio ni una URL que el backend no le haya dado antes.
> Una consulta se hace sobre un repositorio que esta sesión ya ha visto, y una
> descarga solo acepta adjuntos de la release que se acaba de enseñar. Sin
> esto, una inyección en el frontend podría hacer que la app descargara una
> URL cualquiera.

*Rust · 1624 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `github_cli_repositories` | `—` | `githubCliRepositories` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) | `projects:githubRepositories`: los repositorios de la cuenta de `gh`, con su estado en el disco. Se recuerdan como vistos para que Clonar, Actualizar, cd y Release funcionen igual que con los anclados. |
| `github_cli_terminal` | `tab_id: String, action: String` | `githubCliTerminal` | [`src/components/GithubAdmin.svelte`](../../../src/components/GithubAdmin.svelte.md), [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) | `projects:githubTerminal`: lo de `gh` que necesita al usuario delante (iniciar sesión con el navegador, cerrarla, dar permiso para borrar) se escribe en una pestaña nueva, que hereda el PATH ya actualizado aunque `gh` se acabe de instalar. |
| `github_git_terminal` | `tab_id: String, full_name: String, action: String` | `githubGitTerminal` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) | `projects:githubGit`: subir (push), traer (pull) o publicar la rama actual de la copia local de un repositorio de la cuenta. Va a una pestaña nueva y visible porque puede pedir credenciales; la carpeta y los argumentos los pone el backend. |
| `projects_cd` | `tab_id: String, full_name: String` | `cdToProject` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) | `projects:cd`: lleva la terminal a la carpeta de un repositorio clonado. |
| `projects_choose_folder` | `—` | `chooseProjectsFolder` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) | `projects:chooseFolder` |
| `projects_detect` | `cwd: String` | `detectImportableProject` | [`src/App.svelte`](../../../src/App.svelte.md) | `projects:detect`: si la carpeta de una pestaña está dentro de un repositorio de GitHub desconocido, lo devuelve para sugerir importarlo. |
| `projects_dismiss_suggestion` | `path: String` | `dismissImportableProject` | [`src/App.svelte`](../../../src/App.svelte.md) | `projects:dismiss`: no volver a sugerir importar esa carpeta. |
| `projects_download_release` | `tab_id: String, full_name: String, asset_name: String` | `downloadRelease` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md) | `projects:downloadRelease` |
| `projects_downloaded` | `—` | `listDownloadedProjects` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) | `projects:downloaded`: lo que ya está clonado en el disco. |
| `projects_forget_imported` | `full_name: String` | `forgetImportedProject` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) | `projects:forget`: quita un repositorio importado de la lista. La carpeta sigue en el disco tal cual. |
| `projects_import` | `path: String` | `importProject` | [`src/App.svelte`](../../../src/App.svelte.md), [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) | `projects:import`: enlaza un repositorio que ya está en el disco (la carpeta o su `.git`) para que aparezca en Descargados. No copia ni mueve nada. |
| `projects_lookup` | `raw_target: String` | `lookupProject` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md) | `projects:lookup` |
| `projects_open_github` | `raw_target: String` | `openInGithub` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | `projects:openGithub` |
| `projects_pin` | `kind: String, value: String, pinned: Option<bool>` | `pinProject` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) | `projects:pin` |
| `projects_release` | `full_name: String` | `getLatestRelease` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md) | `projects:release` |
| `projects_run` | `tab_id: String, full_name: String` | `runProject` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) | `projects:run` |
| `projects_state_get` | `—` | `getProjectsState` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) | `projects:state` |
| `projects_updates_check` | `—` | `checkProjectUpdatesOnStartup` | [`src/App.svelte`](../../../src/App.svelte.md) | `projects:updates-check`: al arrancar, si el ajuste lo permite, mira si las releases descargadas tienen versión nueva y si los clones tienen commits nuevos (`release_watch`). Solo lee y avisa. |
| `projects_updates_download` | `tab_id: String, full_name: String` | `downloadProjectUpdate` | [`src/App.svelte`](../../../src/App.svelte.md) | `projects:updates-download`: baja los adjuntos emparejados de la release nueva de un proyecto vigilado. Solo acepta lo que encontró `projects_updates_check`; el frontend no manda URLs ni nombres de archivo. |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PublicRepository` | estructura | Un repositorio tal y como lo ve el panel: lo que dice GitHub más lo que hay en el disco de esta máquina. |
| `Owner` | estructura | — |
| `ProjectsState` | estructura | — |
| `PublicProfile` | estructura | — |
| `LookupResult` | estructura | — |
| `ReleaseResult` | estructura | — |
| `download_asset_to_with_progress` | función | — |
| `download_asset_bytes_limited` | función | Descarga metadatos pequeños directamente en memoria, con un límite estricto y sin dejar temporales en el staging de la instalación. |
| `DownloadResult` | estructura | — |
| `PinResult` | estructura | — |
| `GitRunResult` | estructura | — |
| `OwnRepository` | estructura | Un repositorio de la cuenta («Mi GitHub»): lo que ve el panel más si es privado. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`checkProjectUpdatesOnStartup`

## Relaciones

**Usa:** [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/identity.rs`](../config/identity.rs.md), [`src-tauri/src/config/install_dir.rs`](../config/install_dir.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/config/settings.rs`](../config/settings.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/packages/command_not_found.rs`](../packages/command_not_found.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md), [`src-tauri/src/projects/gh_cli.rs`](gh_cli.rs.md), [`src-tauri/src/projects/gh_manage.rs`](gh_manage.rs.md), [`src-tauri/src/projects/git_local.rs`](git_local.rs.md), [`src-tauri/src/projects/github.rs`](github.rs.md), [`src-tauri/src/scripts/mod.rs`](../scripts/mod.rs.md), [`src-tauri/src/terminal/console_ui.rs`](../terminal/console_ui.rs.md)

**Lo usan:** [`src-tauri/src/updater/commands.rs`](../updater/commands.rs.md)

## Lo que garantizan sus pruebas

6 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El catalogo de fabrica ancla el perfil del proyecto y conserva los creditos
- El repositorio de actualizacion no se convierte en un anclado visible
- Una etiqueta de release con caracteres raros no se sale de su carpeta
- Una etiqueta vacia cae en latest en vez de dejar la carpeta sin nombre
- El nombre del adjunto se reduce a su ultimo tramo
- El catalogo separa el credito de los proyectos anclados

## Textos traducidos

Usa 31 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`console.extracted` · `console.intoFolder` · `console.needsTool` · `error.folderNotInView` · `error.noTab` · `error.notInView` · `error.replNotShell` · `error.repoNotInView` · `error.writeFailed` · `projects.ghMissingInstall` · `projects.gitFailed` · `projects.gitMissing` · `projects.importKnown` · `projects.importNoGithub` · `projects.importNotFound` · `projects.importNotRepo` · `projects.noDownloaded` · `projects.pinFailed` · `release.assetGone` · `release.badRedirect` · `release.httpError` · `release.stale` · `release.tooBig` · `verb.extract` · `verb.ghGrantAdmin` · `verb.ghGrantDelete` · `verb.ghLogin` · `verb.ghLogout` · `verb.gitPublish` · `verb.gitPull` · `verb.gitPush`

</details>
