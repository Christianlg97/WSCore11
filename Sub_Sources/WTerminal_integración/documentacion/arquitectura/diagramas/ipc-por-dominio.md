# WTerminal · IPC por dominio

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## IPC por dominio

Los 195 comandos que registra `lib.rs` › `generate_handler!`, agrupados por el
archivo que los atiende, y los eventos que el backend emite de vuelta. La lista
completa, con lo que hace cada uno, está en la
[referencia de los comandos](../contrato-ipc/referencia-de-los-comandos/README.md).

```mermaid
---
config:
  flowchart:
    subGraphTitleMargin:
      top: 6
      bottom: 26
    wrappingWidth: 340
---
flowchart TB
  classDef ui fill:#dbeafe,stroke:#1d4ed8,color:#0b1f4d
  classDef ipc fill:#ede9fe,stroke:#6d28d9,color:#2e1065
  classDef rust fill:#ffedd5,stroke:#c2410c,color:#431407
  classDef evt fill:#fae8ff,stroke:#a21caf,color:#3b0764

  subgraph FRONT["src/ · Svelte 5"]
    direction LR
    COMP["Componentes y paneles<br/>TerminalPane · SettingsPanel · DependenciesPanel<br/>ProjectsPanel · ScriptsPanel · ExplorerPanel · AgentChat"]:::ui
    API["lib/api.ts<br/>tauriInvoke · invokeLogged (mide y registra)<br/>listen&lt;T&gt;(evento) → callback"]:::ui
    COMP --> API
  end

  INV{{"invoke(comando, args JSON) → Result&lt;T, String&gt;<br/>195 comandos registrados en lib.rs › generate_handler!"}}:::ipc
  API ==> INV

  subgraph BACK["src-tauri/src/ · Rust"]
    direction TB
    subgraph G1["app/commands.rs"]
      direction LR
      T1["Pestañas y PTY<br/>tabs_list · tabs_create · tabs_close · tabs_activate<br/>tabs_ready · frontend_ready · frontend_reveal<br/>pty_input · pty_resize · pty_print_banner · internal_command_parse"]:::rust
      T2["Entornos<br/>env_list · env_refresh · env_switch"]:::rust
      T3["Ajustes y perfil portable<br/>settings_get · settings_save · settings_reset<br/>profile_export · profile_import · profile_status · profile_save_now<br/>profile_update · profile_inspect · profile_missing_programs<br/>profile_pending · profile_pending_clear"]:::rust
      T4["App y registro<br/>app_info · log_frontend_error · log_frontend_performance"]:::rust
    end
    subgraph G2["terminal/"]
      direction LR
      T5["shell_assist.rs › shell_assist_status<br/>links.rs › terminal_open_link<br/>banner_image.rs › banner_image_read<br/>cmd_failure.rs › cmd_not_found_text"]:::rust
    end
    subgraph G3["packages/"]
      direction LR
      P1["commands.rs<br/>install_list · install_catalog · install_check<br/>install_detection_stage · install_refresh · install_run"]:::rust
      P2["ltools.rs<br/>ltools_actions_list · ltools_action_run"]:::rust
    end
    subgraph G4["config/"]
      direction LR
      C1["toolchain_store.rs<br/>toolchain_store_status · toolchain_store_external_sizes<br/>toolchain_store_clear_caches"]:::rust
      C2["store_adopt.rs<br/>store_adopt_candidates · store_adopt_run<br/>store_adopt_confirm · store_adopt_undo<br/>store_export · store_import"]:::rust
      C3["programs.rs › programs_cached · programs_list · programs_set · programs_undo<br/>plugins.rs › plugins_list · plugins_set_enabled · plugins_install · plugins_remove<br/>skins.rs › skins_install · skins_save · skins_remove · skins_export<br/>regenerable.rs › regenerable_sizes · regenerable_clean"]:::rust
    end
    subgraph G5["app/panel_commands.rs"]
      direction LR
      S1["Scripts<br/>scripts_list · scripts_list_here · scripts_pick_target<br/>scripts_open · scripts_cd · scripts_cd_directory<br/>scripts_run · scripts_pin"]:::rust
      S2["Explorador<br/>explorer_list · explorer_size · explorer_follow<br/>explorer_create · explorer_open · explorer_rename<br/>explorer_clip · explorer_paste · explorer_trash · explorer_cd<br/>explorer_open_directory · explorer_open_directory_with"]:::rust
      S3["Varios<br/>terminal_save_output · system_drive_free_bytes<br/>window_request_attention"]:::rust
    end
    subgraph G6["projects/"]
      direction LR
      J1["commands.rs<br/>projects_state_get · projects_downloaded · projects_cd<br/>projects_lookup · projects_release · projects_download_release<br/>projects_pin · projects_choose_folder · projects_open_github<br/>projects_run · projects_import · projects_forget_imported<br/>projects_detect · projects_dismiss_suggestion<br/>projects_updates_check · projects_updates_download<br/>github_cli_repositories · github_cli_terminal · github_git_terminal"]:::rust
      J2["gh_manage.rs<br/>github_repo_details · github_repo_edit<br/>github_releases · github_release_assets · github_release_create<br/>github_release_upload · github_release_publish<br/>github_release_delete · github_release_delete_asset<br/>github_pulls · github_pull_create · github_pull_merge<br/>github_issues · github_issue_create · github_issue_close<br/>github_runs · github_run_rerun"]:::rust
      J3["gh_code.rs<br/>github_code_branches · github_code_tags<br/>github_code_commits · github_code_commit_files<br/>github_code_compare · github_code_contents<br/>github_code_branch_create · github_code_branch_delete"]:::rust
      J4["gh_work.rs<br/>github_item_view · github_item_comment · github_item_state<br/>github_pull_ready · github_pull_review · github_issues_by_state<br/>github_run_log · github_run_cancel"]:::rust
      J5["git_local.rs › git_local_status · git_downloaded_status · git_local_commit · git_local_branch<br/>gh_cli.rs › github_cli_status · github_cli_create · github_cli_change · github_cli_rename · github_cli_delete<br/>gh_admin.rs › github_admin_list · github_admin_action"]:::rust
    end
    subgraph G7["IA"]
      direction LR
      A1["agent_chat.rs<br/>agent_chat_agents · agent_chat_ask · agent_chat_cancel<br/>agent_chat_read_attachment · agent_chat_failure_help<br/>agent_chat_models"]:::rust
      A2["agent_chat_history.rs<br/>agent_chat_history_list · agent_chat_history_load<br/>agent_chat_history_save · agent_chat_history_delete<br/>agent_chat_history_clear · agent_chat_history_pin<br/>agent_chat_native_forget · agent_chat_export<br/>agent_chat_session_load · agent_chat_session_save"]:::rust
      A3["ai_keys.rs › ai_key_offer · ai_key_save · ai_key_clear · ai_key_list<br/>agent_control.rs › agent_control_reply"]:::rust
    end
    subgraph G8["platform/"]
      direction LR
      W1["windows_integration.rs<br/>windows_integration_status · windows_integration_reset<br/>windows_integration_item_set · windows_run_as_admin_set<br/>app_restart_as_admin · app_restart_unelevated<br/>windows_default_terminal_settings · windows_default_apps_settings<br/>windows_sudo_status · windows_sudo_enable · windows_sudo_disable"]:::rust
      W2["default_terminal.rs › windows_default_terminal_status<br/>windows_default_terminal_set · windows_default_terminal_set_admin<br/>path_integration.rs › path_integration_status · path_integration_set<br/>desktop_entry.rs › desktop_integration_status · desktop_integration_set"]:::rust
    end
    subgraph G9["updater/"]
      direction LR
      U1["update_check · update_check_on_startup<br/>update_install · package_updates_check<br/>package_update_sources"]:::rust
    end
  end

  INV ==> BACK
  G1 ~~~ G4 ~~~ G7
  G2 ~~~ G5 ~~~ G8
  G3 ~~~ G6 ~~~ G9

  subgraph EV["Eventos: emit → listen"]
    direction LR
    E1["terminal/tabs.rs<br/>pty-data {tabId, data} · pty-exit {tabId, code}<br/>pty-clear {tabId} · tab-closed {tabId, activeTabId}<br/>pty-command-resize · pty-command-written {tabId, command}<br/>command-not-found · terminal-cwd-changed {tabId, cwd}<br/>terminal-semantic-zone"]:::evt
    E2["envs-updated (inventario)<br/>app/state.rs · packages/commands.rs · terminal/tabs.rs<br/>env-changed<br/>app/commands.rs · app/external_open.rs"]:::evt
    E3["agent-chat-data {requestId, text}<br/>agent-chat-done {requestId, code, error}<br/>agent-chat-status {requestId, retry, model}<br/>environments/agent_chat.rs"]:::evt
    E4["update-progress · updater/commands.rs<br/>agent-control · app/agent_control.rs<br/>external-open · app/external_open.rs"]:::evt
  end

  BACK -. "emit" .-> EV
  EV -. "listen" .-> API

  style FRONT fill:#1d4ed814,stroke:#1d4ed8
  style BACK fill:#c2410c14,stroke:#c2410c
  style EV fill:#a21caf14,stroke:#a21caf,stroke-dasharray:5 4
  style G1 fill:#c2410c14,stroke:#c2410c
  style G2 fill:#c2410c14,stroke:#c2410c
  style G3 fill:#c2410c14,stroke:#c2410c
  style G4 fill:#c2410c14,stroke:#c2410c
  style G5 fill:#c2410c14,stroke:#c2410c
  style G6 fill:#c2410c14,stroke:#c2410c
  style G7 fill:#c2410c14,stroke:#c2410c
  style G8 fill:#c2410c14,stroke:#c2410c
  style G9 fill:#c2410c14,stroke:#c2410c
```


---

[← Arranque, ciclo de una pestaña y PTY/ConPTY](arranque-ciclo-de-una-pestana-y-pty-conpty.md) · [Detección de entornos y WSL →](deteccion-de-entornos-y-wsl.md)
