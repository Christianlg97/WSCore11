# WTerminal · `projects` (63)

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Arquitectura](../../README.md) › [Contrato IPC](../README.md) › [Referencia de los comandos IPC](README.md)

## `projects` (63)

| Comando | Archivo | Parámetros | Devuelve | En `api.ts` | Qué hace |
|---|---|---|---|---|---|
| `projects_state_get` | `projects/commands.rs` | — | `ProjectsState` | `getProjectsState` | Estado del panel de proyectos: carpeta, anclados y repositorios conocidos. |
| `projects_downloaded` | `projects/commands.rs` | — | `Vec<github::LocalRepository>` | `listDownloadedProjects` | lo que ya está clonado en el disco. |
| `projects_cd` | `projects/commands.rs` | `tab_id: String`<br>`full_name: String` | `ActionResult` | `cdToProject` | lleva la terminal a la carpeta de un repositorio clonado. |
| `projects_lookup` | `projects/commands.rs` | `raw_target: String` | `LookupResult` | `lookupProject` | Acepta un login, `owner/repo` o una URL de github.com. |
| `projects_release` | `projects/commands.rs` | `full_name: String` | `ReleaseResult` | `getLatestRelease` | Última release de un repositorio de GitHub y sus archivos. |
| `projects_updates_check` | `projects/commands.rs` | — | `release_watch::ProjectUpdates` | `checkProjectUpdatesOnStartup` | Al arrancar: releases descargadas con versión nueva y clones con commits nuevos (`git ls-remote`). Solo lee; guarda lo encontrado para la descarga. |
| `projects_updates_download` | `projects/commands.rs` | `tab_id: String`<br>`full_name: String` | `DownloadResult` | `downloadProjectUpdate` | Baja los adjuntos emparejados de la release nueva que encontró `projects_updates_check`; nunca una URL del frontend. |
| `projects_download_release` | `projects/commands.rs` | `tab_id: String`<br>`full_name: String`<br>`asset_name: String` | `DownloadResult` | `downloadRelease` | Descargar una release es la vía corta para quien solo quiere USAR la herramienta: nada de clonar el repositorio ni compilarlo. |
| `projects_pin` | `projects/commands.rs` | `kind: String`<br>`value: String`<br>`pinned: Option<bool>` | `PinResult` | `pinProject` | Ancla o desancla un usuario o repositorio en Proyectos. |
| `projects_choose_folder` | `projects/commands.rs` | — | `ProjectsState` | `chooseProjectsFolder` | Abre el diálogo para cambiar la carpeta de proyectos. |
| `projects_open_github` | `projects/commands.rs` | `raw_target: String` | `String` | `openInGithub` | Devuelve el mensaje de error, o una cadena vacía si se abrió bien. |
| `projects_run` | `projects/commands.rs` | `tab_id: String`<br>`full_name: String` | `GitRunResult` | `runProject` | Escribe `git clone` o `git pull` en la terminal, según lo que haya ya en la carpeta de proyectos. |
| `projects_import` | `projects/commands.rs` | `path: String` | `ActionResult` | `importProject` | enlaza un repositorio que ya está en el disco (la carpeta o su `.git`) para que aparezca en Descargados. |
| `projects_forget_imported` | `projects/commands.rs` | `full_name: String` | `ActionResult` | `forgetImportedProject` | quita un repositorio importado de la lista. |
| `projects_detect` | `projects/commands.rs` | `cwd: String` | `Option<github::ImportedRepository>` | `detectImportableProject` | si la carpeta de una pestaña está dentro de un repositorio de GitHub desconocido, lo devuelve para sugerir importarlo. |
| `projects_dismiss_suggestion` | `projects/commands.rs` | `path: String` | `()` | `dismissImportableProject` | no volver a sugerir importar esa carpeta. |
| `github_cli_repositories` | `projects/commands.rs` | — | `Result<Vec<OwnRepository>, String>` | `githubCliRepositories` | los repositorios de la cuenta de `gh`, con su estado en el disco. |
| `github_cli_terminal` | `projects/commands.rs` | `tab_id: String`<br>`action: String` | `GitRunResult` | `githubCliTerminal` | lo de `gh` que necesita al usuario delante (iniciar sesión con el navegador, cerrarla, dar permiso para borrar) se escribe en una pestaña nueva, que hereda el PATH ya actualizado aunque `gh` se acabe de instalar. |
| `github_code_branches` | `projects/gh_code.rs` | `full_name: String` | `Result<Vec<GhBranch>, String>` | `githubCodeBranches` | Ramas de un repositorio (`gh api`). |
| `github_code_tags` | `projects/gh_code.rs` | `full_name: String` | `Result<Vec<GhTag>, String>` | `githubCodeTags` | Etiquetas de un repositorio (`gh api`). |
| `github_code_commits` | `projects/gh_code.rs` | `full_name: String`<br>`reference: String` | `Result<Vec<GhCommit>, String>` | `githubCodeCommits` | Commits de una rama (`gh api`). |
| `github_code_commit_files` | `projects/gh_code.rs` | `full_name: String`<br>`sha: String` | `Result<Vec<GhChangedFile>, String>` | `githubCodeCommitFiles` | Archivos cambiados en un commit (`gh api`). |
| `github_code_compare` | `projects/gh_code.rs` | `full_name: String`<br>`base: String`<br>`head: String` | `Result<Vec<GhChangedFile>, String>` | `githubCodeCompare` | Archivos que cambian entre dos referencias (`gh api …/compare`). |
| `github_code_contents` | `projects/gh_code.rs` | `full_name: String`<br>`path: String`<br>`reference: String` | `Result<GhContents, String>` | `githubCodeContents` | Contenido de una carpeta o un archivo en una referencia (`gh api …/contents`). |
| `github_code_branch_create` | `projects/gh_code.rs` | `full_name: String`<br>`branch: String`<br>`from: String` | `GhResult` | `githubCodeBranchCreate` | Crea una rama desde otra (`gh api` sobre `git/refs`). |
| `github_code_branch_delete` | `projects/gh_code.rs` | `full_name: String`<br>`branch: String`<br>`confirm: String` | `GhResult` | `githubCodeBranchDelete` | Borra una rama remota (`gh api` sobre `git/refs`). |
| `github_item_view` | `projects/gh_work.rs` | `full_name: String`<br>`kind: String`<br>`number: u64` | `Result<GhItemView, String>` | `githubItemView` | Detalle de una issue o pull request con sus comentarios (`gh issue|pr view`). |
| `github_item_comment` | `projects/gh_work.rs` | `full_name: String`<br>`kind: String`<br>`number: u64`<br>`body: String` | `GhResult` | `githubItemComment` | Comenta una issue o pull request (`gh issue|pr comment`). |
| `github_item_state` | `projects/gh_work.rs` | `full_name: String`<br>`kind: String`<br>`number: u64`<br>`action: String` | `GhResult` | `githubItemState` | Cierra o reabre una issue o pull request (`gh issue|pr close|reopen`). |
| `github_pull_ready` | `projects/gh_work.rs` | `full_name: String`<br>`number: u64` | `GhResult` | `githubPullReady` | Marca un borrador de pull request como listo para revisar (`gh pr ready`). |
| `github_pull_review` | `projects/gh_work.rs` | `full_name: String`<br>`number: u64`<br>`decision: String`<br>`body: String` | `GhResult` | `githubPullReview` | Revisa una pull request: aprobar, pedir cambios o comentar (`gh pr review`). |
| `github_issues_by_state` | `projects/gh_work.rs` | `full_name: String`<br>`state: String` | `Result<Vec<GhIssue>, String>` | `githubIssuesByState` | Issues abiertas, cerradas o todas (`gh issue list --state`). |
| `github_run_log` | `projects/gh_work.rs` | `full_name: String`<br>`id: u64` | `Result<String, String>` | `githubRunLog` | Registro de una ejecución de Actions (`gh run view --log`). |
| `github_run_cancel` | `projects/gh_work.rs` | `full_name: String`<br>`id: u64` | `GhResult` | `githubRunCancel` | Cancela una ejecución de Actions (`gh run cancel`). |
| `github_repo_details` | `projects/gh_manage.rs` | `full_name: String` | `Result<RepoDetails, String>` | `githubRepoDetails` | Datos editables de un repositorio: descripción, web, temas, rama por defecto e issues/wiki activados. |
| `github_repo_edit` | `projects/gh_manage.rs` | `full_name: String`<br>`change: RepoEdit` | `GhResult` | `githubRepoEdit` | Cambia esos datos (`gh repo edit`). |
| `github_releases` | `projects/gh_manage.rs` | `full_name: String` | `Result<Vec<GhRelease>, String>` | `githubReleases` | Releases de un repositorio (`gh release list`). |
| `github_release_assets` | `projects/gh_manage.rs` | `full_name: String`<br>`tag: String` | `Result<Vec<GhAsset>, String>` | `githubReleaseAssets` | Archivos adjuntos de una release (`gh release view`). |
| `github_release_create` | `projects/gh_manage.rs` | `full_name: String`<br>`draft: ReleaseDraft` | `GhResult` | `githubReleaseCreate` | Crea una release o un borrador con su etiqueta y notas (`gh release create`). |
| `github_release_upload` | `projects/gh_manage.rs` | `full_name: String`<br>`tag: String`<br>`files: Vec<String>` | `GhResult` | `githubReleaseUpload` | Sube archivos a una release (`gh release upload`). |
| `github_release_publish` | `projects/gh_manage.rs` | `full_name: String`<br>`tag: String` | `GhResult` | `githubReleasePublish` | Publica un borrador de release (`gh release edit --draft=false`). |
| `github_release_delete` | `projects/gh_manage.rs` | `full_name: String`<br>`tag: String`<br>`confirmation: String`<br>`cleanup_tag: bool` | `GhResult` | `githubReleaseDelete` | Borra una release y, si se pide, su etiqueta (`gh release delete --cleanup-tag`). |
| `github_release_delete_asset` | `projects/gh_manage.rs` | `full_name: String`<br>`tag: String`<br>`asset: String` | `GhResult` | `githubReleaseDeleteAsset` | Borra un archivo adjunto de una release (`gh release delete-asset`). |
| `github_pulls` | `projects/gh_manage.rs` | `full_name: String` | `Result<Vec<GhPull>, String>` | `githubPulls` | Pull requests abiertas (`gh pr list`). |
| `github_pull_create` | `projects/gh_manage.rs` | `full_name: String`<br>`head: String`<br>`base: String`<br>`title: String`<br>`body: String`<br>`draft: bool` | `GhResult` | `githubPullCreate` | Abre una pull request entre dos ramas (`gh pr create`). |
| `github_pull_merge` | `projects/gh_manage.rs` | `full_name: String`<br>`number: u64`<br>`method: String`<br>`delete_branch: bool` | `GhResult` | `githubPullMerge` | Fusiona una pull request con merge, squash o rebase (`gh pr merge`). |
| `github_issues` | `projects/gh_manage.rs` | `full_name: String` | `Result<Vec<GhIssue>, String>` | `githubIssues` | Issues abiertas (`gh issue list`). |
| `github_issue_create` | `projects/gh_manage.rs` | `full_name: String`<br>`title: String`<br>`body: String` | `GhResult` | `githubIssueCreate` | Abre una issue (`gh issue create`). |
| `github_issue_close` | `projects/gh_manage.rs` | `full_name: String`<br>`number: u64` | `GhResult` | `githubIssueClose` | Cierra una issue (`gh issue close`). |
| `github_runs` | `projects/gh_manage.rs` | `full_name: String` | `Result<Vec<GhRun>, String>` | `githubRuns` | Últimas ejecuciones de GitHub Actions (`gh run list`). |
| `github_run_rerun` | `projects/gh_manage.rs` | `full_name: String`<br>`id: u64` | `GhResult` | `githubRunRerun` | Repite los trabajos fallidos de una ejecución (`gh run rerun --failed`). |
| `github_admin_list` | `projects/gh_admin.rs` | `full_name: String`<br>`area: Area`<br>`branch: Option<String>` | `Result<AdminList, String>` | `githubAdminList` | Listas de «Gestionar…» que van por `gh_admin.rs` (Actions, configuración, seguridad, comunidad y cuenta). |
| `github_admin_action` | `projects/gh_admin.rs` | `full_name: String`<br>`action: AdminAction` | `GhResult` | `githubAdminAction` | Aplica un cambio de esas áreas (Actions, configuración, seguridad, comunidad, cuenta). |
| `git_local_status` | `projects/git_local.rs` | `full_name: String` | `Result<LocalGitStatus, String>` | `gitLocalStatus` | Estado de la copia local: rama, cambios, adelantos y retrasos respecto al remoto. |
| `git_downloaded_status` | `projects/git_local.rs` | `full_name: String` | `Result<LocalGitStatus, String>` | `gitDownloadedStatus` | Estado de Git de un repositorio de Descargados, para verlos todos de un vistazo sin abrir cada uno. |
| `git_local_commit` | `projects/git_local.rs` | `full_name: String`<br>`message: String` | `GhResult` | `gitLocalCommit` | Hace commit de los cambios de la copia local con el mensaje dado. |
| `git_local_branch` | `projects/git_local.rs` | `full_name: String`<br>`action: String`<br>`name: String` | `GhResult` | `gitLocalBranch` | Crea, cambia o borra una rama de la copia local. |
| `github_git_terminal` | `projects/commands.rs` | `tab_id: String`<br>`full_name: String`<br>`action: String` | `GitRunResult` | `githubGitTerminal` | subir (push), traer (pull) o publicar la rama actual de la copia local de un repositorio de la cuenta. |
| `github_cli_status` | `projects/gh_cli.rs` | — | `GhStatus` | `githubCliStatus` | Si GitHub CLI está instalado y con sesión, con qué cuenta, y sus repositorios. |
| `github_cli_create` | `projects/gh_cli.rs` | `name: String`<br>`description: String`<br>`private: bool`<br>`readme: bool` | `GhResult` | `githubCliCreate` | Crea un repositorio en la cuenta (`gh repo create`). |
| `github_cli_change` | `projects/gh_cli.rs` | `full_name: String`<br>`change: String` | `GhResult` | `githubCliChange` | Cambia la visibilidad o archiva/desarchiva un repositorio (`gh repo edit` / `gh repo archive`). |
| `github_cli_rename` | `projects/gh_cli.rs` | `full_name: String`<br>`new_name: String` | `GhResult` | `githubCliRename` | Renombra un repositorio (`gh repo rename`). |
| `github_cli_delete` | `projects/gh_cli.rs` | `full_name: String`<br>`confirmation: String` | `GhResult` | `githubCliDelete` | Borra un repositorio (`gh repo delete`; pide el permiso `delete_repo`). |

---

[← `platform` (17)](platform.md) · [`terminal` (4) →](terminal.md)
