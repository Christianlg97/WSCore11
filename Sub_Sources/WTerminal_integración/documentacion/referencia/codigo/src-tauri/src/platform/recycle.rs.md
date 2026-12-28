# `src-tauri/src/platform/recycle.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/recycle.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Envío a papelera del sistema.

**Lo que dice el propio archivo:**

> Enviar a la papelera del sistema.
>
> En la versión Electron esto lo hacía `shell.trashItem`. El equivalente
> natural en Rust sería el crate `trash`, pero sus versiones 4 y 5 no
> compilan con el toolchain de este proyecto (un error dentro de su binding
> de Windows), así que se hace con lo que cada sistema ya trae:
>
>   - Windows: el método de VisualBasic que expone PowerShell, que es la vía
>     documentada para reciclar desde un script y respeta la configuración de
>     la papelera del usuario.
>   - Linux: `gio trash`, presente en cualquier escritorio con GLib, y si no
>     está, la especificación freedesktop escrita a mano.
>   - macOS: Finder vía `osascript`.
>
> Borrar de verdad no es una opción: el explorador ofrece "enviar a la
> papelera" justamente porque es reversible desde el propio sistema.

*Rust · 191 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `send_to_trash` | función | — |

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md)

**Lo usan:** [`src-tauri/src/explorer/mod.rs`](../explorer/mod.rs.md)

## Lo que garantizan sus pruebas

4 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Una ruta que no existe se rechaza sin tocar el sistema
- La comilla simple no rompe el literal de powershell
- La ruta del trashinfo va codificada
- En la papelera dos archivos del mismo nombre no se pisan
