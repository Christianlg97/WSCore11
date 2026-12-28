# `src-tauri/src/infrastructure/process.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/infrastructure/process.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Lanzamiento, captura y timeout de procesos externos. `run_with_timeout_env` vacía stdout/stderr en hilos aparte (`drain_in_background`) mientras espera: leer solo al terminar bloqueaba a cualquier hijo cuya salida no cabía en la tubería (catálogo de WTools, listados largos) hasta el timeout. Tras salir el proceso espera la salida como mucho lo que queda de plazo, para que un nieto con la tubería heredada no la cuelgue. `output_text_probe`, que usan las sondas y el lote de sondas `powershell:`, hace lo mismo desde el 29-11: antes leía con `wait_with_output` al terminar, se bloqueaba con más salida de la que cabe en la tubería y podía esperar sin límite a un nieto (prueba `una_sonda_con_mucha_salida_no_se_queda_bloqueada`). El turno de una sonda (`ProbeSlot`) guarda de qué contador es: la app usa el global y la prueba `el_turno_de_una_sonda_se_devuelve_al_terminar` uno propio. Con el global, las demás pruebas en paralelo movían la cuenta y fallaba a ratos. Lo que el usuario espera en pantalla no toma turno ni baja de prioridad (`process::interactive`): `gh` de «Mi GitHub», el `git` de Proyectos y el `git remote` de la sugerencia de importar. Con muchos programas instalados, el inventario del arranque ocupaba los turnos unos 25 s en un equipo de 4 hilos: «Mi GitHub» se quedaba en «Consultando…» y la sugerencia no salía porque su `git` agotaba los 5 s en la cola (build 91, 30-11; prueba `lo_que_pide_el_usuario_no_espera_turno_detras_de_las_sondas`). `hidden_command` y las pestañas dan a Windows PowerShell 5.1 un `PSModulePath` depurado (`is_windows_powershell`, `windows_powershell_module_path`): sin las carpetas de PowerShell 7 heredadas y con la de usuario de 5.1 delante. En Windows, `hidden_command` lanza por su ruta completa un nombre suelto que `path_env::which` resuelve a `.cmd`/`.bat` (`batch_launcher`): `Command::new("npm")` solo prueba `.exe` y el `npm` sin extensión de Node es un script de bash, así que npm, gem o composer salían «ausentes» en el inventario de ecosistemas y nada suyo se veía instalado (28-11, VM nueva). Los paquetes npm con versión fijada (`typescript@5.9.3`) se buscan en la raíz global por su nombre (`npm_package_name` en `packages/commands.rs`, respetando `@ámbito/nombre`).

**Lo que dice el propio archivo:**

> Ejecutar procesos auxiliares sin que asomen ventanas de consola.
>
> En la versión Electron esto era `execFileSync(..., { windowsHide: true })`.
> En Windows, `std::process::Command` abre una ventana de consola para cada
> proceso hijo si el padre es una app GUI, así que todas las llamadas pasan
> por aquí para aplicar `CREATE_NO_WINDOW`.

