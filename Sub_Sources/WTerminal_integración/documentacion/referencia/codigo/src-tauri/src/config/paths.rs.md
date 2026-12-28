# `src-tauri/src/config/paths.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/paths.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Directorios de datos, caché, logs y perfiles.

**Lo que dice el propio archivo:**

> Dónde vive cada cosa en disco.
>
> Electron resolvía esto con `app.getPath()`. Las equivalencias que usa la
> app son:
>
> | Electron          | Windows                  | Linux            |
> |-------------------|--------------------------|------------------|
> | `appData`         | `%APPDATA%`              | `~/.config`      |
> | `userData`        | `appData/<nombre app>`   | idem             |
> | `temp`            | `%TEMP%`                 | `/tmp`           |
> | `documents`       | `%USERPROFILE%/Documents`| `~/Documents`    |
>
> `dirs::config_dir()` devuelve exactamente lo mismo que `appData` en ambas,
> así que la ruta canónica (`appData/<slug>`) se calcula igual que antes y
> los datos de la versión Electron se siguen encontrando donde estaban.

*Rust · 198 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `app_data_dir` | función | `appData`: la raíz de configuración del usuario. |
| `USER_DATA_DIR` | estática | Ruta estable de los datos de la app: `appData/<slug>`. No depende del nombre visible, que cambia por plataforma. |
| `LEGACY_USER_DATA_DIR` | estática | La ruta que usaba la build anterior de Windows antes de la renombración: `%APPDATA%/WinSlim Terminal`. Solo se lee, para migrar lo que quedara ahí. |
| `user_data_dir` | función | — |
| `home_dir` | función | — |
| `documents_dir` | función | — |
| `temp_dir` | función | — |
| `default_scripts_dir` | función | Biblioteca de scripts por defecto: `<userData>/scripts`. |
| `default_projects_dir` | función | Carpeta de proyectos por defecto: `<documentos>/<WTerminal\|LTerminal> Projects`. |
| `SESSION_DIR` | estática | Temporales de esta ejecución: `<temp>/<slug>/<pid>`. Van por PID para que dos instancias abiertas a la vez no se pisen los archivos ni se los borren al salir. |
| `session_dir` | función | Crea la carpeta de sesión la primera vez que hace falta. |
| `home_cwd` | función | El directorio donde nace una pestaña cuando no hereda ninguno. |

## Relaciones

**Usa:** [`src-tauri/src/config/identity.rs`](identity.rs.md)

**Lo usan:** [`src-tauri/src/app/agent_control.rs`](../app/agent_control.rs.md), [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/app/external_open.rs`](../app/external_open.rs.md), [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/app/startup.rs`](../app/startup.rs.md), [`src-tauri/src/config/plugins.rs`](plugins.rs.md), [`src-tauri/src/config/programs.rs`](programs.rs.md), [`src-tauri/src/config/regenerable.rs`](regenerable.rs.md), [`src-tauri/src/config/settings.rs`](settings.rs.md), [`src-tauri/src/config/single_file.rs`](single_file.rs.md), [`src-tauri/src/config/skins.rs`](skins.rs.md), [`src-tauri/src/config/store_adopt.rs`](store_adopt.rs.md), [`src-tauri/src/config/toolchain_store.rs`](toolchain_store.rs.md), [`src-tauri/src/environments/agent_chat.rs`](../environments/agent_chat.rs.md), [`src-tauri/src/environments/agent_chat_history.rs`](../environments/agent_chat_history.rs.md), [`src-tauri/src/environments/agent_guide.rs`](../environments/agent_guide.rs.md), [`src-tauri/src/environments/ai.rs`](../environments/ai.rs.md), [`src-tauri/src/environments/ai_cli_defaults.rs`](../environments/ai_cli_defaults.rs.md), [`src-tauri/src/environments/ai_keys.rs`](../environments/ai_keys.rs.md), [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md), [`src-tauri/src/infrastructure/logger.rs`](../infrastructure/logger.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/packages/ltools.rs`](../packages/ltools.rs.md), [`src-tauri/src/platform/desktop_entry.rs`](../platform/desktop_entry.rs.md), [`src-tauri/src/platform/first_run.rs`](../platform/first_run.rs.md), [`src-tauri/src/platform/path_integration.rs`](../platform/path_integration.rs.md), [`src-tauri/src/platform/recycle.rs`](../platform/recycle.rs.md), [`src-tauri/src/platform/system_info.rs`](../platform/system_info.rs.md), [`src-tauri/src/platform/windows_integration.rs`](../platform/windows_integration.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md), [`src-tauri/src/terminal/current_dir.rs`](../terminal/current_dir.rs.md), [`src-tauri/src/terminal/pty.rs`](../terminal/pty.rs.md), [`src-tauri/src/terminal/session_files.rs`](../terminal/session_files.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md)

## Lo que garantizan sus pruebas

4 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La ruta canonica cuelga de app data
- La ruta de datos e2e aisla el perfil solo con rutas absolutas
- La ruta heredada conserva el directorio de windows anterior
- La carpeta de sesion separa por pid
