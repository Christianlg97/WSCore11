# `src-tauri/src/infrastructure/path_env.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/infrastructure/path_env.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): PATH combinado y refresco desde el sistema. `is_tool_installed` descarta los lanzadores `.bat`/`.cmd` sencillos cuyo intérprete ya no existe (p. ej. los de RubyGems tras desinstalar Ruby). `which` busca además fuera del PATH las herramientas que se instalan sin tocarlo (`known_install_location`): Claude Code en `~/.local/bin`, npm o la CLI de la app de escritorio (`%APPDATA%\Claude\claude-code\<versión>\<hash>\claude.exe`, gana la versión más alta).

**Lo que dice el propio archivo:**

> Mantiene el PATH del PROCESO de la app sincronizado con el PATH real del
> sistema, y centraliza la búsqueda de ejecutables (`which`).
>
> Port de `electron/main/pathEnv.js`.
>
> El problema que resuelve: un instalador lanzado desde la propia terminal
> (winget, el script de ADB, apt...) escribe la carpeta nueva en el PATH
> persistente del usuario (en Windows, el registro), pero eso NO afecta a los
> procesos ya en marcha. La app heredó su PATH al arrancar y cada pestaña se
> spawnea con ese entorno, así que sin esto haría falta cerrar y volver a
> abrir la app entera para que una herramienta recién instalada funcionara en
> una pestaña nueva — y para que la app dejara de ofrecer "Instalar" algo que
> ya está instalado.

*Rust · 704 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `clear_which_cache` | función | — |
| `path_separator` | función | — |
| `split_path` | función | Divide un PATH en entradas útiles, sin vacíos ni espacios sobrantes. |
| `path_key` | función | Clave de comparación entre entradas de PATH: Windows no distingue mayúsculas y la barra final es irrelevante (`C:\Foo\` == `c:\foo`). |
| `which` | función | Busca un ejecutable en el PATH actual del proceso. Devuelve la ruta completa o `None`. El resultado se cachea unos segundos: la detección de entornos pregunta por decenas de comandos seguidos. |
| `outside_process_path` | función | Dónde está un programa que no encuentra el PATH con el que se abrió WTerminal, sino solo sus propias carpetas. |
| `is_tool_installed` | función | `true` si el comando existe. Caso especial: en Windows, `python`/`python3` casi siempre "existen" en el PATH vía el alias de ejecución de la Microsoft Store aunque no haya ningún Python real instalado (el alias solo abre la Store al ejecutarse). Por eso, solo para esos dos, se comprueba que `--version` responda de verdad. El alias contesta al momento; un Python de verdad, en frío y con el equipo cargado, puede tardar varios segundos. |
| `is_tool_installed_fresh` | función | Como `is_tool_installed`, pero si no lo encuentra vuelve a leer el PATH persistente y lo busca otra vez antes de darlo por ausente. Para lo que se le dice al usuario como «no está instalado»: lo que se acaba de instalar por fuera de la app (o desde ella, en otra pestaña) entra en el PATH persistente pero no en el que la app heredó al arrancar (20-12, Romen: «a falta de git, aunque lo instales, no lo usará la terminal hasta que no repitas la detección»). |
| `add_to_process_path` | función | Añade una carpeta al PATH del proceso si no estaba ya. Devuelve `true` si de verdad se añadió. |
| `PathRefresh` | estructura | — |
| `refresh_system_path` | función | Vuelve a leer el PATH persistente (máquina + usuario) y añade al PATH del proceso las carpetas que aún no estuvieran. Las que la app heredó al arrancar pueden venir de su lanzador y no estar en el registro: esas no se quitan nunca. Sí sale lo que estaba en el PATH persistente y un desinstalador ha quitado (06-12: tras «Desinstalar Nim», que deja sus archivos en la carpeta de herramientas, la app seguía encontrando `nim` y el panel lo daba por instalado hasta reiniciarla). |

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/infrastructure/process.rs`](process.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/config/programs.rs`](../config/programs.rs.md), [`src-tauri/src/config/programs_more.rs`](../config/programs_more.rs.md), [`src-tauri/src/config/toolchain_store.rs`](../config/toolchain_store.rs.md), [`src-tauri/src/environments/agent_chat.rs`](../environments/agent_chat.rs.md), [`src-tauri/src/environments/ai_keys.rs`](../environments/ai_keys.rs.md), [`src-tauri/src/environments/android.rs`](../environments/android.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/explorer/viewers.rs`](../explorer/viewers.rs.md), [`src-tauri/src/infrastructure/process.rs`](process.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/packages/ltools.rs`](../packages/ltools.rs.md), [`src-tauri/src/packages/program_paths.rs`](../packages/program_paths.rs.md), [`src-tauri/src/platform/recycle.rs`](../platform/recycle.rs.md), [`src-tauri/src/platform/script_associations.rs`](../platform/script_associations.rs.md), [`src-tauri/src/platform/windows/elevation.rs`](../platform/windows/elevation.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/projects/gh_cli.rs`](../projects/gh_cli.rs.md), [`src-tauri/src/projects/release_watch.rs`](../projects/release_watch.rs.md), [`src-tauri/src/scripts/launch.rs`](../scripts/launch.rs.md), [`src-tauri/src/scripts/runners.rs`](../scripts/runners.rs.md), [`src-tauri/src/scripts/runners/tests.rs`](../scripts/runners/tests.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md), [`src-tauri/src/updater/commands.rs`](../updater/commands.rs.md), [`src-tauri/src/updater/language_sources.rs`](../updater/language_sources.rs.md), [`src-tauri/src/updater/package_updates.rs`](../updater/package_updates.rs.md), [`src-tauri/src/updater/security.rs`](../updater/security.rs.md), [`src-tauri/src/updater/self_update.rs`](../updater/self_update.rs.md)

## Lo que garantizan sus pruebas

10 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Lo nuevo del path va delante de los accesos de la store
- Reconoce el interprete de un lanzador sencillo
- Un lanzador cuyo interprete falta no cuenta como instalado
- El path del proceso sigue al persistente sin tocar lo del lanzador
- La clave de comparacion ignora la barra final
- En windows la clave de comparacion ignora mayusculas
- El copilot que trae vs code no cuenta como instalado
- Split path descarta entradas vacias
- Anadir una carpeta ya conocida no cambia el path
- Claude code se encuentra fuera del path
