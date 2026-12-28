# `src-tauri/src/projects/gh_manage.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/projects/gh_manage.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): «Gestionar…» de «Mi GitHub» con `gh`: detalles (`gh repo view/edit`), releases (`gh release list/view/create/upload/edit/delete/delete-asset`), pull requests (`gh pr list/create/merge`), issues (`gh issue list/create/close`) y Actions (`gh run list/rerun`). Argumentos fijos y validados (`valid_ref_name`, `valid_topic`, `valid_homepage`, `valid_files`…), JSON saneado (`parse_*`) y solo repositorios del listado (`gh_cli::own`).

**Lo que dice el propio archivo:**

> «Mi GitHub» ampliado: gestionar un repositorio de la cuenta con GitHub CLI.
>
> Detalles (descripción, web, temas, rama por defecto, issues y wiki),
> releases (crear con notas y adjuntos, subir más adjuntos, publicar un
> borrador, borrar), pull requests (crear y fusionar), issues (crear y
> cerrar) y Actions (ver y relanzar lo que falló).
>
> Las mismas reglas que `gh_cli`: órdenes `gh` con argumentos fijos y
> validados, sin shell de por medio, y solo sobre repositorios que han salido
> del listado de la propia cuenta en esta sesión. Lo que se lee de `gh` se
> sanea antes de llegar al panel.

*Rust · 1490 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `github_issue_close` | `full_name: String, number: u64` | `githubIssueClose` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_issue_create` | `full_name: String, title: String, body: String` | `githubIssueCreate` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_issues` | `full_name: String` | `githubIssues` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_pull_create` | `full_name: String, head: String, base: String, title: String, body: String, draft: bool` | `githubPullCreate` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_pull_merge` | `full_name: String, number: u64, method: String, delete_branch: bool` | `githubPullMerge` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_pulls` | `full_name: String` | `githubPulls` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_release_assets` | `full_name: String, tag: String` | `githubReleaseAssets` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_release_create` | `full_name: String, draft: ReleaseDraft` | `githubReleaseCreate` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_release_delete` | `full_name: String, tag: String, confirmation: String, cleanup_tag: bool` | `githubReleaseDelete` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_release_delete_asset` | `full_name: String, tag: String, asset: String` | `githubReleaseDeleteAsset` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_release_publish` | `full_name: String, tag: String` | `githubReleasePublish` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_release_upload` | `full_name: String, tag: String, files: Vec<String>` | `githubReleaseUpload` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_releases` | `full_name: String` | `githubReleases` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_repo_details` | `full_name: String` | `githubRepoDetails` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_repo_edit` | `full_name: String, change: RepoEdit` | `githubRepoEdit` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_run_rerun` | `full_name: String, id: u64` | `githubRunRerun` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_runs` | `full_name: String` | `githubRuns` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `valid_ref_name` | función | Nombre de rama o etiqueta: un subconjunto prudente de lo que acepta git (`check-ref-format`). Nunca empieza por guion: `gh` y `git` lo tomarían por una opción. |
| `clean_line` | función | Una línea de texto (título, descripción): sin caracteres de control, recortada. |
| `clean_body` | función | Un texto largo (notas, cuerpo): conserva saltos de línea y tabuladores. |
| `valid_topic` | función | Tema de GitHub: minúsculas, números y guiones, hasta 50. |
| `valid_homepage` | función | Web del repositorio: vacía (se borra) o una URL http(s) sin espacios. |
| `topic_changes` | función | Temas a añadir y a quitar para pasar de `current` a `desired`. |
| `valid_files` | función | Archivos para adjuntar: rutas absolutas a archivos que existen, sin `#` (`gh` lo leería como «archivo#etiqueta»), sin repetir y como mucho 50. |
| `valid_asset_name` | función | Nombre de un adjunto ya subido. |
| `RepoDetails` | estructura | — |
| `parse_details` | función | — |
| `RepoEdit` | estructura | Lo que se puede cambiar de un repositorio. `current_topics` son los que tenía al abrir el formulario: de ahí salen los que se añaden y se quitan. |
| `edit_args` | función | — |
| `GhRelease` | estructura | — |
| `parse_releases` | función | — |
| `GhAsset` | estructura | — |
| `parse_assets` | función | — |
| `ReleaseDraft` | estructura | Una release nueva. Sin notas ni «notas automáticas» se manda `--notes ""`: sin nada, `gh` intentaría abrir un editor. |
| `release_create_args` | función | — |
| `release_upload_args` | función | — |
| `release_publish_args` | función | — |
| `release_delete_args` | función | — |
| `release_delete_asset_args` | función | — |
| `GhPull` | estructura | — |
| `parse_pulls` | función | — |
| `GhIssue` | estructura | — |
| `parse_issues` | función | — |
| `GhRun` | estructura | — |
| `parse_runs` | función | — |
| `MergeMethod` | enumeración | — |
| `MergeMethod::parse` | función | — |
| `pull_create_args` | función | — |
| `pull_merge_args` | función | — |
| `issue_create_args` | función | — |
| `issue_close_args` | función | — |
| `run_rerun_args` | función | — |
| `details` | función | — |
| `edit` | función | — |
| `releases` | función | — |
| `assets` | función | — |
| `release_create` | función | — |
| `release_upload` | función | — |
| `release_publish` | función | — |
| `release_delete` | función | Borrar exige escribir la etiqueta tal cual. |
| `release_delete_asset` | función | — |
| `pulls` | función | — |
| `pull_create` | función | — |
| `pull_merge` | función | — |
| `issues` | función | — |
| `issue_create` | función | — |
| `issue_close` | función | — |
| `runs` | función | — |
| `run_rerun` | función | — |

## Relaciones

**Usa:** [`src-tauri/src/projects/gh_cli.rs`](gh_cli.rs.md)

**Lo usan:** [`src-tauri/src/projects/commands.rs`](commands.rs.md), [`src-tauri/src/projects/gh_admin.rs`](gh_admin.rs.md), [`src-tauri/src/projects/gh_code.rs`](gh_code.rs.md), [`src-tauri/src/projects/gh_work.rs`](gh_work.rs.md), [`src-tauri/src/projects/git_local.rs`](git_local.rs.md)

## Lo que garantizan sus pruebas

7 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Las ramas y etiquetas siguen las reglas de git y nunca empiezan por guion
- Editar construye argumentos fijos y solo cambia los temas que cambian
- Los detalles de gh se leen saneados
- Crear una release pide notas y valida los adjuntos
- Publicar borrar y quitar adjuntos llevan argumentos fijos
- Pull requests issues y actions se construyen y se leen
- Solo se gestionan repositorios del listado de la cuenta
