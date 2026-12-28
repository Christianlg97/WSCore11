# `src/lib/types.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/types.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Tipos compartidos de respuestas IPC, acciones, preferencias, inventarios y eventos.

**Lo que dice el propio archivo:**

> Los tipos que cruzan la frontera con Rust. Cada uno corresponde a un
> `Serialize` del backend; los nombres son camelCase porque así viajaban ya en
> la versión Electron y así los serializa serde (`rename_all = "camelCase"`).

*TypeScript · 1751 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `ShellKind` | tipo | — |
| `Transport` | tipo | — |
| `Environment` | interfaz | — |
| `EnvironmentList` | interfaz | — |
| `Inventory` | interfaz | Lo que el backend sabe del sistema además de la lista de entornos. Llega con `envs-updated`, cuando termina la detección completa. |
| `SemanticZoneEvent` | interfaz | Marca semántica OSC 133 recibida desde una shell compatible. |
| `TabSummary` | interfaz | — |
| `TabList` | interfaz | — |
| `ThemePalette` | interfaz | — |
| `ThemePreset` | interfaz | — |
| `CustomTheme` | interfaz | Tema guardado por el usuario («Guardar como tema»). |
| `FontFamily` | interfaz | — |
| `LanguageOption` | interfaz | — |
| `Preferences` | interfaz | — |
| `TranslationCatalog` | interfaz | — |
| `Skin` | interfaz | Un tema instalable (`src-tauri/src/config/skins.rs`). |
| `SkinShell` | interfaz | — |
| `SkinStyle` | interfaz | — |
| `BarOrder` | interfaz | — |
| `PartStyle` | interfaz | — |
| `SkinEntry` | interfaz | — |
| `PreferencesPayload` | interfaz | — |
| `ProfileTransferResult` | interfaz | — |
| `ProfileProgramsOutcome` | interfaz | Los programas de un perfil al importarlo. `missing` es `null` mientras la comprobación de Dependencias no haya terminado. |
| `ProfileSummary` | interfaz | Qué trae un perfil antes de importarlo (`profile_inspect`, 20-12). |
| `ProfileEntry` | interfaz | Un perfil portable de su carpeta (`profile_status`). |
| `ProfileStatus` | interfaz | La carpeta de los perfiles portables (`<carpeta propia>/configuracion/perfiles`), los que hay y si hay algo propio que guardar. |
| `PluginInfo` | interfaz | — |
| `DesktopIntegrationStatus` | interfaz | «Abrir con LTerminal» en el gestor de archivos de Linux: una entrada de escritorio del usuario con `MimeType=inode/directory` (17-11). |
| `WindowsSudoStatus` | interfaz | El sudo de Windows (11 24H2+): si existe y su modo de `sudo config`. |
| `WindowsIntegrationStatus` | interfaz | — |
| `AssociationOpener` | tipo | Quién abre una extensión con doble clic, según Windows. |
| `ScriptAssociation` | interfaz | Una extensión y lo que tiene puesto (`platform/script_associations.rs`). |
| `DefaultTerminalChoice` | tipo | — |
| `DefaultTerminalStatus` | interfaz | — |
| `DefaultTerminalHandoff` | interfaz | WTerminal como terminal predeterminada de Windows (15-12, `platform/default_terminal.rs`). |
| `ShellExtrasStatus` | interfaz | — |
| `ExternalOpenEvent` | interfaz | Una pestaña que pidió otro programa (`wterminal open`, un traspaso). |
| `PathIntegrationStatus` | interfaz | — |
| `ShellAssistComponent` | interfaz | Estado de las sugerencias y colores de cada shell (`terminal::shell_assist`). |
| `ShellAssistShell` | interfaz | — |
| `AgentControlRequest` | interfaz | Una orden de una IA con `wterminal --ctl` (`app::agent_control`). |
| `ShellAssistStatus` | interfaz | — |
| `WslVirtualizationNotice` | interfaz | Lo que impide virtualizar a WSL, visto al abrir su pestaña (21-12, `wsl_virtualization_check`). |
| `AiKeyOffer` | interfaz | — |
| `AiKeyStored` | interfaz | Una clave de IA guardada (`ai_key_list`): la variable y quién la usa. |
| `AgentChatAgent` | interfaz | Un agente del chat lateral (`environments::agent_chat::ChatAgent`). |
| `AgentChatFailureHelp` | interfaz | Qué ofrecer tras un fallo (`agent_chat::FailureHelp`). |
| `AgentChatModels` | interfaz | Los modelos de un agente (`agent_chat::ChatModels`). |
| `AgentChatAttachment` | interfaz | Un adjunto de texto leído para el chat (`agent_chat_read_attachment`). |
| `AiKeySaveResult` | interfaz | Respuesta de `ai_key_save`. |
| `TerminalLinkResult` | interfaz | Respuesta de `terminal_open_link` (`terminal::links::LinkOpenResult`). |
| `StorageLocationInfo` | interfaz | Para qué sirve una carpeta y si se puede borrar (`config::toolchain_store::LocationInfo`). |
| `ToolchainStoreCache` | interfaz | — |
| `ToolchainStoreCategory` | tipo | — |
| `StoreAdoptMethod` | tipo | Cómo se trae algo ya instalado a la carpeta propia (`store_adopt`). |
| `StoreAdoptState` | tipo | `confirming`: «Confirmar» se quedó a medias; ya no se puede deshacer. |
| `StoreAdoptItem` | interfaz | — |
| `StoreImportResult` | interfaz | El archivo de «Exportar la lista» (`wterminal-store-v1`). |
| `ToolchainStoreLocation` | interfaz | Carpeta de WTerminal (`app`) o de otra herramienta (`external`); solo se mide y se explica. |
| `ToolchainStoreStatus` | interfaz | — |
| `InternalCommand` | interfaz | — |
| `AppInfo` | interfaz | — |
| `ScriptType` | tipo | Cómo se ejecuta (o se abre) un archivo. No es lo mismo que su extensión: un archivo sin extensión con shebang `#!/bin/bash` es `shell`. |
| `ScriptEntry` | interfaz | — |
| `FileType` | interfaz | Una casilla de «Tipos de archivo». Salen todas del backend, de la misma tabla que la integración con Windows y `wterminal run`. |
| `FileGroup` | interfaz | — |
| `ScanStopReason` | tipo | Por qué se paró un escaneo antes de terminar. |
| `ScanInfo` | interfaz | — |
| `ScriptsPanel` | interfaz | — |
| `ActionResult` | interfaz | Resultado de una acción de panel que escribe en la terminal o toca un archivo. `suggestion` aparece cuando el sistema no supo abrir algo. |
| `ViewerSuggestion` | interfaz | Qué visor haría falta instalar para abrir un tipo de archivo. `actionId` es una acción real del panel de dependencias. |
| `ExplorerEntry` | interfaz | — |
| `Listing` | interfaz | — |
| `FsResult` | interfaz | — |
| `InstalledManager` | interfaz | — |
| `InstallableManager` | interfaz | — |
| `ManagerChoices` | interfaz | — |
| `OpenDirectoryResult` | interfaz | — |
| `Repository` | interfaz | — |
| `PublicRepository` | interfaz | — |
| `Profile` | interfaz | — |
| `PublicProfile` | interfaz | — |
| `ProjectOwner` | interfaz | — |
| `ProjectsState` | interfaz | — |
| `LocalRepository` | interfaz | Un repositorio que YA está clonado en el disco. Se descubre recorriendo la carpeta de proyectos, sin consultar a GitHub: la sección funciona sin red. |
| `GhComment` | interfaz | «Mi GitHub» → una issue o pull request abierta en detalle. |
| `GhPullFile` | interfaz | — |
| `GhItemView` | interfaz | — |
| `GhItemKind` | tipo | — |
| `GhBranch` | interfaz | «Mi GitHub» → Código. |
| `GhTag` | interfaz | — |
| `GhCommit` | interfaz | — |
| `GhChangedFile` | interfaz | — |
| `GhEntry` | interfaz | — |
| `GhContents` | tipo | — |
| `ImportableRepository` | interfaz | Repositorio git encontrado en la carpeta de una pestaña y que se puede importar. |
| `RateLimit` | interfaz | Lo que queda del límite de consultas públicas de GitHub. |
| `LookupResult` | interfaz | — |
| `ReleaseAsset` | interfaz | — |
| `Release` | interfaz | — |
| `ReleaseResult` | interfaz | — |
| `DownloadResult` | interfaz | — |
| `PinResult` | interfaz | — |
| `GhStatus` | interfaz | «Mi GitHub»: la sesión de GitHub CLI (`gh`). WTerminal no guarda tokens. |
| `OwnRepository` | interfaz | Un repositorio de la cuenta de `gh`, con su estado en el disco. |
| `GhResult` | interfaz | — |
| `GhRepositoryChange` | tipo | — |
| `GhRepoDetails` | interfaz | «Mi GitHub» ampliado (`projects/gh_manage.rs`, `projects/git_local.rs`). |
| `GhRepoEdit` | interfaz | — |
| `GhRelease` | interfaz | — |
| `GhAsset` | interfaz | — |
| `GhReleaseDraft` | interfaz | — |
| `GhPull` | interfaz | — |
| `GhIssue` | interfaz | — |
| `GhRun` | interfaz | — |
| `GhMergeMethod` | tipo | — |
| `LocalGitStatus` | interfaz | — |
| `GitBranchAction` | tipo | — |
| `GitTerminalAction` | tipo | — |
| `GhTerminalAction` | tipo | — |
| `GhAdminArea` | tipo | Áreas de «Gestionar…» que van por `gh_admin.rs`. |
| `GhAdminRow` | interfaz | — |
| `GhAdminList` | interfaz | — |
| `GhAdminAction` | tipo | Cambios de `gh_admin.rs`; el backend valida cada campo. |
| `GitRunResult` | interfaz | — |
| `InstallAction` | interfaz | Una acción del panel. `command` viaja solo para poder enseñarlo: lo que se ejecuta se pide por `id`, y el backend usa el comando que él generó. |
| `InstallList` | interfaz | — |
| `InstallRunResult` | interfaz | — |
| `LToolsAction` | interfaz | Acción declarativa publicada por LTools. `args` es argv, nunca una cadena que LTerminal deba dividir o interpretar como shell. |
| `LToolsActionList` | interfaz | — |
| `UpdateStatus` | interfaz | — |
| `PackageUpdateSource` | interfaz | Lo pendiente en un origen de programas (WinGet, Chocolatey, AUR…). |
| `PackageUpdateSourceInfo` | interfaz | Un origen de programas de este equipo, para elegir de cuáles avisar. |
| `PackageUpdateStatus` | interfaz | — |
| `ProjectReleaseUpdate` | interfaz | Release nueva de un proyecto cuya release ya está descargada (21-12). |
| `ProjectCloneUpdate` | interfaz | Repositorio clonado con commits nuevos en su rama remota. |
| `ProjectUpdates` | interfaz | — |
| `UpdateProgress` | interfaz | — |
| `UpdateResult` | interfaz | — |
| `DataEvent` | interfaz | — |
| `CommandResizeEvent` | interfaz | Geometría solicitada por una acción de panel antes de escribir su comando. |
| `ExitEvent` | interfaz | — |
| `ClearEvent` | interfaz | — |
| `TabClosedEvent` | interfaz | — |
| `ToolSuggestion` | interfaz | La shell dijo que no conoce un comando de una herramienta que la app sabe instalar. `actionId` es la acción del panel de dependencias, o null si en este sistema no hay instalación automática. |
| `CommandNotFoundEvent` | interfaz | — |
| `EnvChangedEvent` | interfaz | — |
| `CwdChangedEvent` | interfaz | La shell ha revelado un directorio de trabajo nuevo en su prompt. |
| `ProgramSetting` | interfaz | Un ajuste de un programa de la terminal (`config/programs.rs`, 22-11). |
| `ProgramSection` | interfaz | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`fastfetchColor`, `terminalCursorColor`, `uiDangerColor`, `uiFavoriteColor`, `uiOnlineColor`, `uiScale`, `uiSuccessColor`, `uiWarningColor`

