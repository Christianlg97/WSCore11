# `src-tauri/src/projects/gh_cli.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/projects/gh_cli.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): «Mi GitHub»: sesión y repositorios de la cuenta con GitHub CLI (`gh api user`, `gh repo list/create/edit/archive/unarchive/rename/delete`) con argumentos fijos y validados (`valid_new_repo_name`, `create_args`, `change_args`…), solo sobre repositorios del último listado (`OWN_REPOSITORIES`); `gh auth setup-git` una vez con sesión. Login, logout y el permiso `delete_repo` van a una pestaña visible (`projects::commands::github_cli_terminal`).

**Lo que dice el propio archivo:**

> «Mi GitHub» en Proyectos: la cuenta y los repositorios del usuario a través
> de GitHub CLI (`gh`).
>
> WTerminal no guarda tokens ni contraseñas: la sesión es la de `gh`
> (`gh auth login --web` en una terminal visible, con el navegador). Lo demás
> son órdenes `gh` con argumentos fijos y validados, sin shell de por medio,
> y solo sobre repositorios que han salido del listado de la propia cuenta en
> esta sesión: el frontend no puede pedir que se borre un repositorio
> cualquiera escribiendo su nombre.

*Rust · 744 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `github_cli_change` | `full_name: String, change: String` | `githubCliChange` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) |  |
| `github_cli_create` | `name: String, description: String, private: bool, readme: bool` | `githubCliCreate` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) |  |
| `github_cli_delete` | `full_name: String, confirmation: String` | `githubCliDelete` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) |  |
| `github_cli_rename` | `full_name: String, new_name: String` | `githubCliRename` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) |  |
| `github_cli_status` | `—` | `githubCliStatus` | [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `GhStatus` | estructura | — |
| `GhRepository` | estructura | — |
| `GhResult` | estructura | — |
| `RepositoryChange` | enumeración | Cambios que se pueden hacer sobre un repositorio de la cuenta. |
| `RepositoryChange::parse` | función | — |
| `TerminalAction` | enumeración | Órdenes que necesitan al usuario delante (navegador, confirmaciones) y se escriben en una terminal visible. |
| `TerminalAction::parse` | función | — |
| `TerminalAction::args` | función | Argumentos de `gh`, siempre los mismos. |
| `gh_path` | función | Ruta de `gh`. Antes se resincroniza el PATH con el del sistema: si se acaba de instalar desde Entorno y dependencias, ya aparece. |
| `short_message` | función | Las primeras líneas con texto, como mucho 400 caracteres: lo que se enseña de un error de `gh`. |
| `looks_logged_out` | función | `gh` sin sesión dice cómo iniciarla; cualquier otro fallo es un error. |
| `parse_login` | función | `login` de `gh api user`. |
| `parse_repositories` | función | Salida de `gh repo list --json …`. Lo que no tenga un nombre válido se descarta en vez de llegar al panel. |
| `status` | función | — |
| `repositories` | función | Lista los repositorios de la cuenta y los recuerda como propios. |
| `own` | función | El repositorio, si ha salido del listado de la propia cuenta: lo que necesitan `gh_manage` y `git_local` antes de tocar nada. |
| `run_args_with_input` | función | `gh` con argumentos ya validados y un tiempo límite propio (subir los adjuntos de una release puede tardar bastante más que una consulta). Igual que [`run_args`], con `input` por la entrada estándar (secretos). |
| `run_args` | función | — |
| `valid_new_repo_name` | función | Nombre para un repositorio nuevo o renombrado: las reglas de GitHub y, además, ni `.`/`..` ni un guion delante, que `gh` tomaría por una opción. |
| `create_args` | función | Argumentos de `gh repo create`. El nombre sigue las reglas de GitHub y la descripción va sin caracteres de control y recortada. |
| `change_args` | función | — |
| `rename_args` | función | — |
| `delete_args` | función | — |
| `create` | función | — |
| `change` | función | — |
| `rename` | función | — |
| `delete` | función | Borrar exige escribir el nombre completo (`propietario/nombre`) tal cual. |

## Relaciones

**Usa:** [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/projects/github.rs`](github.rs.md)

**Lo usan:** [`src-tauri/src/projects/commands.rs`](commands.rs.md), [`src-tauri/src/projects/gh_admin.rs`](gh_admin.rs.md), [`src-tauri/src/projects/gh_code.rs`](gh_code.rs.md), [`src-tauri/src/projects/gh_manage.rs`](gh_manage.rs.md), [`src-tauri/src/projects/gh_work.rs`](gh_work.rs.md), [`src-tauri/src/projects/git_local.rs`](git_local.rs.md), [`src-tauri/src/projects/github.rs`](github.rs.md)

## Lo que garantizan sus pruebas

4 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El listado de gh se convierte en repositorios validos
- La sesion se lee de gh api user y sin sesion no es un error
- Las ordenes de gh llevan argumentos fijos y validados
- Solo se actua sobre repositorios del listado y borrar pide el nombre
