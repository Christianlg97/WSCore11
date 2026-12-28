# WTerminal · Diagrama de paneles e IPC

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Mapa del código](README.md)

## Diagrama de paneles e IPC

```mermaid
flowchart TD
    UI[Toolbar / TabBar / Paneles] --> Store[AppStore y panels.svelte.ts]
    UI --> API[api.ts: invoke/listen]
    Palette[CommandPalette + command-palette.ts] --> Run[App.svelte: runPaletteEntry / runAppAction]
    Keys[Atajos globales: onShortcut] --> Run
    Run --> Store
    Run --> Controls[terminalRegistry: submitLine / openSearch]
    Controls --> Term[TerminalPane: term.input → interceptor de : / shell]
    Store --> API
    API --> Handler[lib.rs: generate_handler!]
    Handler --> Core[app/commands.rs: pestañas, PTY, ajustes, entornos]
    Handler --> Panel[app/panel_commands.rs: scripts y explorador]
    Handler --> Pack[packages/commands.rs: dependencias]
    Handler --> Proj[projects/commands.rs]
    Handler --> Up[updater/commands.rs]
    Core --> State[AppState y TabManager]
    Panel --> State
    Pack --> Catalog[packages/actions.rs + caché/sondas]
    Pack --> State
    Proj --> Git[projects/github.rs]
    Up --> Sig[updater/security.rs → self_update.rs]
    State --> Events[Eventos Tauri: PTY, cwd, envs, tabs]
    Events --> API
    API --> UI
```

### Contrato IPC por dominio

El identificador entre paréntesis es el nombre que `api.ts` entrega a
`invoke`. `lib.rs::generate_handler!` registra la función Rust del mismo
nombre; los métodos de `AppStore` coordinan las respuestas cuando hay estado
que puede quedar obsoleto. Esta tabla localiza la llamada antes de entrar a
depurar un handler.

| Productor frontend | Comandos IPC | Implementación y siguiente paso |
|---|---|---|
| `app.load/createTab/activateTab/closeTab`, `TabBar` | `tabs_list`, `tabs_create`, `tabs_activate`, `tabs_close` | `app/commands.rs` → `TabManager::{list,create_tab,activate,close_tab}` |
| `TerminalPane` durante montaje | `tabs_ready`, `frontend_ready`, `frontend_reveal` | `app/commands.rs` → `TabManager::mark_ready`; el reveal muestra la ventana |
| `TerminalPane` con teclado o cambio de matriz | `pty_input`, `pty_resize`, `pty_print_banner`, `internal_command_parse` | `app/commands.rs` → `TabManager::{write,resize,print_banner}` y analizador interno |
| `TerminalPane` al confirmar un Ctrl+clic sobre un enlace | `terminal_open_link` | `terminal/links.rs` → `validate_link` y opener de Tauri (navegador, carpeta o archivo mostrado en su carpeta) |
| Selector y `AppStore` | `env_list`, `env_refresh`, `env_switch` | `app/commands.rs` → `AppState::refresh_environments` o `TabManager` con nueva generación |
| `SettingsPanel` y `AppStore` | `settings_get`, `settings_save`, `settings_reset`, `profile_export`, `profile_import`, `profile_status`, `profile_save_now` | `app/commands.rs` → `config/preferences.rs`, `settings.rs` |
| `SettingsPanel` | `plugins_list`, `plugins_set_enabled`, `plugins_install`, `plugins_remove` | `config/plugins.rs` |
| `SettingsPanel` | `skins_install`, `skins_remove`, `skins_export` | `config/skins.rs` |
| Integración de escritorio | `windows_integration_status/set`, `desktop_integration_status/set`, `app_restart_as_admin`, `path_integration_status/set` | `platform/windows_integration.rs`, `platform/desktop_entry.rs`, `platform/path_integration.rs` |
| `ScriptsPanel` | `scripts_list`, `scripts_list_here`, `scripts_pick_target`, `scripts_open`, `scripts_cd`, `scripts_cd_directory`, `scripts_run`, `scripts_pin` | `app/panel_commands.rs` → `scripts/{scan,launch,pins}.rs` |
| `ExplorerSidebar` | `explorer_list`, `explorer_follow`, `explorer_create`, `explorer_open`, `explorer_rename`, `explorer_clip`, `explorer_paste`, `explorer_trash`, `explorer_cd`, `explorer_open_directory`, `explorer_open_directory_with` | `app/panel_commands.rs` → `explorer/files.rs`, `viewers.rs` y adaptador de plataforma |
| `DependenciesPanel` | `install_list`, `install_catalog`, `install_check`, `install_refresh`, `install_run` | `packages/commands.rs` → `actions.rs`, sondas y `TabManager::write_command` |
| `ScriptsPanel` para LTools | `ltools_actions_list`, `ltools_action_run` | `packages/ltools.rs` |
| `ProjectsPanel` | `projects_state_get`, `projects_downloaded`, `projects_cd`, `projects_lookup`, `projects_release`, `projects_download_release`, `projects_pin`, `projects_choose_folder`, `projects_open_github`, `projects_run` | `projects/commands.rs` → `projects/github.rs`, rutas y terminal |
| Aviso de versión y `SettingsPanel` | `update_check`, `update_check_on_startup`, `package_updates_check`, `update_install` | `updater/commands.rs` → `security.rs`, `self_update.rs` y `package_updates.rs` |
| Aviso de versiones nuevas de proyectos (`App.svelte`) | `projects_updates_check`, `projects_updates_download` | `projects/commands.rs` → `release_watch.rs` y la descarga de siempre (`download_release_asset`) |
| Telemetría de frontend | `app_info`, `log_frontend_error`, `log_frontend_performance` | `app/commands.rs` → identidad, log estructurado |