## Relaciones

**Lo usan:** [`src/App.svelte`](../App.svelte.md), [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md), [`src/components/CommandPalette.svelte`](../components/CommandPalette.svelte.md), [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md), [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md), [`src/components/GithubAdmin.svelte`](../components/GithubAdmin.svelte.md), [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md), [`src/components/ProfileImport.svelte`](../components/ProfileImport.svelte.md), [`src/components/ProgramsSettings.svelte`](../components/ProgramsSettings.svelte.md), [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/SettingsResetDialog.svelte`](../components/SettingsResetDialog.svelte.md), [`src/components/SkinEditor.svelte`](../components/SkinEditor.svelte.md), [`src/components/SkinPreview.svelte`](../components/SkinPreview.svelte.md), [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md), [`src/components/TabBar.svelte`](../components/TabBar.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/components/ThemeEditor.svelte`](../components/ThemeEditor.svelte.md), [`src/components/Toolbar.svelte`](../components/Toolbar.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md), [`src/lib/api.ts`](api.ts.md), [`src/lib/appState.svelte.ts`](appState.svelte.ts.md), [`src/lib/command-palette.ts`](command-palette.ts.md), [`src/lib/dependency-check.ts`](dependency-check.ts.md), [`src/lib/ltools-selection.ts`](ltools-selection.ts.md), [`src/lib/profile-update.ts`](profile-update.ts.md), [`src/lib/script-types.ts`](script-types.ts.md), [`src/lib/skin-parts.ts`](skin-parts.ts.md), [`src/lib/skin.ts`](skin.ts.md), [`src/lib/theme.ts`](theme.ts.md), [`src/lib/windows-integration.ts`](windows-integration.ts.md)