*Rust · 1281 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `ProbeOutput` | enumeración | Resultado de una sonda de detección. `None` no basta para el panel: un ejecutable ausente, un comando que devuelve error y un proceso que agota el plazo no significan lo mismo para decidir si se ofrece «Instalar». |
| `set_extra_environment` | función | — |
| `extra_environment` | función | — |
| `set_base_environment` | función | — |
| `set_extra_path` | función | — |
| `extra_path` | función | — |
| `set_extra_path_tail` | función | — |
| `extra_path_tail` | función | — |
| `path_with_extra` | función | `path` con las carpetas extra delante y las de los programas fuera del PATH detrás, sin repetir las que ya estén. |
| `child_environment` | función | — |
| `sanitize_child_environment` | función | Aplica el aislamiento al `Command` normal de Rust. Los procesos creados desde una AppImage siguen viendo PATH, locale y preferencias del usuario, pero nunca las bibliotecas del montaje efímero. |
| `sanitize_pty_child_environment` | función | El `CommandBuilder` de `portable-pty` precarga el entorno global. Añadirle solo las variables saneadas no basta: las variables omitidas siguen dentro de su mapa base. Hay que quitarlas explícitamente antes de arrancar shells. |
| `is_windows_powershell` | función | ¿Es `program` Windows PowerShell 5.1 (`powershell` o `powershell.exe`, con o sin ruta)? PowerShell 7 es `pwsh` y no entra aquí. |
| `windows_powershell_module_path` | función | `PSModulePath` para un Windows PowerShell 5.1 lanzado desde WTerminal. |
| `current_windows_powershell_module_path` | función | El `PSModulePath` de 5.1 para este equipo y este proceso. |
| `hidden_command` | función | Un `Command` con la salida capturada, sin stdin y sin ventana. |
| `run_with_timeout` | función | Ejecuta y espera, con un tope de tiempo. Un proceso que se cuelga (un `wsl.exe` esperando a un servicio, un `docker` sin daemon) no debe dejar la app bloqueada: pasado el plazo se mata y se devuelve `None`. |
| `run_with_timeout_env` | función | Variante que aplica variables de entorno controladas antes de arrancar el proceso. Se usa para obtener salida estable de herramientas del sistema (por ejemplo, listados de paquetes en locale C) sin mutar el entorno global de LTerminal ni cambiar el comportamiento de los demás procesos. |
| `run_with_timeout_capture` | función | Como `run_with_timeout_env`, pero también recoge la salida de errores: para herramientas cuyo motivo de fallo hay que enseñar (por ejemplo `gh`). |
| `run_with_timeout_capture_stdin` | función | Igual que [`run_with_timeout_capture`], escribiendo `input` en la entrada estándar del proceso y cerrándola. Para lo que no debe ir nunca en los argumentos (el valor de un secreto de GitHub, que se vería en la lista de procesos y en el registro). |
| `probe_parallel_limit` | función | Cuántas sondas pueden correr a la vez (26-11, Romen: «de forma dinámica en función de las capacidades, el modo bajo rendimiento…»). Un número en Ajustes (`probeMaxParallel`) manda; con 0, automático: una sola con el modo de bajo consumo y, si no, la mitad de los hilos de la CPU (como mínimo una). Antes corrían todas a la vez y frenaban la salida de las pestañas. |
| `interactive` | función | Lo que el usuario está esperando en pantalla (Mi GitHub, la sugerencia de importar al hacer `cd`, el Git de un proyecto) no se pone a la cola de las sondas de fondo ni baja de prioridad. Con muchos programas instalados, el inventario del arranque ocupaba los turnos unos 25 s en un equipo de 4 hilos: «Mi GitHub» se quedaba en «Consultando…» y el `git remote` de la sugerencia agotaba sus 5 s sin llegar a correr (build 91, 30-11). |
| `output_text` | función | La salida estándar como texto, o `None` si el proceso falló, no existe o agotó el plazo. |
| `output_text_probe` | función | Igual que `output_text`, pero conserva la causa de un resultado no válido para que la detección no confunda un timeout con una herramienta ausente. |
| `winget_run_env` | función | Ejecuta WinGet con el cerrojo tomado. Si falla por contención (otra instancia ajena a la app, como una terminal del usuario o la Store), se reintenta una vez tras una pausa breve. |
| `WINGET_NO_PACKAGE_FOUND` | constante | `APPINSTALLER_CLI_ERROR_NO_APPLICATIONS_FOUND` (0x8A150014): `winget list` funcionó pero no hay ningún paquete instalado que coincida. Es una respuesta, no un fallo: leído como fallo, una herramienta recién desinstalada se quedaba en «Comprobar» en vez de ofrecer «Instalar» (07-12). |
| `winget_probe` | función | Consulta de solo lectura a WinGet, serializada, con la misma clasificación que `output_text_probe`, salvo que «ningún paquete coincide» es una respuesta válida (sin el paquete en la salida). |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`lowPowerMode`, `probeLowPriority`, `probeMaxParallel`

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](path_env.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md)

