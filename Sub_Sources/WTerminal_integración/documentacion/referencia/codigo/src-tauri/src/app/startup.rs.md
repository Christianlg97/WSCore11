# `src-tauri/src/app/startup.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/app/startup.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): El turno para abrir la ventana cuando arrancan varias WTerminal a la vez (`take_turn`: comparten el proceso de WebView2). Lo que se hace después de enseñar la ventana, en un solo hilo y en orden: lo elegido en el instalador, los menús y las extensiones del Explorador, la terminal predeterminada y la limpieza. Al cerrar se espera a que no quede a medias.

**Lo que dice el propio archivo:**

> El turno para abrir la ventana ([`take_turn`]) y lo que se hace después de
> enseñarla: apuntar WTerminal en Windows
> (menús, extensiones, terminal predeterminada) y la limpieza. Nada de eso hace
> falta para la primera pestaña, y en el primer arranque son cientos de valores
> del registro. Va en un solo hilo y en orden: lo elegido en el instalador manda
> sobre lo de fábrica.

*Rust · 251 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `window_shown` | función | La ventana ya se ve. |
| `take_turn` | función | Las ventanas de WTerminal comparten el proceso de WebView2. Si dos lo arrancan a la vez, a veces una no carga nunca la interfaz y se queda sin enseñar la ventana: aquí se abren de una en una. Devuelve si hubo que esperar a otra, que entonces ya puede atender la petición. |
| `finish` | función | Al cerrar: lo de Windows se termina de apuntar, para no dejarlo a medias. |
| `schedule` | función | Deja programado lo que va después de la ventana, con lo que se eligió en el instalador si todavía no se ha aplicado. |

## Relaciones

**Usa:** [`src-tauri/src/config/identity.rs`](../config/identity.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/platform/default_terminal.rs`](../platform/default_terminal.rs.md), [`src-tauri/src/platform/first_run.rs`](../platform/first_run.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/shell_startup_legacy.rs`](../platform/shell_startup_legacy.rs.md), [`src-tauri/src/platform/windows_integration.rs`](../platform/windows_integration.rs.md), [`src-tauri/src/scripts/runners.rs`](../scripts/runners.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](commands.rs.md)

## Lo que garantizan sus pruebas

3 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Quien espera un paso sigue en cuanto llega
- Dos ventanas se abren por turnos
- El turno nunca impide arrancar
