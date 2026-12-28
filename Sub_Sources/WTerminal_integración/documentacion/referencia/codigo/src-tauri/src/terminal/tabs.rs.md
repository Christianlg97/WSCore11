# `src-tauri/src/terminal/tabs.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/tabs.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): `TabManager`: ciclo de vida, generación de sesión, orden de eventos, comandos pendientes, banner y resize. `write_command_shown` escribe la orden de un panel y, antes, avisa a la pestaña con `pty-command-written` y la orden de verdad (sin el marco), para que cuente como orden.

**Lo que dice el propio archivo:**

> Las pestañas de la ventana y su pty.
>
> Port de la gestión de pestañas de `electron/main.js`. Cada pestaña tiene su
> propio pty; el frontend las distingue por `tabId`, que viaja en todos los
> eventos y en todos los comandos.

*Rust · 3696 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MAX_PTY_INPUT_CHARS` | constante | — |
| `DataEvent` | estructura | — |
| `ExitEvent` | estructura | — |
| `ClearEvent` | estructura | — |
| `TabClosedEvent` | estructura | — |
| `CommandNotFoundEvent` | estructura | — |
| `EnvChangedEvent` | estructura | — |
| `SemanticZoneEvent` | estructura | — |
| `scripts_folder` | función | La carpeta de scripts del usuario: la que haya elegido o la de fábrica. |
| `TabSummary` | estructura | Lo que el frontend ve de una pestaña. |
| `TabList` | estructura | — |
| `TabManager` | estructura | — |
| `TabManager::new` | función | — |
| `TabManager::attach_app` | función | Conecta el emisor de eventos una vez que Tauri ha creado el estado. Mantenerlo opcional conserva los tests unitarios del gestor sin una ventana real. |
| `TabManager::viewport` | función | — |
| `TabManager::list` | función | — |
| `TabManager::active_tab_id` | función | — |
| `TabManager::active_cwd` | función | Directorio de la pestaña en uso: una pestaña nueva se abre donde estaba el usuario, no en su carpeta personal. |
| `TabManager::cwd_for_switch` | función | Carpeta en la que debe empezar `next` al sustituir la shell de una pestaña. Salir de NSudo devuelve la de antes de entrar; entrar o seguir en NSudo usa la actual. |
| `TabManager::activate` | función | — |
| `TabManager::exists` | función | — |
| `TabManager::environment_of` | función | El entorno con el que corre una pestaña ahora mismo. |
| `TabManager::cwd_of` | función | — |
| `TabManager::has_session` | función | — |
| `TabManager::here_dir` | función | La carpeta que el panel «Aquí» escanea para esta pestaña. Si el usuario no ha elegido ninguna a mano, sigue al directorio de la shell. |
| `TabManager::set_here_dir` | función | — |
| `TabManager::explorer_dir` | función | La carpeta que el explorador lateral enseña. Sin una elegida, la de la shell. |
| `TabManager::set_explorer_dir` | función | — |
| `TabManager::is_empty` | función | — |
| `TabManager::mark_ready` | función | El frontend ya creó el xterm de esta pestaña: se le entrega todo lo que el pty haya escrito mientras tanto (inicialización + primer prompt). |
| `TabManager::clear_view` | función | Limpia el xterm antes de reemplazar un entorno. Debe emitirse antes de arrancar la nueva PTY: shells rápidas pueden imprimir su prompt antes de que llegue `env-changed`, mezclándolo con el historial anterior. |
| `TabManager::create_tab` | función | Crea una pestaña y solicita su pty sin bloquear a quien llama. Si la shell no puede arrancar, la pestaña queda creada y recibe el diagnóstico visible desde el hilo de conexión, igual que en la versión Electron. |
| `TabManager::create_tab_with_panes` | función | Igual que `create_tab`, pero permite que una pestaña que nace dentro de una rejilla genere desde el primer byte el banner compacto. Así no hay una ventana intermedia en la que el xterm nuevo pinte el formato completo y luego solo se redimensionen las casillas antiguas. |
| `TabManager::set_title` | función | El nombre pedido desde fuera para una pestaña (`wterminal open --title`). Vacío lo quita. |
| `TabManager::create_adopted_tab` | función | Una consola que el sistema le traspasa a WTerminal (`terminal/handoff.rs`): una pestaña nueva cuya sesión son las tuberías de esa consola, sin shell de WTerminal detrás (ni alias, ni banner, ni script de inicio). Usa el ancho exacto, como un programa a pantalla completa. |
| `TabManager::spawn_pty` | función | Arranca (o reemplaza) el pty de una pestaña sin bloquear el IPC. |
| `TabManager::suggest_missing` | función | Ofrece instalar un programa que hace falta en una pestaña sin esperar a que la shell diga que no lo encuentra: cada una lo dice a su manera y en el idioma de Windows. |
| `TabManager::close_tab` | función | Cierre de una pestaña, tanto si lo pide el usuario con la ✕ como si la shell termina sola (`exit`, Ctrl+D, o el proceso que se cae). Las dos cosas dejan lo mismo: una pestaña sin sesión detrás, que no sirve para nada. |
| `TabManager::write` | función | Escribir en un pty cuyo proceso acaba de morir da error. Puede pasar en carreras normales: el usuario teclea justo cuando la shell sale, o un panel lanza un comando en una pestaña que se está cerrando. No es un fallo de la app. |
| `TabManager::write_command` | función | Escribe un comando completo en nombre de un panel (dependencias, scripts, proyectos, explorador). |
| `TabManager::write_command_shown` | función | Como [`write_command`](Self::write_command), con `shown` como la orden que la pestaña apunta (la de verdad, sin el marco de cabecera y pie). |
| `TabManager::set_awaiting_pause` | función | Marca (o desmarca) que la pestaña se ha quedado esperando el Enter de una pausa. |
| `TabManager::note_user_input` | función | El usuario contesta a la pausa por su cuenta la mayoría de las veces: un Enter suyo la cierra igual que el que escribiría `write_command`. |
| `TabManager::resize_from_frontend` | función | El último tamaño medido por el frontend es con el que nacerán las sesiones siguientes. Se guarda aunque el pty ya no esté: sigue siendo el tamaño de la ventana. `pty_resize`: además de redimensionar, confirma que la geometría ya es la del xterm que pintará la salida y permite arrancar la shell. |
| `TabManager::resize` | función | — |
| `TabManager::refresh_all_banner_files` | función | Regenera los archivos que consumen `sysinfo` después de guardar preferencias del banner, sin escribir nada en las terminales activas. Así el siguiente comando refleja el ajuste y no puede intercalarse con la línea que el usuario esté editando en otra pestaña. |
| `TabManager::refresh_all_help_files` | función | Regenera la ayuda de todas las pestañas que cargan archivos del host. Las shells ya tienen el alias apuntando a `help-<tab>.txt`, por lo que cambiar el idioma no requiere reiniciar el proceso: basta con sustituir el contenido y sus temas auxiliares. |
| `TabManager::banner_for_viewport` | función | Genera el banner para las dimensiones actuales. El texto se imprime dentro del mismo scrollback de xterm que el resto de la shell. |
| `TabManager::print_banner` | función | — |
| `TabManager::shutdown` | función | Mata todos los pty al cerrar la app, para no dejar shells huérfanas. |
| `valid_viewport` | función | — |

## Eventos

- `command-not-found`
- `envs-updated`
- `pty-clear`
- `pty-command-resize`
- `pty-command-written`
- `pty-data`
- `pty-exit`
- `tab-closed`
- `terminal-cwd-changed`
- `terminal-semantic-zone`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`actionCommandsAtOnce`, `clearReprintBanner`, `language`, `manualAliasesText`, `showSystemBanner`

## Relaciones

**Usa:** [`src-tauri/src/app/agent_control.rs`](../app/agent_control.rs.md), [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/identity.rs`](../config/identity.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/config/settings.rs`](../config/settings.rs.md), [`src-tauri/src/environments/agent_guide.rs`](../environments/agent_guide.rs.md), [`src-tauri/src/environments/ai_keys.rs`](../environments/ai_keys.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/packages/aliases.rs`](../packages/aliases.rs.md), [`src-tauri/src/packages/command_not_found.rs`](../packages/command_not_found.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md), [`src-tauri/src/scripts/mod.rs`](../scripts/mod.rs.md), [`src-tauri/src/system/mod.rs`](../system/mod.rs.md), [`src-tauri/src/terminal/aliases.rs`](aliases.rs.md), [`src-tauri/src/terminal/current_dir.rs`](current_dir.rs.md), [`src-tauri/src/terminal/handoff.rs`](handoff.rs.md), [`src-tauri/src/terminal/powershell.rs`](powershell.rs.md), [`src-tauri/src/terminal/pty.rs`](pty.rs.md), [`src-tauri/src/terminal/semantic_zones.rs`](semantic_zones.rs.md), [`src-tauri/src/terminal/session_files.rs`](session_files.rs.md), [`src-tauri/src/terminal/stream.rs`](stream.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/app/external_open.rs`](../app/external_open.rs.md), [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/app/state.rs`](../app/state.rs.md)