Los eventos tienen dirección inversa; se registran con `listen` en
`api.ts` y se procesan en `App.svelte` o en un componente dueño del estado:

| Evento | Emisor | Consumidor y efecto |
|---|---|---|
| `pty-data`, `pty-clear`, `pty-exit` | `TabManager` | `App.svelte`: cola xterm, invalidación del clear, aviso de salida |
| `pty-command-resize` | `TabManager` | `TerminalPane`: sincroniza tamaño antes del comando de panel |
| `pty-command-written` | `TabManager::write_command_shown` | `TerminalPane`: la orden de un panel cuenta como orden (`CommandTracker.appCommand`), con su texto para el chat y el consejero |
| `tab-closed`, `env-changed`, `envs-updated` | `TabManager` / `AppState` | `AppStore`: actualiza identidad, tab activo e inventario |
| `terminal-cwd-changed` | Inspector de salida de `TabManager` | `ExplorerSidebar`: seguimiento condicionado al tab y solicitud actual |
| `command-not-found` | Inspector de salida | `AppStore`: sugerencia contextual |
| `terminal-semantic-zone` | `semantic_zones.rs` | `api.onSemanticZone` expone la suscripción; la interfaz actual no la registra de forma permanente |
| `update-progress` | `updater/commands.rs` | `SettingsPanel`: estado visible de descarga/aplicación |
| `agent-chat-data` | `environments/agent_chat.rs` (`ChatChunk`) | `AgentChat`: añade el trozo de respuesta `{ requestId, text }` a su mensaje |
| `agent-chat-status` | `environments/agent_chat.rs` | `AgentChat`: reintento (`retry: { attempt, max, status }`), modelo usado y sesión del agente |
| `agent-chat-done` | `environments/agent_chat.rs` | `AgentChat`: cierra la pregunta con `{ requestId, code, error, detail }` y ofrece ayuda si falló |
| `agent-control` | `app/agent_control.rs` | `App.svelte`: una orden de `wterminal --ctl` (`AgentControlRequest`); si necesita permiso va a la cola del aviso «Permitir / Denegar» y se contesta con `agent_control_reply` |
| `external-open` | `app/external_open.rs` | `App.svelte`: otro programa abrió una pestaña por la tubería de control (`wterminal open`, un traspaso de consola); `app.adoptTab` la pide entera y la activa |

Las cargas de cada evento, tal como las tipa `api.ts`:

