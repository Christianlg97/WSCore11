# `src-tauri/src/app/state.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/app/state.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): `AppState`, `TabManager`, inventario de entornos y caché de catálogo; arranca detección completa en segundo plano.

**Lo que dice el propio archivo:**

> El estado compartido de la aplicación.
>
> En la versión Electron esto era el `windowState` de `main.js`: un objeto por
> ventana con sus pestañas, su inventario de entornos y su último tamaño
> medido. Aquí hay una sola ventana, así que es un único `State` que Tauri
> inyecta en cada comando.

*Rust · 838 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `AppState` | estructura | — |
| `ClipboardItem` | estructura | — |
| `AppState::new` | función | — |
| `AppState::begin_script_scan` | función | Marca el comienzo de una petición de escaneo. Solo la petición con el token más nuevo puede seguir recorriendo el disco. |
| `AppState::script_scan_guard` | función | — |
| `AppState::script_scan_generation` | función | — |
| `AppState::script_scan_is_current` | función | — |
| `AppState::remember_repositories` | función | Añade a la lista blanca sin borrar lo anterior: el panel alterna entre los anclados y el resultado de una búsqueda, y las dos vistas siguen siendo válidas. |
| `AppState::visible_repository` | función | — |
| `AppState::remember_release` | función | — |
| `AppState::pending_release` | función | — |
| `AppState::remember_project_release_updates` | función | Guarda lo que encontró la comprobación de releases de proyectos. |
| `AppState::project_release_update` | función | La release nueva de un proyecto vigilado y los adjuntos emparejados. |
| `AppState::remember_install_actions` | función | — |
| `AppState::install_actions_inputs` | función | — |
| `AppState::install_actions` | función | — |
| `AppState::install_actions_complete` | función | — |
| `AppState::begin_install_prefetch` | función | — |
| `AppState::finish_install_prefetch` | función | — |
| `AppState::wait_for_install_prefetch` | función | Espera una precarga que ya empezó durante el arranque. No inicia trabajo nuevo: si el catálogo no estaba en vuelo, devuelve de inmediato. |
| `AppState::wait_for_running_install_prefetch` | función | Espera a que la precarga llegue a ponerse en vuelo y, una vez iniciada, espera su resultado. Esto evita que la apertura del panel lance una segunda detección completa en paralelo durante los primeros milisegundos del arranque, cuando el hilo de inventario aún no ha creado el hilo de precarga. Espera solo una precarga que siga en vuelo. «Repetir detección» debe detectar de nuevo: si la precarga ya terminó, su resultado es lo que el usuario quiere sustituir (por ejemplo, tras instalar algo). |
| `AppState::wait_for_install_prefetch_start` | función | — |
| `AppState::forget_install_actions` | función | Invalida el catálogo que se mostró antes de ejecutar una acción. |
| `AppState::remember_visible_items` | función | Registra lo que el panel acaba de enseñar. Reemplaza la lista anterior: lo que ya no se ve, ya no se puede lanzar. |
| `AppState::allow_visible_items` | función | Añade a la lista blanca sin borrar lo anterior: la Biblioteca y «Aquí» son dos vistas del mismo panel y el usuario puede alternar entre ellas. |
| `AppState::visible_item` | función | Recupera un archivo de la lista blanca, comprobando además que sigue existiendo como archivo. |
| `AppState::set_clipboard` | función | — |
| `AppState::take_clipboard` | función | — |
| `AppState::clear_clipboard` | función | — |
| `AppState::inventory` | función | El inventario de entornos. La primera vez detecta solo las shells nativas: la ventana inicial no espera a que arranquen distros WSL en frío ni el daemon de Docker. |
| `AppState::full_inventory` | función | Devuelve la detección completa ya confirmada, si el hilo de arranque terminó antes de que el usuario abriera el panel de dependencias. |
| `AppState::wait_for_full_inventory` | función | Si la detección completa del arranque ya está en vuelo, espera un margen corto para reutilizarla. Esto evita que abrir Dependencias justo después de la primera terminal lance una segunda tanda concurrente de WSL/Docker/ADB y multiplique el tiempo del panel. |
| `AppState::environments` | función | Los que se pueden abrir: todos menos los ocultos en Ajustes. La interfaz recibe la lista entera, porque ahí se vuelven a activar. |
| `AppState::refresh_environments` | función | Vuelve a detectar los entornos desde cero, esta vez con todo: WSL, Docker, ADB e intérpretes de lenguajes. |
| `AppState::start_full_detection` | función | Lanza la detección completa en segundo plano y avisa al frontend cuando termina. La lista de entornos puede crecer sola después del arranque (p. ej. cuando Docker termina de arrancar y aparecen sus imágenes). |
| `AppState::environment_by_id` | función | — |
| `AppState::default_environment` | función | El entorno con el que nace una pestaña sin elección explícita: el preferido por el usuario si sigue existiendo, si no el de la plataforma. |

## Eventos

- `envs-updated`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`autoStartDocker`, `defaultEnvironmentId`, `hiddenEnvironmentIds`, `lowPowerMode`, `viewportCols`, `viewportRows`

## Relaciones

**Usa:** [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/environments/docker.rs`](../environments/docker.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/packages/actions.rs`](../packages/actions.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md), [`src-tauri/src/scripts/mod.rs`](../scripts/mod.rs.md), [`src-tauri/src/terminal/pty.rs`](../terminal/pty.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)

**Lo usan:** [`src-tauri/src/app/agent_control.rs`](agent_control.rs.md), [`src-tauri/src/app/commands.rs`](commands.rs.md), [`src-tauri/src/app/external_open.rs`](external_open.rs.md), [`src-tauri/src/app/panel_commands.rs`](panel_commands.rs.md), [`src-tauri/src/config/store_adopt.rs`](../config/store_adopt.rs.md), [`src-tauri/src/environments/agent_chat.rs`](../environments/agent_chat.rs.md), [`src-tauri/src/lib.rs`](../lib.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/packages/ltools.rs`](../packages/ltools.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md), [`src-tauri/src/updater/commands.rs`](../updater/commands.rs.md)

## Lo que garantizan sus pruebas

5 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El retraso del inventario solo se alarga en e2e
- Un wsl que no contesto se vuelve a preguntar hasta que contesta
- Refrescos simultaneos se unen en como mucho dos detecciones
- La precarga del catalogo se deduplica y se puede esperar
- Repetir deteccion no reutiliza una precarga terminada
