# `src-tauri/src/projects/git_local.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/projects/git_local.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Git en la copia local de un repositorio de la cuenta (`local_clone`: la carpeta la calcula el backend): estado (`parse_status`), commit de todo y ramas (`branch_args`: `switch -c`, `switch`, `branch -d`), sin preguntas (`GIT_TERMINAL_PROMPT=0`). Push, pull y publicar rama van a una pestaña visible (`commands::github_git_terminal` con `github::build_git_sync_command`).

**Lo que dice el propio archivo:**

> «Mi GitHub» ampliado: git en la copia local de un repositorio de la cuenta.
>
> Ver los cambios, hacer commit y crear, cambiar o borrar ramas se hace aquí
> con `git -C <copia>` y argumentos fijos: son operaciones locales que no
> piden credenciales. Subir (push), traer (pull) y publicar una rama van a una
> pestaña visible (`commands::github_git_terminal`), porque pueden preguntar.
>
> La carpeta nunca la elige el panel: sale de la carpeta de proyectos y del
> nombre del repositorio (`<proyectos>/<propietario>/<nombre>`), y solo para
> repositorios del listado de la cuenta.

*Rust · 473 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `git_downloaded_status` | `full_name: String` | `gitDownloadedStatus` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) | Estado de Git de un repositorio de Descargados, para verlos todos de un vistazo sin abrir cada uno. Solo lee: `git status` y la lista de ramas. |
| `git_local_branch` | `full_name: String, action: String, name: String` | `gitLocalBranch` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `git_local_commit` | `full_name: String, message: String` | `gitLocalCommit` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `git_local_status` | `full_name: String` | `gitLocalStatus` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `ChangedFile` | estructura | — |
| `LocalGitStatus` | estructura | — |
| `parse_status` | función | Lee la salida de `git status --porcelain=v1 --branch`. |
| `commit_message` | función | Mensaje de commit: sin caracteres de control salvo saltos de línea. |
| `BranchAction` | enumeración | Qué se hace con una rama. |
| `BranchAction::parse` | función | — |
| `branch_args` | función | `git switch -c`, `git switch` o `git branch -d` (nunca `-D`: una rama sin fusionar no se borra). |
| `status_at` | función | — |
| `commit_at` | función | Añade todos los cambios y hace commit con el mensaje. |
| `branch_at` | función | — |
| `local_clone` | función | La copia local de un repositorio de la cuenta, si está clonada. |

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/projects/gh_cli.rs`](gh_cli.rs.md), [`src-tauri/src/projects/gh_manage.rs`](gh_manage.rs.md), [`src-tauri/src/projects/github.rs`](github.rs.md)

**Lo usan:** [`src-tauri/src/projects/commands.rs`](commands.rs.md)

## Lo que garantizan sus pruebas

4 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El estado de git se lee con rama seguimiento y archivos
- Las ramas se crean cambian y borran con argumentos fijos
- Solo las copias de repositorios de la cuenta
- Commit y ramas en una copia real

## Textos traducidos

Usa 15 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`git.local.branchCreated` · `git.local.branchDeleted` · `git.local.branchSwitched` · `git.local.committed` · `git.local.folderUnresolved` · `git.local.identityMissing` · `git.local.invalidBranch` · `git.local.messageRequired` · `git.local.notCloned` · `git.local.notDownloaded` · `git.local.notInAccount` · `git.local.nothingToCommit` · `git.local.timeout` · `git.local.unfinished` · `git.local.unknownBranchAction`

</details>
