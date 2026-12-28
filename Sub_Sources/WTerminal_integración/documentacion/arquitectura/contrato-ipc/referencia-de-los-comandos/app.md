# WTerminal · `app` (53)

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Arquitectura](../../README.md) › [Contrato IPC](../README.md) › [Referencia de los comandos IPC](README.md)

## `app` (53)

| Comando | Archivo | Parámetros | Devuelve | En `api.ts` | Qué hace |
|---|---|---|---|---|---|
| `tabs_list` | `app/commands.rs` | — | `TabList` | `listTabs` | Lista las pestañas abiertas con su entorno, etiqueta y cuál está activa. |
| `tabs_create` | `app/commands.rs` | `env_id: Option<String>`<br>`pane_count: Option<i64>` | `Option<TabSummary>` | `createTab` | Abre una pestaña con el entorno pedido (o el de fábrica) y, si se pide, ya dividida en paneles. |
| `tabs_close` | `app/commands.rs` | `tab_id: String` | `()` | `closeTab` | Cierra una pestaña y termina su PTY. |
| `tabs_activate` | `app/commands.rs` | `tab_id: String` | `()` | `activateTab` | Marca en el backend qué pestaña está activa. |
| `tabs_ready` | `app/commands.rs` | `tab_id: String` | `()` | `markTabReady` | Avisa al backend de que ya existe un xterm para esta pestaña, para que entregue la salida que el pty produjo antes de que estuviera listo. |
| `frontend_ready` | `app/commands.rs` | `tab_id: String` | `Result<bool, String>` | `markFrontendReady` | Confirma que el JavaScript cargó, creó un xterm y completó su primer IPC. |
| `frontend_reveal` | `app/commands.rs` | — | `Result<(), String>` | `revealWindow` | Muestra la ventana cuando el xterm ya está montado, antes de que la PTY termine de arrancar. |
| `pty_input` | `app/commands.rs` | `tab_id: String`<br>`data: String` | `()` | `sendInput` | Escribe lo tecleado en la PTY de la pestaña (en orden: `api.ts` encadena las escrituras de cada pestaña). |
| `internal_command_parse` | `app/commands.rs` | `line: String` | `Option<crate::terminal::internal_commands::InternalCommand>` | `parseInternalCommand` | Reconoce una línea que empieza por `:` como orden interna (`:set`, `:panes`, `:theme`…) y devuelve su nombre y argumentos, o null si va a la shell. |
| `pty_resize` | `app/commands.rs` | `tab_id: String`<br>`cols: i64`<br>`rows: i64`<br>`exact: Option<bool>` | `()` | `resize` | `exact`: la PTY toma justo esas columnas, sin la reserva mínima de las shells; lo usan los programas a pantalla completa (`full-screen-app.ts`). |
| `pty_print_banner` | `app/commands.rs` | `tab_id: String` | `bool` | `printBanner` | Vuelve a escribir el banner (logo, sistema, atajos) en la pestaña; lo usan `:banner` y la paleta. |
| `env_list` | `app/commands.rs` | `tab_id: Option<String>` | `EnvironmentList` | `listEnvironments` | Inventario de entornos y el activo de la pestaña; al arrancar solo trae las shells nativas. |
| `env_refresh` | `app/commands.rs` | `tab_id: Option<String>` | `EnvironmentList` | `refreshEnvironments` | Vuelve a detectar todos los entornos (WSL, Docker, ADB, lenguajes, IA) y devuelve la lista. |
| `env_switch` | `app/commands.rs` | `tab_id: String`<br>`env_id: String` | `bool` | `switchEnvironment` | reemplaza la shell de una pestaña sin cerrarla. |
| `settings_get` | `app/commands.rs` | — | `PreferencesPayload` | `getPreferences` | Lee las preferencias saneadas, con los valores de fábrica y los metadatos de cada ajuste. |
| `settings_save` | `app/commands.rs` | `incoming: Value` | `Result<PreferencesPayload, String>` | `savePreferences` | Sanea las preferencias recibidas (un valor no válido vuelve al de fábrica), las escribe en `settings.json`, regenera banners y ayuda y devuelve lo guardado. |
| `settings_reset` | `app/commands.rs` | `keys: Option<Vec<String>>` | `Result<PreferencesPayload, String>` | `resetPreferences` | Vuelve a fábrica todas las preferencias o solo las claves pedidas. |
| `profile_export` | `app/commands.rs` | `path: String` | `ProfileTransferResult` | `exportProfile` | Exporta preferencias saneadas como perfil JSON o como script reproducible. |
| `profile_import` | `app/commands.rs` | `path: String` | `ProfileTransferResult` | `importProfile` | Importa un perfil portable (JSON) desde la ruta elegida: sanea cada ajuste antes de aplicarlo. |
| `profile_status` | `app/commands.rs` | — | `ProfileStatus` | `profileStatus` | La carpeta de los perfiles portables y lo que hay en ella (17-11): la misma para la sugerencia, exportar, importar, restablecer y el desinstalador. |
| `profile_save_now` | `app/commands.rs` | — | `ProfileTransferResult` | `saveProfileNow` | «Guardar un perfil ahora» (la sugerencia, el diálogo de restablecer y Ajustes): lo mismo que «Exportar perfil», en la carpeta de los perfiles y sin preguntar dónde. |
| `profile_update` | `app/commands.rs` | `path: String` | `ProfileTransferResult` | `updateProfile` | «Guardar en el perfil actual» del aviso de ajustes cambiados (21-11): reescribe un perfil que ya existe en la carpeta de los perfiles. |
| `profile_inspect` | `app/commands.rs` | `path: String` | `Result<ProfileSummary, String>` | `inspectProfile` | Qué trae un perfil (ajustes, programas, proyectos, biblioteca), sin restaurar nada: para elegir qué partes importar. |
| `profile_missing_programs` | `app/commands.rs` | `ids: Vec<String>` | `ProgramsOutcome` | `profileMissingPrograms` | Qué falta en este equipo de una lista de programas de un perfil; se repite tras abrir Dependencias si al importar aún no se sabía. |
| `profile_pending` | `app/commands.rs` | — | `Option<(String, ProgramsOutcome)>` | `profilePending` | Los programas pendientes de un perfil importado por el script portable, con lo que falta aquí. Leerlos no los borra. |
| `profile_pending_clear` | `app/commands.rs` | — | `()` | `profilePendingClear` | Olvida la lista de programas pendientes cuando el usuario la cierra. |
| `agent_control_reply` | `app/agent_control.rs` | `id: u64`<br>`ok: bool`<br>`text: String` | `()` | `agentControlReply` | lo que contestó el frontend (hecho, o el motivo). |
| `app_info` | `app/commands.rs` | — | `AppInfo` | `getAppInfo` | Datos de identidad que el frontend pinta en el título y el panel de ajustes. |
| `log_frontend_error` | `app/commands.rs` | `payload: Value` | `()` | `reportFrontendError` | los errores del frontend acaban en el mismo archivo que los del backend, que es donde se mira cuando algo falla. |
| `log_frontend_performance` | `app/commands.rs` | `payload: FrontendPerformancePayload` | `()` | `recordPerformance` | Une las métricas del navegador (`perf`) al mismo `main.log` que usa el backend. |
| `scripts_list` | `app/panel_commands.rs` | `categories: Option<Vec<String>>` | `ScriptsPanel` | `listScripts` | Lista la biblioteca de scripts (filtrada por tipos), con los anclados primero. |
| `scripts_list_here` | `app/panel_commands.rs` | `tab_id: String`<br>`categories: Option<Vec<String>>`<br>`depth: Option<i64>` | `ScriptsPanel` | `listScriptsHere` | La carpeta de la pestaña, no la biblioteca. |
| `scripts_pick_target` | `app/panel_commands.rs` | `mode: String` | `Option<String>` | `pickTarget` | Abre el diálogo para elegir la carpeta (o archivo) de la biblioteca. |
| `terminal_save_output` | `app/panel_commands.rs` | `file_name: String`<br>`text: String` | `Result<Option<String>, String>` | `saveTerminalOutput` | Guarda el historial de una terminal. |
| `system_drive_free_bytes` | `app/panel_commands.rs` | — | `Option<u64>` | `systemDriveFreeBytes` | Bytes libres en la unidad del sistema, o `None` si no se puede medir. |
| `window_request_attention` | `app/panel_commands.rs` | — | `()` | `requestWindowAttention` | Una orden larga terminó con la ventana en segundo plano: la barra de tareas avisa sin robar el foco. |
| `scripts_open` | `app/panel_commands.rs` | `item_path: String` | `ActionResult` | `openScript` | Abre un script de la lista con su programa del sistema. |
| `scripts_cd` | `app/panel_commands.rs` | `tab_id: String`<br>`item_path: String` | `()` | `cdToScript` | Lleva la terminal a la carpeta de un script de la lista. |
| `scripts_cd_directory` | `app/panel_commands.rs` | `tab_id: String`<br>`directory: String` | `ActionResult` | `cdToDirectory` | lleva la terminal a la carpeta que el panel está mostrando. |
| `scripts_run` | `app/panel_commands.rs` | `tab_id: String`<br>`path: String`<br>`as_admin: Option<bool>`<br>`args: Option<String>` | `ActionResult` | `runScript` | Lanza el script en la terminal. |
| `scripts_pin` | `app/panel_commands.rs` | `item_path: String`<br>`pinned: bool` | `Vec<ScriptEntry>` | `pinScript` | Solo se puede anclar algo que el panel haya enseñado: la ruta no se acepta directamente del frontend, igual que en el resto del módulo. |
| `explorer_list` | `app/panel_commands.rs` | `tab_id: String`<br>`dir: Option<String>` | `file_explorer::Listing` | `listDirectory` | Lista una carpeta para el explorador (la de la shell si no se indica), con tamaños y tipos. |
| `explorer_size` | `app/panel_commands.rs` | `tab_id: String`<br>`item_path: String` | `Option<file_explorer::FolderSize>` | `folderSize` | lo que ocupa una carpeta de la vista, cuando se pide. |
| `explorer_follow` | `app/panel_commands.rs` | `tab_id: String` | `file_explorer::Listing` | `followTab` | vuelve a seguir al directorio de la shell. |
| `explorer_create` | `app/panel_commands.rs` | `tab_id: String`<br>`name: String`<br>`kind: String` | `file_explorer::FsResult` | `createEntry` | Crea un archivo o carpeta en la carpeta del explorador, con límites de nombre. |
| `explorer_open` | `app/panel_commands.rs` | `tab_id: String`<br>`item_path: String` | `ActionResult` | `openEntry` | abre un archivo del explorador con la app del sistema, o entra en la carpeta si es un directorio. |
| `explorer_rename` | `app/panel_commands.rs` | `tab_id: String`<br>`item_path: String`<br>`new_name: String` | `file_explorer::FsResult` | `renameEntry` | Renombra un elemento del explorador. |
| `explorer_clip` | `app/panel_commands.rs` | `tab_id: String`<br>`item_path: String`<br>`mode: String` | `ActionResult` | `clipEntry` | recuerda qué se ha copiado o cortado. |
| `explorer_paste` | `app/panel_commands.rs` | `tab_id: String` | `file_explorer::FsResult` | `pasteEntry` | Pega lo copiado o cortado en la carpeta del explorador. |
| `explorer_trash` | `app/panel_commands.rs` | `tab_id: String`<br>`item_path: String` | `ActionResult` | `trashEntry` | manda a la papelera, no borra. |
| `explorer_cd` | `app/panel_commands.rs` | `tab_id: String` | `ActionResult` | `cdToExplorerDir` | lleva la terminal a la carpeta que el explorador enseña. |
| `explorer_open_directory` | `app/panel_commands.rs` | `tab_id: String`<br>`item_path: Option<String>`<br>`current_dir: Option<bool>` | `OpenDirectoryResult` | `openDirectory` | abre una CARPETA en el gestor de archivos del sistema. |
| `explorer_open_directory_with` | `app/panel_commands.rs` | `tab_id: String`<br>`item_path: Option<String>`<br>`manager_id: String`<br>`remember: Option<bool>` | `OpenDirectoryResult` | `openDirectoryWith` | abre la carpeta con el gestor que el usuario eligió de la lista. |

---

[`config` (22) →](config.md)