**Lo usan:** [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/app/run_rule.rs`](../app/run_rule.rs.md), [`src-tauri/src/config/programs.rs`](../config/programs.rs.md), [`src-tauri/src/config/programs_more.rs`](../config/programs_more.rs.md), [`src-tauri/src/config/store_adopt.rs`](../config/store_adopt.rs.md), [`src-tauri/src/config/toolchain_store.rs`](../config/toolchain_store.rs.md), [`src-tauri/src/environments/agent_chat.rs`](../environments/agent_chat.rs.md), [`src-tauri/src/environments/ai.rs`](../environments/ai.rs.md), [`src-tauri/src/environments/ai_cli_defaults.rs`](../environments/ai_cli_defaults.rs.md), [`src-tauri/src/environments/android.rs`](../environments/android.rs.md), [`src-tauri/src/environments/docker.rs`](../environments/docker.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/explorer/viewers.rs`](../explorer/viewers.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](path_env.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/packages/ltools.rs`](../packages/ltools.rs.md), [`src-tauri/src/packages/program_paths.rs`](../packages/program_paths.rs.md), [`src-tauri/src/platform/recycle.rs`](../platform/recycle.rs.md), [`src-tauri/src/platform/shell_probe/explorer.rs`](../platform/shell_probe/explorer.rs.md), [`src-tauri/src/platform/system_info.rs`](../platform/system_info.rs.md), [`src-tauri/src/platform/windows/elevation.rs`](../platform/windows/elevation.rs.md), [`src-tauri/src/platform/windows/mod.rs`](../platform/windows/mod.rs.md), [`src-tauri/src/platform/windows_integration.rs`](../platform/windows_integration.rs.md), [`src-tauri/src/projects/gh_cli.rs`](../projects/gh_cli.rs.md), [`src-tauri/src/projects/git_local.rs`](../projects/git_local.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md), [`src-tauri/src/projects/release_watch.rs`](../projects/release_watch.rs.md), [`src-tauri/src/scripts/runners/tests.rs`](../scripts/runners/tests.rs.md), [`src-tauri/src/terminal/pty.rs`](../terminal/pty.rs.md), [`src-tauri/src/updater/commands.rs`](../updater/commands.rs.md), [`src-tauri/src/updater/language_sources.rs`](../updater/language_sources.rs.md), [`src-tauri/src/updater/package_updates.rs`](../updater/package_updates.rs.md), [`src-tauri/src/updater/security.rs`](../updater/security.rs.md), [`src-tauri/src/updater/self_update.rs`](../updater/self_update.rs.md)

## Lo que garantizan sus pruebas

24 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Un gestor que es un cmd se lanza con su ruta completa
- Una sonda lanza un cmd por su nombre
- Las sondas a la vez dependen del equipo salvo que se fijen
- Una sonda con mucha salida no se queda bloqueada
- El turno de una sonda se devuelve al terminar
- Lo que pide el usuario no espera turno detras de las sondas
- Los procesos ocultos reciben el entorno base
- Las carpetas extra van delante del path sin repetirse
- Las carpetas de programas fuera del path van detras sin repetirse
- Un programa inexistente no entra en panico
- Devuelve la salida de un comando que si existe
- Winget solo reintenta el fallo inmediato sin salida
- La lista de winget sin coincidencias es una respuesta y no un fallo
- La sonda distingue un programa ausente
- La sonda distingue un timeout de un comando ausente
- Windows powershell 51 no hereda las carpetas de modulos de pwsh
- Una salida mayor que la tuberia llega entera y sin timeout
- La sonda distingue un timeout de un comando ausente
- El timeout termina tambien a los hijos de la shell
- Las variables privadas del appimage son conocidas y acotadas
- El pty quita del entorno base las variables privadas del appimage
- Una shell del appimage conserva path del host y no hereda el appdir
- Appimage extract and run se puede identificar desde pythonhome
- Detecta las rutas temporales de appimage montado y extraido
