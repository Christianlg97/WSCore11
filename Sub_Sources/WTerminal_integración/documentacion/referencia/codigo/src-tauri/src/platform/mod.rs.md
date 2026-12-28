# `src-tauri/src/platform/mod.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/mod.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Selección de implementación de host por sistema.

**Lo que dice el propio archivo:**

> Frontera entre el backend compartido y las operaciones del sistema host.
>
> Los módulos de negocio no deben decidir cómo se comporta Windows o Linux:
> llaman a esta fachada y la selección se resuelve una sola vez al compilar.

*Rust · 137 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `host` | función | — |
| `UNINSTALL_CLEANUP_ARG` | constante | Argumento con el que el desinstalador NSIS llama a `wterminal.exe` antes de borrar el programa (`windows/installer-hooks.nsh`). |
| `UNINSTALL_DELETE_STORE_ARG` | constante | Lo añade el desinstalador con lo marcado de la carpeta propia detrás (`cache,ia,`): solo entonces se quitan del entorno las herramientas de lo que se borra. |
| `uninstall_cleanup` | función | Deshace lo que WTerminal registró por su cuenta en el perfil del usuario y que el desinstalador de Tauri no conoce: su carpeta y las `bin` de las herramientas en el PATH de HKCU (solo las que añadió él), los menús «Abrir con WTerminal», App Paths y el protocolo `wterminal://`, y la marca RUNASADMIN. Sin esto, tras desinstalar quedaban entradas apuntando a un ejecutable que ya no existe. Lo que registró otra copia que sigue existiendo (un portable) se queda como está. Olvida también lo aplicado de la página de componentes del instalador (`first_run::forget_applied`). No toca ajustes ni la carpeta propia: eso lo deciden las casillas del desinstalador. Devuelve el código de salida (0 si todo fue bien). |

## Relaciones

**Lo usan:** [`src-tauri/src/app/agent_control.rs`](../app/agent_control.rs.md), [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/app/external_open.rs`](../app/external_open.rs.md), [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/app/startup.rs`](../app/startup.rs.md), [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/environments/android.rs`](../environments/android.rs.md), [`src-tauri/src/environments/docker.rs`](../environments/docker.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/lib.rs`](../lib.rs.md), [`src-tauri/src/packages/actions.rs`](../packages/actions.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/platform/default_terminal.rs`](default_terminal.rs.md), [`src-tauri/src/platform/script_associations.rs`](script_associations.rs.md), [`src-tauri/src/platform/windows/handoff_server.rs`](windows/handoff_server.rs.md), [`src-tauri/src/platform/windows_shell_extras.rs`](windows_shell_extras.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/scripts/launch.rs`](../scripts/launch.rs.md), [`src-tauri/src/scripts/pins.rs`](../scripts/pins.rs.md), [`src-tauri/src/scripts/runners/tests.rs`](../scripts/runners/tests.rs.md), [`src-tauri/src/scripts/scan.rs`](../scripts/scan.rs.md), [`src-tauri/src/scripts/types.rs`](../scripts/types.rs.md), [`src-tauri/src/system/virtualization.rs`](../system/virtualization.rs.md), [`src-tauri/src/terminal/handoff.rs`](../terminal/handoff.rs.md), [`src-tauri/src/terminal/links.rs`](../terminal/links.rs.md), [`src-tauri/src/terminal/pty.rs`](../terminal/pty.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md), [`src-tauri/src/terminal/shell_paths.rs`](../terminal/shell_paths.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md), [`src-tauri/src/updater/commands.rs`](../updater/commands.rs.md), [`src-tauri/src/updater/language_sources.rs`](../updater/language_sources.rs.md), [`src-tauri/src/updater/package_updates.rs`](../updater/package_updates.rs.md), [`src-tauri/src/updater/self_update.rs`](../updater/self_update.rs.md)
