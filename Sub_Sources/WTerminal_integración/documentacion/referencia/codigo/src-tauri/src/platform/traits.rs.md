# `src-tauri/src/platform/traits.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/traits.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Contratos de operaciones dependientes de plataforma.

*Rust · 34 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `ProcessPlatform` | trait | Capacidades mínimas que el backend necesita para crear procesos del host. |
| `PathPlatform` | trait | Operaciones de PATH cuya implementación depende del sistema operativo. La caché y la actualización del entorno del proceso permanecen en el dominio `path_env`, porque son política compartida y no mecanismo del SO. |
| `HostPlatform` | trait | — |

## Relaciones

**Lo usan:** [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/environments/android.rs`](../environments/android.rs.md), [`src-tauri/src/environments/docker.rs`](../environments/docker.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/lib.rs`](../lib.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/platform/default_terminal.rs`](default_terminal.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/scripts/launch.rs`](../scripts/launch.rs.md), [`src-tauri/src/scripts/pins.rs`](../scripts/pins.rs.md), [`src-tauri/src/scripts/types.rs`](../scripts/types.rs.md), [`src-tauri/src/terminal/handoff.rs`](../terminal/handoff.rs.md), [`src-tauri/src/terminal/pty.rs`](../terminal/pty.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md), [`src-tauri/src/terminal/shell_paths.rs`](../terminal/shell_paths.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md), [`src-tauri/src/updater/language_sources.rs`](../updater/language_sources.rs.md), [`src-tauri/src/updater/package_updates.rs`](../updater/package_updates.rs.md), [`src-tauri/src/updater/self_update.rs`](../updater/self_update.rs.md)
