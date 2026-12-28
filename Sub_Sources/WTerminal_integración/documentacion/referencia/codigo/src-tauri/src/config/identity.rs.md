# `src-tauri/src/config/identity.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/identity.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Nombre WTerminal/LTerminal y metadatos por plataforma.

**Lo que dice el propio archivo:**

> Identidad visible y rutas propias por plataforma. Mantener esta decisión en
> un solo módulo evita que una build Linux herede accidentalmente la marca de
> Windows o que aparezcan nombres distintos en ventana, banner, logs y PTY.
>
> Port de `electron/main/appIdentity.js`.

*Rust · 81 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Identity` | estructura | — |
| `WINDOWS` | constante | — |
| `LINUX` | constante | — |
| `MACOS` | constante | — |
| `identity_for_platform` | función | Igual que `identityForPlatform`: cualquier plataforma desconocida cae en la identidad de Linux, no en la de Windows. |
| `current` | función | La identidad de la plataforma en la que se ha compilado el binario. |

## Relaciones

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/app/startup.rs`](../app/startup.rs.md), [`src-tauri/src/config/paths.rs`](paths.rs.md), [`src-tauri/src/config/single_file.rs`](single_file.rs.md), [`src-tauri/src/config/toolchain_store.rs`](toolchain_store.rs.md), [`src-tauri/src/platform/desktop_entry.rs`](../platform/desktop_entry.rs.md), [`src-tauri/src/platform/handoff_banner.rs`](../platform/handoff_banner.rs.md), [`src-tauri/src/platform/system_info.rs`](../platform/system_info.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md), [`src-tauri/src/updater/language_sources.rs`](../updater/language_sources.rs.md)

## Lo que garantizan sus pruebas

3 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Cada plataforma tiene su marca
- Una plataforma desconocida no hereda la marca de windows
- Solo linux declara archivo desktop