| Evento | Carga | Función de `api.ts` |
|---|---|---|
| `pty-data` | `DataEvent { tabId, data }` | `onData` |
| `pty-command-resize` | `CommandResizeEvent` | `onCommandResize` |
| `pty-command-written` | `{ tabId, command }` | `onCommandWritten` |
| `pty-exit` | `ExitEvent { tabId, code }` | `onExit` |
| `pty-clear` | `TabIdEvent { tabId }` | `onClear` |
| `tab-closed` | `TabClosedEvent { tabId, activeTabId }` | `onTabClosed` |
| `env-changed` | `EnvChangedEvent { tabId, id, label }` | `onEnvironmentChanged` |
| `envs-updated` | `Inventory` (entornos, lenguajes, Docker, Android, gestor de paquetes) | `onEnvironmentsUpdated` |
| `command-not-found` | `CommandNotFoundEvent` | `onCommandNotFound` |
| `terminal-cwd-changed` | `CwdChangedEvent` | `onCurrentDirectoryChanged` |
| `terminal-semantic-zone` | `SemanticZoneEvent { tabId, kind, payload }` | `onSemanticZone` |
| `update-progress` | `UpdateProgress` | `onUpdateProgress` |
| `agent-chat-data` | `{ requestId, text }` | `onAgentChatData` |
| `agent-chat-status` | `{ requestId, retry?, model?, session? }` | `onAgentChatStatus` |
| `agent-chat-done` | `{ requestId, code, error, detail? }` | `onAgentChatDone` |
| `agent-control` | `AgentControlRequest` | `onAgentControl` |
| `external-open` | `ExternalOpenEvent { tabId, focus }` | `onExternalOpen` |

Las funciones de ventana, portapapeles, diálogo y abrir con el sistema en
`api.ts` usan los plugins oficiales de Tauri; no pasan por un handler Rust
propio de `generate_handler!`. La excepción son las URL: el WebView no tiene el
permiso `opener:allow-open-url` y solo puede pedir abrir un enlace a través de
`terminal_open_link`, que lo valida en Rust.

### Ejemplos de llamadas completas

