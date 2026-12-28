# `src/lib/api.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/api.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Envoltorios tipados de todos los comandos y eventos; cola y época de entrada por pestaña; APIs de ventana, diálogos y portapapeles.

**Lo que dice el propio archivo:**

> Puente con el backend. Ocupa el sitio que tenía `electron/preload.js`: el
> resto del frontend no llama nunca a `invoke` ni a `listen` directamente, sino
> a las funciones de aquí, que son las únicas que conocen los nombres de los
> comandos y la forma de sus cargas.
>
> La mayoría de llamadas llevan un `tabId`: cada pestaña tiene su propio pty en
> el backend, y hay que decirle a cuál se refiere cada una.

*TypeScript · 1108 líneas*

## Función → comando IPC → archivo de Rust

| Función | Comando | En Rust | La usan |
|---|---|---|---|
| `activateTab` | `tabs_activate` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `agentChatAgents` | `agent_chat_agents` | [`src-tauri/src/environments/agent_chat.rs`](../../src-tauri/src/environments/agent_chat.rs.md) | [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `agentChatAsk` | `agent_chat_ask` | [`src-tauri/src/environments/agent_chat.rs`](../../src-tauri/src/environments/agent_chat.rs.md) | [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md) |
| `agentChatCancel` | `agent_chat_cancel` | [`src-tauri/src/environments/agent_chat.rs`](../../src-tauri/src/environments/agent_chat.rs.md) | [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md) |
| `agentChatFailureHelp` | `agent_chat_failure_help` | [`src-tauri/src/environments/agent_chat.rs`](../../src-tauri/src/environments/agent_chat.rs.md) | [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md) |
| `agentChatHistoryClear` | `agent_chat_history_clear` | [`src-tauri/src/environments/agent_chat_history.rs`](../../src-tauri/src/environments/agent_chat_history.rs.md) | [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md) |
| `agentChatHistoryDelete` | `agent_chat_history_delete` | [`src-tauri/src/environments/agent_chat_history.rs`](../../src-tauri/src/environments/agent_chat_history.rs.md) | [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md) |
| `agentChatHistoryList` | `agent_chat_history_list` | [`src-tauri/src/environments/agent_chat_history.rs`](../../src-tauri/src/environments/agent_chat_history.rs.md) | [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md) |
| `agentChatHistoryLoad` | `agent_chat_history_load` | [`src-tauri/src/environments/agent_chat_history.rs`](../../src-tauri/src/environments/agent_chat_history.rs.md) | [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md) |
| `agentChatHistoryPin` | `agent_chat_history_pin` | [`src-tauri/src/environments/agent_chat_history.rs`](../../src-tauri/src/environments/agent_chat_history.rs.md) | [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `agentChatHistorySave` | `agent_chat_history_save` | [`src-tauri/src/environments/agent_chat_history.rs`](../../src-tauri/src/environments/agent_chat_history.rs.md) | [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md), [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md) |
| `agentChatModels` | `agent_chat_models` | [`src-tauri/src/environments/agent_chat.rs`](../../src-tauri/src/environments/agent_chat.rs.md) | [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md) |
| `agentChatNativeForget` | `agent_chat_native_forget` | [`src-tauri/src/environments/agent_chat_history.rs`](../../src-tauri/src/environments/agent_chat_history.rs.md) | [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md) |
| `agentChatReadAttachment` | `agent_chat_read_attachment` | [`src-tauri/src/environments/agent_chat.rs`](../../src-tauri/src/environments/agent_chat.rs.md) | [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md) |
| `agentChatSessionLoad` | `agent_chat_session_load` | [`src-tauri/src/environments/agent_chat_history.rs`](../../src-tauri/src/environments/agent_chat_history.rs.md) | [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md) |
| `agentChatSessionSave` | `agent_chat_session_save` | [`src-tauri/src/environments/agent_chat_history.rs`](../../src-tauri/src/environments/agent_chat_history.rs.md) | [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md) |
| `agentControlReply` | `agent_control_reply` | [`src-tauri/src/app/agent_control.rs`](../../src-tauri/src/app/agent_control.rs.md) | [`src/App.svelte`](../App.svelte.md) |
| `aiKeyClear` | `ai_key_clear` | [`src-tauri/src/environments/ai_keys.rs`](../../src-tauri/src/environments/ai_keys.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `aiKeyList` | `ai_key_list` | [`src-tauri/src/environments/ai_keys.rs`](../../src-tauri/src/environments/ai_keys.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `aiKeyOffer` | `ai_key_offer` | [`src-tauri/src/environments/ai_keys.rs`](../../src-tauri/src/environments/ai_keys.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `aiKeySave` | `ai_key_save` | [`src-tauri/src/environments/ai_keys.rs`](../../src-tauri/src/environments/ai_keys.rs.md) | [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `cachedProgramSettings` | `programs_cached` | [`src-tauri/src/config/programs.rs`](../../src-tauri/src/config/programs.rs.md) | [`src/components/ProgramsSettings.svelte`](../components/ProgramsSettings.svelte.md) |
| `cdToDirectory` | `scripts_cd_directory` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md) |
| `cdToExplorerDir` | `explorer_cd` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md) |
| `cdToProject` | `projects_cd` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `cdToScript` | `scripts_cd` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md) |
| `checkForUpdate` | `update_check` | [`src-tauri/src/updater/commands.rs`](../../src-tauri/src/updater/commands.rs.md) | [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `checkForUpdateOnStartup` | `update_check_on_startup` | [`src-tauri/src/updater/commands.rs`](../../src-tauri/src/updater/commands.rs.md) | [`src/App.svelte`](../App.svelte.md) |
| `checkInstallAction` | `install_check` | [`src-tauri/src/packages/commands.rs`](../../src-tauri/src/packages/commands.rs.md) | [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md), [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `checkPackageUpdatesOnStartup` | `package_updates_check` | [`src-tauri/src/updater/commands.rs`](../../src-tauri/src/updater/commands.rs.md) | [`src/App.svelte`](../App.svelte.md) |
| `checkProjectUpdatesOnStartup` | `projects_updates_check` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/App.svelte`](../App.svelte.md) |
| `chooseProjectsFolder` | `projects_choose_folder` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `clearToolchainCaches` | `toolchain_store_clear_caches` | [`src-tauri/src/config/toolchain_store.rs`](../../src-tauri/src/config/toolchain_store.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `clipEntry` | `explorer_clip` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md) |
| `closeTab` | `tabs_close` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `cmdNotFoundText` | `cmd_not_found_text` | [`src-tauri/src/terminal/cmd_failure.rs`](../../src-tauri/src/terminal/cmd_failure.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `confirmStoreAdopt` | `store_adopt_confirm` | [`src-tauri/src/config/store_adopt.rs`](../../src-tauri/src/config/store_adopt.rs.md) | [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md) |
| `createEntry` | `explorer_create` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md) |
| `createTab` | `tabs_create` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `defaultTerminalStatus` | `windows_default_terminal_status` | [`src-tauri/src/platform/default_terminal.rs`](../../src-tauri/src/platform/default_terminal.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md) |
| `detectImportableProject` | `projects_detect` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/App.svelte`](../App.svelte.md) |
| `disableWindowsSudo` | `windows_sudo_disable` | [`src-tauri/src/platform/windows_integration.rs`](../../src-tauri/src/platform/windows_integration.rs.md) | [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md) |
| `dismissImportableProject` | `projects_dismiss_suggestion` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/App.svelte`](../App.svelte.md) |
| `downloadProjectUpdate` | `projects_updates_download` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/App.svelte`](../App.svelte.md) |
| `downloadRelease` | `projects_download_release` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md) |
| `enableWindowsSudo` | `windows_sudo_enable` | [`src-tauri/src/platform/windows_integration.rs`](../../src-tauri/src/platform/windows_integration.rs.md) | [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md) |
| `exportAgentChat` | `agent_chat_export` | [`src-tauri/src/environments/agent_chat_history.rs`](../../src-tauri/src/environments/agent_chat_history.rs.md) | [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md) |
| `exportProfile` | `profile_export` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `exportSkin` | `skins_export` | [`src-tauri/src/config/skins.rs`](../../src-tauri/src/config/skins.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `exportStoreList` | `store_export` | [`src-tauri/src/config/store_adopt.rs`](../../src-tauri/src/config/store_adopt.rs.md) | [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md) |
| `folderSize` | `explorer_size` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md) |
| `followTab` | `explorer_follow` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md) |
| `forgetImportedProject` | `projects_forget_imported` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `getAppInfo` | `app_info` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `getDesktopIntegration` | `desktop_integration_status` | [`src-tauri/src/platform/desktop_entry.rs`](../../src-tauri/src/platform/desktop_entry.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `getLatestRelease` | `projects_release` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md) |
| `getPathIntegration` | `path_integration_status` | [`src-tauri/src/platform/path_integration.rs`](../../src-tauri/src/platform/path_integration.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md) |
| `getPreferences` | `settings_get` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `getProjectsState` | `projects_state_get` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `getShellAssistStatus` | `shell_assist_status` | [`src-tauri/src/terminal/shell_assist.rs`](../../src-tauri/src/terminal/shell_assist.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `getStoreAdoptCandidates` | `store_adopt_candidates` | [`src-tauri/src/config/store_adopt.rs`](../../src-tauri/src/config/store_adopt.rs.md) | [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md) |
| `getToolchainExternalSizes` | `toolchain_store_external_sizes` | [`src-tauri/src/config/toolchain_store.rs`](../../src-tauri/src/config/toolchain_store.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `getToolchainStore` | `toolchain_store_status` | [`src-tauri/src/config/toolchain_store.rs`](../../src-tauri/src/config/toolchain_store.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md) |
| `getWindowsIntegration` | `windows_integration_status` | [`src-tauri/src/platform/windows_integration.rs`](../../src-tauri/src/platform/windows_integration.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md) |
| `gitDownloadedStatus` | `git_downloaded_status` | [`src-tauri/src/projects/git_local.rs`](../../src-tauri/src/projects/git_local.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `githubAdminAction` | `github_admin_action` | [`src-tauri/src/projects/gh_admin.rs`](../../src-tauri/src/projects/gh_admin.rs.md) | [`src/components/GithubAdmin.svelte`](../components/GithubAdmin.svelte.md) |
| `githubAdminList` | `github_admin_list` | [`src-tauri/src/projects/gh_admin.rs`](../../src-tauri/src/projects/gh_admin.rs.md) | [`src/components/GithubAdmin.svelte`](../components/GithubAdmin.svelte.md) |
| `githubCliChange` | `github_cli_change` | [`src-tauri/src/projects/gh_cli.rs`](../../src-tauri/src/projects/gh_cli.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `githubCliCreate` | `github_cli_create` | [`src-tauri/src/projects/gh_cli.rs`](../../src-tauri/src/projects/gh_cli.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `githubCliDelete` | `github_cli_delete` | [`src-tauri/src/projects/gh_cli.rs`](../../src-tauri/src/projects/gh_cli.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `githubCliRename` | `github_cli_rename` | [`src-tauri/src/projects/gh_cli.rs`](../../src-tauri/src/projects/gh_cli.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `githubCliRepositories` | `github_cli_repositories` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `githubCliStatus` | `github_cli_status` | [`src-tauri/src/projects/gh_cli.rs`](../../src-tauri/src/projects/gh_cli.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `githubCliTerminal` | `github_cli_terminal` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/GithubAdmin.svelte`](../components/GithubAdmin.svelte.md), [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `githubCodeBranchCreate` | `github_code_branch_create` | [`src-tauri/src/projects/gh_code.rs`](../../src-tauri/src/projects/gh_code.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubCodeBranchDelete` | `github_code_branch_delete` | [`src-tauri/src/projects/gh_code.rs`](../../src-tauri/src/projects/gh_code.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubCodeBranches` | `github_code_branches` | [`src-tauri/src/projects/gh_code.rs`](../../src-tauri/src/projects/gh_code.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubCodeCommitFiles` | `github_code_commit_files` | [`src-tauri/src/projects/gh_code.rs`](../../src-tauri/src/projects/gh_code.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubCodeCommits` | `github_code_commits` | [`src-tauri/src/projects/gh_code.rs`](../../src-tauri/src/projects/gh_code.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubCodeCompare` | `github_code_compare` | [`src-tauri/src/projects/gh_code.rs`](../../src-tauri/src/projects/gh_code.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubCodeContents` | `github_code_contents` | [`src-tauri/src/projects/gh_code.rs`](../../src-tauri/src/projects/gh_code.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubCodeTags` | `github_code_tags` | [`src-tauri/src/projects/gh_code.rs`](../../src-tauri/src/projects/gh_code.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubGitTerminal` | `github_git_terminal` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubIssueClose` | `github_issue_close` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubIssueCreate` | `github_issue_create` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubIssues` | `github_issues` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubIssuesByState` | `github_issues_by_state` | [`src-tauri/src/projects/gh_work.rs`](../../src-tauri/src/projects/gh_work.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubItemComment` | `github_item_comment` | [`src-tauri/src/projects/gh_work.rs`](../../src-tauri/src/projects/gh_work.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubItemState` | `github_item_state` | [`src-tauri/src/projects/gh_work.rs`](../../src-tauri/src/projects/gh_work.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubItemView` | `github_item_view` | [`src-tauri/src/projects/gh_work.rs`](../../src-tauri/src/projects/gh_work.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubPullCreate` | `github_pull_create` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubPullMerge` | `github_pull_merge` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubPullReady` | `github_pull_ready` | [`src-tauri/src/projects/gh_work.rs`](../../src-tauri/src/projects/gh_work.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubPullReview` | `github_pull_review` | [`src-tauri/src/projects/gh_work.rs`](../../src-tauri/src/projects/gh_work.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubPulls` | `github_pulls` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubReleaseAssets` | `github_release_assets` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubReleaseCreate` | `github_release_create` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubReleaseDelete` | `github_release_delete` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubReleaseDeleteAsset` | `github_release_delete_asset` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubReleasePublish` | `github_release_publish` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubReleases` | `github_releases` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubReleaseUpload` | `github_release_upload` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubRepoDetails` | `github_repo_details` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubRepoEdit` | `github_repo_edit` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubRunCancel` | `github_run_cancel` | [`src-tauri/src/projects/gh_work.rs`](../../src-tauri/src/projects/gh_work.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubRunLog` | `github_run_log` | [`src-tauri/src/projects/gh_work.rs`](../../src-tauri/src/projects/gh_work.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubRunRerun` | `github_run_rerun` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `githubRuns` | `github_runs` | [`src-tauri/src/projects/gh_manage.rs`](../../src-tauri/src/projects/gh_manage.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `gitLocalBranch` | `git_local_branch` | [`src-tauri/src/projects/git_local.rs`](../../src-tauri/src/projects/git_local.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `gitLocalCommit` | `git_local_commit` | [`src-tauri/src/projects/git_local.rs`](../../src-tauri/src/projects/git_local.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `gitLocalStatus` | `git_local_status` | [`src-tauri/src/projects/git_local.rs`](../../src-tauri/src/projects/git_local.rs.md) | [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md) |
| `importProfile` | `profile_import` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/components/ProfileImport.svelte`](../components/ProfileImport.svelte.md) |
| `importProject` | `projects_import` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `importStoreList` | `store_import` | [`src-tauri/src/config/store_adopt.rs`](../../src-tauri/src/config/store_adopt.rs.md) | [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md) |
| `inspectProfile` | `profile_inspect` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/components/ProfileImport.svelte`](../components/ProfileImport.svelte.md) |
| `installPlugin` | `plugins_install` | [`src-tauri/src/config/plugins.rs`](../../src-tauri/src/config/plugins.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `installSkin` | `skins_install` | [`src-tauri/src/config/skins.rs`](../../src-tauri/src/config/skins.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `installUpdate` | `update_install` | [`src-tauri/src/updater/commands.rs`](../../src-tauri/src/updater/commands.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `listDirectory` | `explorer_list` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md) |
| `listDownloadedProjects` | `projects_downloaded` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `listEnvironments` | `env_list` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `listInstallActions` | `install_list` | [`src-tauri/src/packages/commands.rs`](../../src-tauri/src/packages/commands.rs.md) | — |
| `listLToolsActions` | `ltools_actions_list` | [`src-tauri/src/packages/ltools.rs`](../../src-tauri/src/packages/ltools.rs.md) | [`src/components/CommandPalette.svelte`](../components/CommandPalette.svelte.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md) |
| `listPlugins` | `plugins_list` | [`src-tauri/src/config/plugins.rs`](../../src-tauri/src/config/plugins.rs.md) | — |
| `listProgramSettings` | `programs_list` | [`src-tauri/src/config/programs.rs`](../../src-tauri/src/config/programs.rs.md) | [`src/components/ProgramsSettings.svelte`](../components/ProgramsSettings.svelte.md) |
| `listScripts` | `scripts_list` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md) |
| `listScriptsHere` | `scripts_list_here` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md) |
| `listTabs` | `tabs_list` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `loadInstallCatalog` | `install_catalog` | [`src-tauri/src/packages/commands.rs`](../../src-tauri/src/packages/commands.rs.md) | [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md) |
| `lookupProject` | `projects_lookup` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md) |
| `markTabReady` | `tabs_ready` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `openDefaultAppsSettings` | `windows_default_apps_settings` | [`src-tauri/src/platform/windows_integration.rs`](../../src-tauri/src/platform/windows_integration.rs.md) | [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md) |
| `openDefaultTerminalSettings` | `windows_default_terminal_settings` | [`src-tauri/src/platform/windows_integration.rs`](../../src-tauri/src/platform/windows_integration.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md) |
| `openDirectory` | `explorer_open_directory` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md), [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `openDirectoryWith` | `explorer_open_directory_with` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md) |
| `openEntry` | `explorer_open` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md) |
| `openInGithub` | `projects_open_github` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `openScript` | `scripts_open` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md) |
| `openTerminalLink` | `terminal_open_link` | [`src-tauri/src/terminal/links.rs`](../../src-tauri/src/terminal/links.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `packageUpdateSources` | `package_update_sources` | [`src-tauri/src/updater/commands.rs`](../../src-tauri/src/updater/commands.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `parseInternalCommand` | `internal_command_parse` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `pasteEntry` | `explorer_paste` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md) |
| `pickTarget` | `scripts_pick_target` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | — |
| `pinProject` | `projects_pin` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `pinScript` | `scripts_pin` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md) |
| `printBanner` | `pty_print_banner` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `profileMissingPrograms` | `profile_missing_programs` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/ProfileImport.svelte`](../components/ProfileImport.svelte.md) |
| `profilePending` | `profile_pending` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/ProfileImport.svelte`](../components/ProfileImport.svelte.md) |
| `profilePendingClear` | `profile_pending_clear` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/ProfileImport.svelte`](../components/ProfileImport.svelte.md) |
| `profileStatus` | `profile_status` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/SettingsResetDialog.svelte`](../components/SettingsResetDialog.svelte.md) |
| `readBannerImage` | `banner_image_read` | [`src-tauri/src/terminal/banner_image.rs`](../../src-tauri/src/terminal/banner_image.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `refreshEnvironments` | `env_refresh` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `refreshInstallActions` | `install_refresh` | [`src-tauri/src/packages/commands.rs`](../../src-tauri/src/packages/commands.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md) |
| `regenerableClean` | `regenerable_clean` | [`src-tauri/src/config/regenerable.rs`](../../src-tauri/src/config/regenerable.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `regenerableSizes` | `regenerable_sizes` | [`src-tauri/src/config/regenerable.rs`](../../src-tauri/src/config/regenerable.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `removePlugin` | `plugins_remove` | [`src-tauri/src/config/plugins.rs`](../../src-tauri/src/config/plugins.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `removeSkin` | `skins_remove` | [`src-tauri/src/config/skins.rs`](../../src-tauri/src/config/skins.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `renameEntry` | `explorer_rename` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md) |
| `reportFrontendError` | `log_frontend_error` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/App.svelte`](../App.svelte.md) |
| `requestWindowAttention` | `window_request_attention` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `resetPreferences` | `settings_reset` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `resetWindowsIntegration` | `windows_integration_reset` | [`src-tauri/src/platform/windows_integration.rs`](../../src-tauri/src/platform/windows_integration.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `resize` | `pty_resize` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `restartAsAdmin` | `app_restart_as_admin` | [`src-tauri/src/platform/windows_integration.rs`](../../src-tauri/src/platform/windows_integration.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `restartUnelevated` | `app_restart_unelevated` | [`src-tauri/src/platform/windows_integration.rs`](../../src-tauri/src/platform/windows_integration.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `revealWindow` | `frontend_reveal` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `runInstallAction` | `install_run` | [`src-tauri/src/packages/commands.rs`](../../src-tauri/src/packages/commands.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md), [`src/components/MissingToolDialog.svelte`](../components/MissingToolDialog.svelte.md), [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md), [`src/lib/install-queue.svelte.ts`](install-queue.svelte.ts.md) |
| `runLToolsAction` | `ltools_action_run` | [`src-tauri/src/packages/ltools.rs`](../../src-tauri/src/packages/ltools.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md) |
| `runProject` | `projects_run` | [`src-tauri/src/projects/commands.rs`](../../src-tauri/src/projects/commands.rs.md) | [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md) |
| `runScript` | `scripts_run` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md) |
| `runStoreAdopt` | `store_adopt_run` | [`src-tauri/src/config/store_adopt.rs`](../../src-tauri/src/config/store_adopt.rs.md) | [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md) |
| `savePreferences` | `settings_save` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `saveProfileNow` | `profile_save_now` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/App.svelte`](../App.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/SettingsResetDialog.svelte`](../components/SettingsResetDialog.svelte.md) |
| `saveSkin` | `skins_save` | [`src-tauri/src/config/skins.rs`](../../src-tauri/src/config/skins.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `saveTerminalOutput` | `terminal_save_output` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `sendInput` | `pty_input` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md) |
| `setDefaultTerminal` | `windows_default_terminal_set` | [`src-tauri/src/platform/default_terminal.rs`](../../src-tauri/src/platform/default_terminal.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md) |
| `setDefaultTerminalAdmin` | `windows_default_terminal_set_admin` | [`src-tauri/src/platform/default_terminal.rs`](../../src-tauri/src/platform/default_terminal.rs.md) | [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md) |
| `setDesktopIntegration` | `desktop_integration_set` | [`src-tauri/src/platform/desktop_entry.rs`](../../src-tauri/src/platform/desktop_entry.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `setPathIntegration` | `path_integration_set` | [`src-tauri/src/platform/path_integration.rs`](../../src-tauri/src/platform/path_integration.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `setPluginEnabled` | `plugins_set_enabled` | [`src-tauri/src/config/plugins.rs`](../../src-tauri/src/config/plugins.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `setProgramSetting` | `programs_set` | [`src-tauri/src/config/programs.rs`](../../src-tauri/src/config/programs.rs.md) | [`src/components/ProgramsSettings.svelte`](../components/ProgramsSettings.svelte.md) |
| `setRunAsAdminFlag` | `windows_run_as_admin_set` | [`src-tauri/src/platform/windows_integration.rs`](../../src-tauri/src/platform/windows_integration.rs.md) | [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md) |
| `setWindowsIntegrationItem` | `windows_integration_item_set` | [`src-tauri/src/platform/windows_integration.rs`](../../src-tauri/src/platform/windows_integration.rs.md) | [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md) |
| `switchEnvironment` | `env_switch` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/lib/appState.svelte.ts`](appState.svelte.ts.md) |
| `systemDriveFreeBytes` | `system_drive_free_bytes` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/lib/low-disk.ts`](low-disk.ts.md) |
| `trashEntry` | `explorer_trash` | [`src-tauri/src/app/panel_commands.rs`](../../src-tauri/src/app/panel_commands.rs.md) | [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md) |
| `undoProgramSetting` | `programs_undo` | [`src-tauri/src/config/programs.rs`](../../src-tauri/src/config/programs.rs.md) | [`src/components/ProgramsSettings.svelte`](../components/ProgramsSettings.svelte.md) |
| `undoStoreAdopt` | `store_adopt_undo` | [`src-tauri/src/config/store_adopt.rs`](../../src-tauri/src/config/store_adopt.rs.md) | [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md) |
| `updateProfile` | `profile_update` | [`src-tauri/src/app/commands.rs`](../../src-tauri/src/app/commands.rs.md) | [`src/App.svelte`](../App.svelte.md) |
| `windowsChoicesApply` | `windows_choices_apply` | [`src-tauri/src/platform/first_run.rs`](../../src-tauri/src/platform/first_run.rs.md) | [`src/components/FirstSteps.svelte`](../components/FirstSteps.svelte.md) |
| `windowsSudoStatus` | `windows_sudo_status` | [`src-tauri/src/platform/windows_integration.rs`](../../src-tauri/src/platform/windows_integration.rs.md) | [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md) |
| `wslVirtualizationCheck` | `wsl_virtualization_check` | [`src-tauri/src/environments/wsl.rs`](../../src-tauri/src/environments/wsl.rs.md) | [`src/App.svelte`](../App.svelte.md) |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `recordPerformance` | constante | Registra una métrica sin volver a instrumentar la propia llamada de log. |
| `pendingIpcCalls` | función | — |
| `setMessageLanguage` | función | El idioma de los mensajes que redacta Rust. Hay español e inglés: los demás idiomas leen el inglés, como en Entorno y dependencias. |
| `shownMessage` | constante | Un texto de la app en un campo que también trae contenido de otros (el título y el estado de las filas de GitHub): lo pide quien sabe que es nuestro. |
| `listTabs` | constante | — |
| `createTab` | constante | — |
| `closeTab` | constante | — |
| `activateTab` | constante | — |
| `markTabReady` | constante | Avisa al backend de que ya existe un xterm para esta pestaña, para que entregue la salida que el pty produjo antes de que estuviera listo. |
| `markFrontendReady` | constante | Devuelve false mientras la PTY de esta pestaña aún está arrancando. |
| `revealWindow` | constante | Hace visible la ventana si la carga inicial falla antes de montar un xterm. |
| `setWindowMaximized` | función | Aplica el tamaño inicial elegido en Ajustes sin cambiar la decoración nativa. |
| `setWindowDecorations` | función | Oculta o restaura el marco nativo de la ventana para el modo terminal limpio. |
| `sendInput` | función | — |
| `invalidateInput` | función | Invalida entrada pendiente al reemplazar o cerrar una sesión PTY. |
| `parseInternalCommand` | constante | — |
| `profileStatus` | constante | La carpeta de los perfiles portables y lo que hay en ella (17-11): la misma para la sugerencia, exportar, importar, restablecer y el desinstalador. |
| `saveProfileNow` | constante | Guarda un perfil en su carpeta, sin diálogo (`<App>-Perfil-<fecha>`). |
| `updateProfile` | constante | Guarda los ajustes actuales en un perfil que ya existe en su carpeta (21-11). |
| `exportProfile` | función | — |
| `pickProfile` | función | Elige un perfil para importarlo (el diálogo abre en su carpeta). |
| `inspectProfile` | constante | Qué trae un perfil, sin restaurar nada (20-12). |
| `importProfile` | constante | Restaura las partes elegidas de un perfil (todas las que trae si no se dicen). |
| `profilePending` | constante | Los programas de un perfil importado por su script (`--import-profile`), pendientes de ofrecer: `[ruta del perfil, programas]`, o null. |
| `profilePendingClear` | constante | Olvida los programas pendientes (al cerrar su lista). |
| `profileMissingPrograms` | constante | Qué falta aquí de los programas de un perfil (otra vez, tras la comprobación de Dependencias). |
| `saveTerminalOutput` | constante | Devuelve la ruta elegida, o null si se cancela el diálogo. La ruta la decide el backend con el diálogo nativo: por IPC solo viaja el texto. |
| `systemDriveFreeBytes` | constante | — |
| `requestWindowAttention` | constante | Hace parpadear la ventana en la barra de tareas si no tiene el foco. |
| `listPlugins` | constante | — |
| `setPluginEnabled` | constante | — |
| `installPlugin` | función | — |
| `removePlugin` | constante | — |
| `installSkin` | función | Instala el archivo elegido y devuelve su id con la lista nueva, o null si se cancela. |
| `saveSkin` | constante | Guarda el tema del editor; `replace`, si ya estaba guardado. |
| `removeSkin` | constante | — |
| `exportSkin` | constante | — |
| `getWindowsIntegration` | constante | — |
| `resetWindowsIntegration` | constante | Los menús, las extensiones y la terminal predeterminada, como de fábrica. |
| `getDesktopIntegration` | constante | «Abrir con LTerminal» en el gestor de archivos de Linux (17-11). |
| `setDesktopIntegration` | constante | — |
| `pickBannerImage` | función | Elige una imagen para el banner; `null` si se cancela. |
| `readBannerImage` | constante | Imagen propia del banner como URL `data:` (validada por el backend). |
| `setRunAsAdminFlag` | constante | Pone o quita la marca de compatibilidad RUNASADMIN de este ejecutable. |
| `setWindowsIntegrationItem` | constante | Un elemento de la integración con Windows (11-12): `menus`, `any-file`, `admin-menu`, `search` o `assoc.<ext>.<run\|open\|default>`. Lo mismo que `wterminal integration set`. |
| `openDefaultTerminalSettings` | constante | Abre el ajuste de Windows de la terminal predeterminada. |
| `openDefaultAppsSettings` | constante | Abre la página de WTerminal en Aplicaciones predeterminadas de Windows: ahí se elige para cada extensión. |
| `defaultTerminalStatus` | constante | WTerminal como terminal predeterminada de Windows (15-12): el estado. |
| `setDefaultTerminal` | constante | Lo enciende o apaga para este usuario (vuelve lo que había). |
| `setDefaultTerminalAdmin` | constante | También las consolas de administrador (HKLM): pide el UAC sin elevar. |
| `windowsSudoStatus` | constante | El sudo de Windows: si existe y en qué modo está (13-12). |
| `enableWindowsSudo` | constante | Lo activa «en línea» (`sudo config --enable normal`); pide el UAC. |
| `disableWindowsSudo` | constante | Lo desactiva (`sudo config --enable disable`); pide el UAC. |
| `restartAsAdmin` | constante | Relanza WTerminal como administrador (UAC) y cierra esta copia. |
| `restartUnelevated` | constante | Relanza WTerminal sin permisos de administrador (token del Explorador) y cierra esta copia. |
| `getPathIntegration` | constante | — |
| `setPathIntegration` | constante | — |
| `getToolchainStore` | constante | Carpeta propia de cachés de lenguajes y el espacio que ocupan. |
| `getToolchainExternalSizes` | constante | Espacio de ubicaciones conocidas fuera de la carpeta propia. Puede tardar decenas de segundos la primera vez; el backend lo reutiliza unos minutos y `refresh` fuerza otra medición. |
| `getShellAssistStatus` | constante | Qué herramienta da sugerencias y colores a cada shell y si está instalada. `refresh` hace el inventario detallado de WSL (segundos); sin él solo se usa lo que ya esté en caché. |
| `openTerminalLink` | constante | Abre un enlace pulsado con Ctrl+clic en la salida de la terminal. El backend vuelve a validarlo (solo http, https y file) y decide qué hacer: navegador, carpeta o mostrar el archivo en su carpeta. |
| `wslVirtualizationCheck` | constante | Al abrir una pestaña de WSL: ¿algo impide virtualizar? (21-12). |
| `aiKeyOffer` | constante | — |
| `aiKeySave` | constante | Guarda la clave cifrada para este usuario (DPAPI). `invokeLogged` no registra los argumentos: la clave no llega al log. |
| `aiKeyClear` | constante | Borra la clave guardada de esa IA. |
| `aiKeyList` | constante | Las variables con clave de IA guardada (nunca las claves), para Ajustes. |
| `cmdNotFoundText` | constante | — |
| `agentChatAgents` | constante | Los agentes instalados a los que se puede preguntar desde el chat. |
| `agentChatAsk` | constante | Lanza una pregunta; la respuesta llega con `onAgentChatData` y `onAgentChatDone`. La pregunta va por la entrada estándar de la CLI. |
| `agentChatHistoryPin` | constante | Fija o desfija un chat del historial; `help`: el chat de ayuda (24-11). |
| `agentChatNativeForget` | constante | Borra la sesión propia de Claude Code o Codex de un chat (24-11). |
| `exportAgentChat` | función | Exporta un chat a Markdown donde elija el usuario (24-11). |
| `agentChatReadAttachment` | constante | Lee un archivo de texto para adjuntarlo a una pregunta (con tope). |
| `pickChatAttachments` | función | Elegir archivos para adjuntar al chat (rutas absolutas). |
| `agentChatFailureHelp` | constante | Qué ofrecer tras un fallo: meter la clave, abrir la pestaña del agente o avisar de que a su Python le falta el módulo. |
| `agentChatModels` | constante | El modelo de fábrica del agente (de su configuración) y los que se pueden elegir. Nunca pregunta nada a la IA. |
| `agentChatHistoryList` | constante | Historial de los chats (23-11): un archivo por conversación en la carpeta de datos de la app, y la sesión con los chats abiertos. |
| `agentChatHistoryLoad` | constante | — |
| `agentChatHistorySave` | constante | — |
| `agentChatHistoryDelete` | constante | — |
| `agentChatHistoryClear` | constante | — |
| `agentChatSessionLoad` | constante | — |
| `agentChatSessionSave` | constante | — |
| `agentChatCancel` | constante | Corta una pregunta en curso. |
| `onAgentChatData` | constante | — |
| `onAgentChatDone` | constante | — |
| `onAgentChatStatus` | constante | Mientras llega una respuesta: un reintento por saturación (`retry`) o el modelo que dice estar usando la CLI (`model`, p. ej. Codex). |
| `RegenerableKind` | tipo | Lo que se puede volver a generar, por partes, y cuánto ocupa (24-11). |
| `regenerableSizes` | constante | — |
| `regenerableClean` | constante | Limpia las partes elegidas; devuelve los bytes liberados. |
| `clearToolchainCaches` | constante | Vacía solo las cachés propias; devuelve los bytes liberados. |
| `getStoreAdoptCandidates` | constante | «Traer lo ya instalado»: lo que se puede traer a la carpeta propia, con su espacio y su estado (también el progreso de las copias en marcha). Mide carpetas grandes: la primera vez puede tardar. |
| `runStoreAdopt` | constante | Copia y cambia en segundo plano; el progreso se lee con la lista. |
| `confirmStoreAdopt` | constante | Borra el original de algo ya traído (sin vuelta atrás). |
| `undoStoreAdopt` | constante | Lo deja como estaba antes de traerlo (solo antes de confirmar). |
| `exportStoreList` | función | Guarda la configuración de la carpeta propia y la lista de lo instalado del catálogo en un archivo para llevarlo a otro equipo. |
| `importStoreList` | función | Lee una lista exportada: aplica su configuración y dice qué falta instalar. |
| `resize` | constante | `exact`: la PTY toma justo esas columnas, sin la reserva mínima de las shells; lo usan los programas a pantalla completa (`full-screen-app.ts`). |
| `printBanner` | constante | — |
| `listEnvironments` | constante | — |
| `refreshEnvironments` | constante | — |
| `switchEnvironment` | constante | — |
| `listScripts` | constante | — |
| `listScriptsHere` | constante | La carpeta de la pestaña, no la biblioteca. `depth` es cuántos niveles se bajan; el backend devuelve sus topes y por qué paró si se quedó corto. |
| `pickTarget` | constante | Diálogo del sistema para elegir un archivo o una carpeta. |
| `openScript` | constante | — |
| `cdToScript` | constante | — |
| `cdToDirectory` | constante | Cambia la terminal activa a la carpeta que el panel está mostrando. |
| `pinScript` | constante | Ancla o desancla un archivo y devuelve únicamente la colección actualizada de favoritos. Así no se reemplaza accidentalmente la vista Ruta actual. |
| `runScript` | constante | Lanza el script en la terminal. Si la pestaña activa no habla la familia que necesita (PowerShell para .ps1, cmd para .bat), el backend busca o abre una que sí, y lo dice en `tabId`. |
| `listDirectory` | constante | — |
| `followTab` | constante | Vuelve a la carpeta donde está la shell de la pestaña. |
| `createEntry` | constante | — |
| `openEntry` | constante | — |
| `renameEntry` | constante | — |
| `folderSize` | constante | Lo que ocupa una carpeta de la vista; `null` si ya no está o no es carpeta. `truncated`: se paró en el tope (15 s o 300 000 entradas) y es un mínimo. |
| `clipEntry` | constante | Copiar o cortar. Lo recuerda el backend, no el frontend, para que la ruta de origen sea siempre una que se validó contra la carpeta abierta. |
| `pasteEntry` | constante | — |
| `trashEntry` | constante | A la papelera del sistema, no un borrado definitivo. |
| `cdToExplorerDir` | constante | — |
| `openDirectory` | constante | Abre una carpeta en el gestor de archivos del sistema. Si no hay ninguno, devuelve con qué se puede abrir o instalar. |
| `openDirectoryWith` | constante | La elección vuelve con el identificador de la tabla de gestores, nunca con una ruta a un ejecutable. |
| `getProjectsState` | constante | — |
| `listDownloadedProjects` | constante | Los repositorios ya clonados en la carpeta de proyectos, lo más reciente primero. No consulta a GitHub: funciona sin red. |
| `cdToProject` | constante | Lleva la terminal a la carpeta de un repositorio clonado. |
| `lookupProject` | constante | Acepta un login, `owner/repo` o una URL de github.com. |
| `getLatestRelease` | constante | — |
| `downloadRelease` | constante | Descarga el adjunto y, si es un comprimido, escribe el comando para desempaquetarlo en la terminal: se ve qué se ejecuta sobre el disco. |
| `pinProject` | constante | — |
| `chooseProjectsFolder` | constante | — |
| `pickRepositoryFolder` | función | Elige la carpeta de un repositorio ya clonado; `null` si se cancela. |
| `githubItemView` | constante | «Mi GitHub» → PR, issues y Actions en detalle (gh_work.rs). |
| `githubItemComment` | constante | — |
| `githubItemState` | constante | — |
| `githubPullReady` | constante | — |
| `githubPullReview` | constante | — |
| `githubIssuesByState` | constante | — |
| `githubRunLog` | constante | — |
| `githubRunCancel` | constante | — |
| `githubCodeBranches` | constante | «Mi GitHub» → Código: solo repositorios de la cuenta (gh_code.rs). |
| `githubCodeTags` | constante | — |
| `githubCodeCommits` | constante | — |
| `githubCodeCommitFiles` | constante | — |
| `githubCodeCompare` | constante | — |
| `githubCodeContents` | constante | — |
| `githubCodeBranchCreate` | constante | — |
| `githubCodeBranchDelete` | constante | — |
| `importProject` | constante | Enlaza un repositorio que ya está en el disco (no lo copia ni lo mueve). |
| `forgetImportedProject` | constante | Quita un repositorio importado de Descargados sin tocar el disco. |
| `detectImportableProject` | constante | Repositorio de GitHub desconocido que contiene esa carpeta, o `null`. |
| `dismissImportableProject` | constante | No volver a sugerir importar esa carpeta. |
| `openInGithub` | constante | Devuelve el mensaje de error, o una cadena vacía si se abrió bien. |
| `runProject` | constante | Escribe `git clone` o `git pull` en la terminal, según lo que haya ya en la carpeta de proyectos. |
| `githubCliStatus` | constante | «Mi GitHub»: cuenta y repositorios a través de GitHub CLI (`gh`). |
| `githubCliRepositories` | constante | — |
| `githubAdminList` | constante | Listas de «Gestionar…» que van por `gh_admin.rs` (Actions, configuración, seguridad, comunidad y cuenta). `branch` solo para la protección de ramas. |
| `githubAdminAction` | constante | Un cambio de esas áreas. El valor de un secreto viaja al backend y de ahí a la entrada estándar de `gh secret set`; nunca se registra. |
| `githubCliTerminal` | constante | — |
| `githubCliCreate` | constante | — |
| `githubCliChange` | constante | — |
| `githubCliRename` | constante | — |
| `githubCliDelete` | constante | — |
| `githubRepoDetails` | constante | «Mi GitHub» ampliado: gestión de un repositorio de la cuenta con `gh` y git en su copia local. El backend solo actúa sobre repositorios del listado. |
| `githubRepoEdit` | constante | — |
| `githubReleases` | constante | — |
| `githubReleaseAssets` | constante | — |
| `githubReleaseCreate` | constante | — |
| `githubReleaseUpload` | constante | — |
| `githubReleasePublish` | constante | — |
| `githubReleaseDelete` | constante | — |
| `githubReleaseDeleteAsset` | constante | — |
| `githubPulls` | constante | — |
| `githubPullCreate` | constante | — |
| `githubPullMerge` | constante | — |
| `githubIssues` | constante | — |
| `githubIssueCreate` | constante | — |
| `githubIssueClose` | constante | — |
| `githubRuns` | constante | — |
| `githubRunRerun` | constante | — |
| `gitLocalStatus` | constante | — |
| `gitDownloadedStatus` | constante | Lo mismo para cualquier repositorio de Descargados, también los importados. |
| `gitLocalCommit` | constante | — |
| `gitLocalBranch` | constante | — |
| `githubGitTerminal` | constante | Push, pull o publicar la rama actual: en una pestaña nueva y visible. |
| `pickReleaseFiles` | función | Archivos para adjuntar a una release (rutas absolutas). |
| `listInstallActions` | constante | Compatibilidad con el puente antiguo; el panel usa `loadInstallCatalog`. |
| `loadInstallCatalog` | constante | Construye solo la estructura del panel; no ejecuta detecciones. |
| `installDetectionStage` | constante | Fase de la detección completa en curso (clave de traducción) o `null`. Se consulta cada segundo mientras se espera: sin métricas para no llenar el log. |
| `checkInstallAction` | constante | Comprueba una herramienta concreta cuando el usuario la abre. |
| `refreshInstallActions` | constante | Vuelve a detectar todo (WSL, daemon de Docker, adb y binarios del PATH) de forma explícita y devuelve la lista al día. |
| `runInstallAction` | constante | Escribe la acción en la terminal. No la ejecuta por detrás: el comando se ve entero en la pestaña, y el usuario puede cancelarlo con Ctrl+C. |
| `ADMIN_NEEDED_EVENT` | constante | Evento de ventana: una acción necesita administrador (`InstallRunResult.needsAdmin`). |
| `INSTALL_STARTED_EVENT` | constante | Evento de ventana: se escribió una acción de instalación en una pestaña. |
| `INSTALL_FINISHED_EVENT` | constante | Evento de ventana: terminó en su pestaña una acción lanzada desde la app (`detail: { tabId, actionId }`), se vuelva a detectar o no (20-12). La usa la cola de «Instalar todos» de un perfil para lanzar la siguiente. |
| `INSTALL_REDETECTED_EVENT` | constante | Evento de ventana: terminó una instalación y se volvió a detectar. |
| `listLToolsActions` | constante | Lee el catálogo ltools-actions-v1 del CLI instalado, sin instalar ni ejecutar nada. Si no existe, devuelve `available: false`. |
| `runLToolsAction` | constante | Revalida el catálogo y escribe la acción elegida en una shell visible. |
| `checkForUpdate` | constante | Consulta la última release del repositorio de la app y la compara con la versión que está corriendo. Un fallo de red no es un error: vuelve con el motivo dentro y sin ofrecer nada. |
| `checkForUpdateOnStartup` | constante | Comprobación automática tras montar la interfaz; las copias de desarrollo vuelven de inmediato y no consultan la red. |
| `checkProjectUpdatesOnStartup` | constante | Releases nuevas de los proyectos descargados y commits nuevos de los clonados, sin descargar nada (21-12). |
| `downloadProjectUpdate` | constante | Baja los adjuntos emparejados de la release nueva de un proyecto vigilado. |
| `checkPackageUpdatesOnStartup` | constante | Busca actualizaciones de programas en todos los orígenes, sin instalarlas. |
| `packageUpdateSources` | constante | Los orígenes de programas de este equipo (sin preguntarles nada), para elegir en Ajustes de cuáles avisa el aviso de actualizaciones (23-12). |
| `installUpdate` | constante | Descarga la versión nueva DONDE la app está instalada, la aplica y reinicia. Si va bien no devuelve nada: el proceso muere durante la llamada. |
| `onUpdateProgress` | constante | — |
| `getPreferences` | constante | — |
| `savePreferences` | constante | — |
| `resetPreferences` | constante | Devuelve a fábrica esas preferencias, o todas sin `keys`. |
| `getAppInfo` | constante | — |
| `reportFrontendError` | constante | — |
| `writeClipboard` | función | ---- Sistema ---- El portapapeles y "abrir con el sistema" los daba el proceso principal de Electron; aquí los dan plugins de Tauri, que ya validan y piden permiso. |
| `readClipboard` | función | — |
| `openInSystem` | constante | — |
| `onData` | constante | — |
| `onCommandResize` | constante | Un panel ha ampliado la ConPTY antes de escribir un comando largo. |
| `onCommandWritten` | constante | Un panel escribió una orden en la pestaña (`command` es la de verdad, sin el marco): la pestaña la apunta aunque no vea su Intro. |
| `onExit` | constante | — |
| `onClear` | constante | La shell acaba de ejecutar clear/cls: hay que vaciar de verdad la pestaña (pantalla + historial), algo que las secuencias que emite ConPTY no consiguen por sí solas. |
| `onTabClosed` | constante | Confirma que una pestaña se cerró de verdad en el backend, con el id de la que debería pasar a estar activa. |
| `onEnvironmentChanged` | constante | El entorno de una pestaña ha cambiado de verdad, con la etiqueta real que devuelve el backend. |
| `onAgentControl` | constante | Una IA pide algo con `wterminal --ctl` (14-11). |
| `onExternalOpen` | constante | Otro programa abrió una pestaña por la tubería de control (11-12). |
| `windowsChoicesApply` | constante | Lo marcado en la guía del primer arranque de una copia sin instalar. |
| `agentControlReply` | constante | — |
| `onEnvironmentsUpdated` | constante | — |
| `onCommandNotFound` | constante | La shell activa respondió "comando no encontrado" para una herramienta conocida (docker, git, node, python...). |
| `onCurrentDirectoryChanged` | constante | La shell ha cambiado de carpeta; el explorador puede volver a seguir la pestaña activa sin tener que esperar a que el usuario pulse «Seguir». |
| `onSemanticZone` | constante | Metadatos OSC 133. La salida visible no se altera; el consumidor puede usarlos para seleccionar prompts y bloques de salida cuando la shell los emite. |
| `listProgramSettings` | constante | Ajustes de los programas de la terminal: cmd, PowerShell y Git (22-11). |
| `cachedProgramSettings` | constante | Lo último leído, al momento (caché en disco). |
| `setProgramSetting` | constante | — |
| `undoProgramSetting` | constante | — |

## Eventos

- `agent-chat-data` (escucha, de Rust)
- `agent-chat-done` (escucha, de Rust)
- `agent-chat-status` (escucha, de Rust)
- `agent-control` (escucha, de Rust)
- `command-not-found` (escucha, de Rust)
- `env-changed` (escucha, de Rust)
- `envs-updated` (escucha, de Rust)
- `external-open` (escucha, de Rust)
- `pty-clear` (escucha, de Rust)
- `pty-command-resize` (escucha, de Rust)
- `pty-command-written` (escucha, de Rust)
- `pty-data` (escucha, de Rust)
- `pty-exit` (escucha, de Rust)
- `tab-closed` (escucha, de Rust)
- `terminal-cwd-changed` (escucha, de Rust)
- `terminal-semantic-zone` (escucha, de Rust)
- `update-progress` (escucha, de Rust)

## Relaciones

**Usa:** [`src/lib/agent-chat-history.ts`](agent-chat-history.ts.md), [`src/lib/localization.ts`](localization.ts.md), [`src/lib/types.ts`](types.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md), [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md), [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md), [`src/components/CommandPalette.svelte`](../components/CommandPalette.svelte.md), [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md), [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md), [`src/components/FirstSteps.svelte`](../components/FirstSteps.svelte.md), [`src/components/GithubAdmin.svelte`](../components/GithubAdmin.svelte.md), [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md), [`src/components/MissingToolDialog.svelte`](../components/MissingToolDialog.svelte.md), [`src/components/ProfileImport.svelte`](../components/ProfileImport.svelte.md), [`src/components/ProgramsSettings.svelte`](../components/ProgramsSettings.svelte.md), [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/SettingsResetDialog.svelte`](../components/SettingsResetDialog.svelte.md), [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md), [`src/lib/appState.svelte.ts`](appState.svelte.ts.md), [`src/lib/install-queue.svelte.ts`](install-queue.svelte.ts.md), [`src/lib/low-disk.ts`](low-disk.ts.md), [`src/lib/performance.ts`](performance.ts.md)