## Lo que garantizan sus pruebas

23 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Solo el cierre forzado de la vm de wsl se reintenta y una vez
- Nsudo empieza en la carpeta del usuario
- La pista de cursor sigue el repintado de conpty
- Un aviso tras el banner se corrige alineando xterm con conpty
- Transporte sin inicializador reutiliza el viewport si la pestana ya esta lista
- La medida del frontend no se pisa con la geometria de nacimiento
- Solo una pestana wsl sin comprobar dispara la nueva deteccion
- El tamano se rechaza fuera de rango
- Un programa a pantalla completa recibe el ancho visible
- Las ia y python en windows heredan el ancho visible
- La sonda de cursor inicial se consume sin borrar el resto
- El clear de entorno deja el cursor donde la pty nueva cree que esta
- Una salida normal no se confunde con la sonda de cursor
- La sonda de atributos con parametro cero tambien se consume
- Un repl tambien consume las sondas de arranque
- La consulta de atributos recibe la misma respuesta que xterm
- Los alias manuales se validan acotan y no se duplican
- La cola de salida descarta lo mas antiguo
- Una pestana nueva no esta lista hasta que lo diga el frontend
- Un comando de panel se encola hasta que la shell esta lista
- Las filas del banner cuentan las continuaciones por ancho
- Un ancho desconocido usa el mismo respaldo que el banner
- El resumen solo expone lo que ve el frontend

## Textos traducidos

Usa 1 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`env.gsudoFailed`

</details>
