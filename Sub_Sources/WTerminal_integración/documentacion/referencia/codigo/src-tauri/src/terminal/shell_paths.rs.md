# `src-tauri/src/terminal/shell_paths.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/shell_paths.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Ubicación de ejecutables de shells.

**Lo que dice el propio archivo:**

> Traducción de rutas del host a lo que ve cada shell.
>
> Port de los ayudantes `toMsysPath` / `toWslPath` / `unixPathFor` de
> `electron/main/scriptLauncher.js`. Viven aparte porque los usan tanto la
> inicialización de las shells como el lanzador de scripts.

*Rust · 123 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `to_msys_path` | función | `C:\proyectos\app` -> `/c/proyectos/app` (Git Bash y MSYS). |
| `to_wsl_path` | función | `C:\proyectos\app` -> `/mnt/c/proyectos/app`, y `\\wsl$\Ubuntu\home\ana` -> `/home/ana` (dentro de la distro esa ruta ya es local). |
| `unix_path_for` | función | La ruta tal y como hay que escribirla dentro de esta shell. |

## Relaciones

**Usa:** [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md)

**Lo usan:** [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md), [`src-tauri/src/scripts/launch.rs`](../scripts/launch.rs.md), [`src-tauri/src/scripts/runners.rs`](../scripts/runners.rs.md), [`src-tauri/src/terminal/aliases.rs`](aliases.rs.md), [`src-tauri/src/terminal/console_ui.rs`](console_ui.rs.md)

## Lo que garantizan sus pruebas

7 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Una unidad de windows se traduce al estilo msys
- Una unidad de windows se traduce al estilo wsl
- Una ruta que no es de windows se deja igual
- El recurso de red de wsl vuelve a ser una ruta interna
- Otro recurso de red no se confunde con wsl
- En un contenedor la ruta del host se deja intacta
- Cada transporte elige su traduccion