| Intención | Cadena desde la UI | Confirmación / riesgo de carrera |
|---|---|---|
| Abrir pestaña | `TabBar` o `Toolbar` → `app.createTab` → `api.createTab` → `tabs_create` → `TabManager::create_tab`/`spawn_pty` | `TerminalPane` confirma ready; el PTY puede crearse después de la respuesta inicial. |
| Activar una casilla | puntero/teclado → `TerminalPane.tomarElFoco` → `app.activateTab` → `tabs_activate` | El foco programático de xterm se distingue del foco del usuario. Un frame de resize solo puede enfocar la pestaña que sigue activa y se cancela al cambiar la activación; así se evita un ciclo de activaciones entre paneles. |
| Cambiar shell | selector → `app.switchEnvironment` → `api.switchEnvironment` → `env_switch` → reemplazo de generación en `TabManager` | `pty-clear` y `env-changed`; invalidar colas anteriores. |
| Repetir detección | `DependenciesPanel.repeatDetection` → `refresh` → `api.refreshInstallActions` → `install_refresh` → `build_list` | `envs-updated`, estados de cada sonda; distinguir caché, desconocido y comprobación real. |
| Ejecutar acción | tarjeta → `DependenciesPanel.run` → `api.runInstallAction` → `install_run` → `TabManager::write_command` | Comando visible, salida PTY y sonda posterior; no inferir instalación por salida solamente. |
| Guardar ajuste | control → `SettingsPanel.scheduleAutoSave/saveDraft` → `app.savePreferences` → `api.savePreferences` → `settings_save` | `AppStore` serializa los IPC; `SettingsPanel` compara la revisión del borrador antes de aplicar la respuesta. Si hubo otra edición mientras guardaba, conserva el borrador vivo y programa otro guardado. Solo manda lo que cambió en el borrador frente a lo guardado al cargarlo (`draftChanges`, `draftBase`). Hasta el 01-12 mandaba el borrador entero, y el `onchange` del formulario devolvía a su valor anterior lo que otro control del panel guardaba directo («Aplicar los valores recomendados» de Programas no se podía desactivar) o lo que cambiaba un `:set`. |
| Seguir cwd | salida shell → `current_dir.rs` → `terminal-cwd-changed` → `ExplorerSidebar.follow` → `explorer_follow` | Número de petición y tab activo; se descartan respuestas obsoletas. |
| Actualizar app | aviso/ajustes → `checkForUpdate`/`installUpdate` → `update_check`/`update_install` | Firma, checksum y árbol de payload antes de aplicar; progreso por evento. |
| Abrir un enlace de la salida | `@xterm/addon-web-links` (URL `http`/`https`/`file`) u OSC 8 (`linkHandler`) → `TerminalPane.activateTerminalLink` (Ctrl+clic, `isLinkActivation`) → `checkTerminalLink` → confirmación `terminal-link-dialog` si `terminalLinksConfirm` → `api.openTerminalLink` → `terminal_open_link` → `terminal::links::validate_link` → opener de Tauri | El backend revalida y no confía en el frontend: con `terminalLinks` desactivado responde `disabled`; `javascript:`, `ms-settings:`, credenciales, caracteres ocultos o un `file://` de otro equipo se rechazan con su código y el frontend muestra `terminal-link-notice`. Un `file:` a un archivo solo se muestra en su carpeta. E2E enfocado: `E2E_TERMINAL_LINKS_ONLY` imprime una URL, comprueba el subrayado y el aviso al pasar el ratón, que un clic sin Ctrl no hace nada, que Ctrl+clic pide confirmación con la URL y el host exactos, que cancelar no abre y que «Abrir» pide exactamente esa URL (registro del backend en `LTERMINAL_E2E_OPENED_LINKS`, sin lanzar el navegador; la llamada IPC solo se espía si el WebView deja reemplazar `__TAURI_INTERNALS__.invoke`, que Tauri 2 declara no modificable); repite con un hipervínculo OSC 8 si ConPTY lo deja pasar, sin confirmación, con un `file://` a un `.exe` (acción `reveal`) y a una carpeta (`directory`), pide al backend por IPC `javascript:`, `ms-settings:`, un `file://` remoto, credenciales y un salto de línea escondido (todos rechazados) y, con los enlaces desactivados, comprueba que no se subraya ni se abre nada. |
| Paleta de comandos | `Ctrl+Shift+P` → `App.svelte` `onShortcut` (también desde un campo de formulario, salvo los de grabar atajos) → `CommandPalette.svelte` → `buildPaletteEntries`/`paletteResults` → Intro → `runPaletteEntry` → `runAppAction` (paneles, explorador, pestañas, división, buscar, limpiar, modo limpio, refrescar entornos), `app.switchEnvironment`, `app.createTab(envId)` (REPL), `themePreferencePatch` + `app.savePreferences` (tema, fuente, idioma), `api.parseInternalCommand` → `submitToActiveTerminal` → `TerminalPane.submitLineFromApp` (comandos `:`), o `api.runLToolsAction` (acciones fijadas) | La paleta no tiene manejadores propios: cada entrada llama al mismo código que su atajo, botón o comando. Lo que se escribe en la terminal pasa por `term.input` y lo pinta ConPTY, y solo sobre un prompt vacío; si hay texto sin enviar, la shell no está lista o hay un programa a pantalla completa, la paleta muestra el motivo y no teclea nada. «Limpiar» ejecuta el alias `clear` de la shell (antes `terminal.clear()` vaciaba solo xterm y separaba su cursor del de ConPTY) y se deshabilita en REPL y asistentes, igual que los comandos `:`. E2E enfocado: `E2E_COMMAND_PALETTE_ONLY` abre con `Ctrl+Shift+P`, comprueba roles ARIA, flechas con vuelta, Escape (foco devuelto a la terminal) y el atajo como cierre, abre Ajustes filtrando `:config` y lee el atajo grabado, ejecuta `:terminal list` y una línea nueva `:panel list` con el eco de la orden siguiente pegado a su prompt, comprueba el aviso con texto a medio escribir, limpia con historial vacío y eco pegado, y abre una pestaña eligiéndola con las flechas. |
| Personalización | `SettingsPanel` (temas, «Recolorear toda la interfaz», «Guardar como tema», colores ANSI) → `settings_save` → `config/preferences.rs` (`effective_palette`, `customThemes`, `terminalAnsiColors`) → `src/lib/theme.ts` (`applyTheme`, `terminalTheme`) | `E2E_APPEARANCE_ONLY` comprueba que Carmesí solo cambia el acento, que recolorear cambia el fondo, que un tema propio se guarda, se selecciona y se borra, que el rojo ANSI propio se pinta en xterm y que la lista de tipos de la Biblioteca sigue abierta tras marcar una casilla. |
| Inteligencia artificial | `DependenciesPanel` (sección `ai`) → `ai_actions` en `packages/actions.rs` (CLIs por npm/pip con su ciclo instalar/actualizar/desinstalar, Ollama, Claude Code y LM Studio por WinGet, modelos `ollama pull`/`ollama rm` con la sonda `ollama-model:`) → `environments::ai::detect_ai_environments` añade al selector `ai:<cli>` y `ai:ollama:<modelo>` | Son interfaces, no shells: `repl: true`, sin alias, `no_auto_select`. La matriz de shells del E2E las omite; las cubre `E2E_AI_ENVIRONMENTS_ONLY`, con `ollama.cmd` simulado en el PATH, un manifiesto falso en `OLLAMA_MODELS` y Claude Code FUERA del PATH, donde lo deja la app de escritorio, bajo `LTERMINAL_E2E_KNOWN_LOCATIONS_ROOT` (`roaming/Claude/claude-code/<versión>/<hash>/claude.exe`, dos versiones: debe abrirse la mayor, una copia de `choice.exe`, que pinta su pregunta y espera). El mismo escenario ejecuta «Ver los modelos descargados» en una pestaña de cmd y exige que sea una sola línea `call …ini.cmd & ollama list & call …fin.cmd`, sin `echo` sueltos, con su cierre ✔. Cualquier modelo descargado por nombre aparece en el selector. |
| Entornos y descargas | `SettingsPanel` (Entornos) → `api.getToolchainStore`/`api.getToolchainExternalSizes`/`api.clearToolchainCaches` → `toolchain_store_status`/`toolchain_store_external_sizes`/`toolchain_store_clear_caches` (las ubicaciones externas se miden aparte y se reutilizan 10 min: `~/.rustup` o WinGet tardan decenas de segundos); guardar `toolchainStoreEnabled`/`toolchainStoreDir` → `settings_save` → `toolchain_store::refresh_environment` | Las variables de caché (`npm_config_cache`, `PIP_CACHE_DIR`, `GOMODCACHE`…) se publican en `process::set_extra_environment` y solo llegan a los PTY y sondas que se lancen después; una variable ya definida por el usuario manda. Vaciar borra únicamente las subcarpetas conocidas de `<raíz>/cache`. `toolchain_store_external_sizes` devuelve también las carpetas de WTerminal (`group: "app"`) y cada fila trae su `info`; `SettingsPanel` coloca una sola tarjeta flotante (`settings-storage-tip`, `position: fixed`) en coordenadas de la ventana con `placeFloatingTip` y, tras pintarla, la mide y la mete en el panel por los cuatro lados con `fitFloatingTip` (`src/lib/floating-tip.ts`): el `container-type` del panel no crea bloque contenedor para elementos fijos, y unas coordenadas relativas al panel la dibujaban a su izquierda. Las carpetas de sesión huérfanas (`<temp>/<slug>/<pid>` de procesos que ya no existen) se borran al arrancar con `session_files::prune_orphaned_sessions`. E2E enfocado: `E2E_TOOLCHAIN_STORE_ONLY` (lista, carpetas de WTerminal clasificadas, tarjeta al pasar el ratón dentro del panel, variable en la terminal y vaciado en el perfil aislado); con `E2E_TOOLCHAIN_STORE_DOWNLOAD=1` además descarga de verdad con pip, npm, Deno, Bun y Go y comprueba que todo cae en la carpeta propia y se vacía (incluida la caché de módulos de Go, de solo lectura). |

---

[← Diagrama de entrada, salida y reflow](diagrama-de-entrada-salida-y-reflow.md) · [Builds, E2E y evidencia →](builds-e2e-y-evidencia.md)
