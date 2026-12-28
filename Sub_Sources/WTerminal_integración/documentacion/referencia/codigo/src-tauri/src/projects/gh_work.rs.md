# `src-tauri/src/projects/gh_work.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/projects/gh_work.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): «Gestionar…» de «Mi GitHub», fase de trabajo diario: ver una issue o PR con descripción, etiquetas, comentarios y archivos (`gh issue|pr view --json`), comentar, cerrar y reabrir, PR de borrador a lista (`gh pr ready`) y revisiones (`gh pr review --approve|--request-changes`), issues por estado y el log de lo que falló en Actions (`gh run view --log-failed`, sin colores y recortado por el final) o cancelar una ejecución. Argumentos fijos y validados, solo repositorios de la cuenta.

**Lo que dice el propio archivo:**

> «Mi GitHub» → Gestionar…, fase 2 del punto 3 del plan de mejoras: el
> trabajo diario sobre pull requests, issues y Actions sin salir de la app.
>
> - Pull requests e issues: ver la descripción, las etiquetas y los
>   comentarios (y, en una PR, los archivos que cambia), comentar, cerrar y
>   reabrir; en una PR, además, pasar de borrador a lista y revisarla
>   (aprobar, pedir cambios o comentar).
> - Issues: la lista abiertas, cerradas o todas.
> - Actions: el log de lo que falló en una ejecución y cancelarla.
>
> Mismas reglas que `gh_manage`: órdenes `gh` con argumentos fijos y
> validados, sin shell, solo sobre repositorios del listado de la cuenta, y
> lo que se lee se sanea y se recorta antes de llegar al panel.

*Rust · 652 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `github_issues_by_state` | `full_name: String, state: String` | `githubIssuesByState` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_item_comment` | `full_name: String, kind: String, number: u64, body: String` | `githubItemComment` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_item_state` | `full_name: String, kind: String, number: u64, action: String` | `githubItemState` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_item_view` | `full_name: String, kind: String, number: u64` | `githubItemView` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_pull_ready` | `full_name: String, number: u64` | `githubPullReady` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_pull_review` | `full_name: String, number: u64, decision: String, body: String` | `githubPullReview` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_run_cancel` | `full_name: String, id: u64` | `githubRunCancel` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_run_log` | `full_name: String, id: u64` | `githubRunLog` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `ItemKind` | enumeración | Si el elemento es una issue o una pull request: cambia la orden de `gh`. |
| `ItemKind::parse` | función | — |
| `GhComment` | estructura | — |
| `GhPullFile` | estructura | — |
| `GhItemView` | estructura | — |
| `parse_item_view` | función | — |
| `item_view_args` | función | — |
| `comment_args` | función | — |
| `state_args` | función | `close` o `reopen`. Cerrar una PR no la fusiona. |
| `ready_args` | función | — |
| `review_args` | función | Revisión de una PR: `approve`, `request-changes` o `comment`. Pedir cambios y comentar necesitan texto; aprobar puede ir sin él. |
| `issues_args` | función | — |
| `run_log_args` | función | — |
| `run_cancel_args` | función | — |
| `clean_log` | función | El log de Actions trae colores ANSI y marcas de tiempo; se quitan los caracteres de control (menos saltos y tabuladores) y se recorta por el final, que es donde suele estar el error. |

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/projects/gh_cli.rs`](gh_cli.rs.md), [`src-tauri/src/projects/gh_manage.rs`](gh_manage.rs.md)

## Lo que garantizan sus pruebas

3 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Las ordenes llevan argumentos fijos y validados
- La vista sanea comentarios etiquetas y archivos
- El log pierde colores y se recorta por el final
