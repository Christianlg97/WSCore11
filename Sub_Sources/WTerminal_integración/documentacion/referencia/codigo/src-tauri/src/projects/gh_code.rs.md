# `src-tauri/src/projects/gh_code.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/projects/gh_code.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): «Gestionar…» → Código de «Mi GitHub» con `gh api`: archivos y carpetas por rama (`contents`), commits con sus cambios, comparar ramas o etiquetas, y listar, crear y borrar ramas (nunca la rama por defecto, confirmando el nombre). Rutas fijas con parámetros validados (`encode_repo_path`, `valid_ref_name`), respuestas saneadas y recortadas (`parse_*`) y solo repositorios del listado (`gh_cli::own`).

**Lo que dice el propio archivo:**

> «Mi GitHub» → Código (fase 1 del punto 3 del plan de mejoras): explorar
> archivos y carpetas por rama, ver un archivo, el historial de commits con
> sus cambios, y listar, crear y borrar ramas y etiquetas.
>
> Mismas reglas que `gh_manage`: solo repositorios del listado de la propia
> cuenta, `gh api` con método y ruta fijos (nunca una ruta que llegue del
> panel tal cual) y parámetros validados. Lo que devuelve GitHub se sanea y
> se recorta antes de llegar al panel.

*Rust · 594 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `github_code_branch_create` | `full_name: String, branch: String, from: String` | `githubCodeBranchCreate` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_code_branch_delete` | `full_name: String, branch: String, confirm: String` | `githubCodeBranchDelete` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_code_branches` | `full_name: String` | `githubCodeBranches` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_code_commit_files` | `full_name: String, sha: String` | `githubCodeCommitFiles` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_code_commits` | `full_name: String, reference: String` | `githubCodeCommits` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_code_compare` | `full_name: String, base: String, head: String` | `githubCodeCompare` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_code_contents` | `full_name: String, path: String, reference: String` | `githubCodeContents` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |
| `github_code_tags` | `full_name: String` | `githubCodeTags` | [`src/components/GithubRepoManager.svelte`](../../../src/components/GithubRepoManager.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `GhBranch` | estructura | — |
| `GhTag` | estructura | — |
| `GhCommit` | estructura | — |
| `GhChangedFile` | estructura | — |
| `GhEntry` | estructura | — |
| `GhContents` | enumeración | — |
| `encode_repo_path` | función | Una ruta dentro del repositorio: segmentos sin `..` ni vacíos, caracteres prudentes y cada segmento codificado para la URL de la API. |
| `parse_branches` | función | — |
| `parse_tags` | función | — |
| `parse_commits` | función | — |
| `parse_changed_files` | función | — |
| `parse_contents` | función | — |
| `branches` | función | — |
| `tags` | función | — |
| `commits` | función | — |
| `commit_files` | función | — |
| `compare` | función | — |
| `contents` | función | — |
| `branch_create` | función | Crea una rama a partir de otra rama o etiqueta. |
| `branch_delete` | función | Borra una rama remota. Nunca la rama por defecto. |

## Relaciones

**Usa:** [`src-tauri/src/projects/gh_cli.rs`](gh_cli.rs.md), [`src-tauri/src/projects/gh_manage.rs`](gh_manage.rs.md)

## Lo que garantizan sus pruebas

4 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Las rutas del repositorio se codifican y rechazan saltos
- El panel recibe el tipo de contenido en minusculas
- El contenido distingue carpetas texto y binarios
- Los commits sin sha o url de github se descartan
