# `src-tauri/src/terminal/handoff.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/handoff.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): El traspaso de consolas (11-12): abrir las tuberías VT que manda el sistema (`open_console`, por nombre o handles duplicados), la señal de tamaño de conpty (`PTY_SIGNAL_RESIZE_WINDOW`), la pestaña como programa (`adopted_environment`) y el lado del sistema en pequeño (`PseudoConsoleHost`, `launch` = `wterminal handoff-launch`), con el `conpty.dll` de WTerminal y handles estándar inválidos para que el programa no herede los de quien lanza. La sesión la hace `pty::adopt` y la pestaña `TabManager::create_adopted_tab`.

**Lo que dice el propio archivo:**

> El traspaso de consolas (handoff, 11-12): WTerminal como terminal
> predeterminada.
>
> En Windows 11, cuando un programa de consola arranca sin terminal, el
> host de consola (conhost u OpenConsole) puede pasarle la sesión a otra
> terminal: la llama por COM (`ITerminalHandoff::EstablishPtyHandoff`) con
> las tuberías VT de esa consola (entrada, salida y señales), un handle de
> referencia y el proceso cliente. La terminal solo tiene que pintar lo que
> sale, escribir lo que se teclea y avisar del tamaño. Eso es lo que hace
> aquí WTerminal, sea quien sea el que le traspasa la consola:
>
> - [`open_console`] abre las tuberías que llegan por la tubería de control
>   (`wterminal adopt`, acción `adopt`): por nombre o como handles ya
>   duplicados dentro de WTerminal;
> - `pty::adopt` las convierte en la sesión de una pestaña, como ConPTY;
> - [`resize_signal`] escribe el cambio de tamaño con el mismo formato que
>   `ResizePseudoConsole` usa con conhost (`PTY_SIGNAL_RESIZE_WINDOW`);
> - [`launch`] (`wterminal handoff-launch -- <orden>`) es el lado del
>   sistema hecho en pequeño: crea una pseudoconsola, arranca la orden en
>   ella y se la traspasa a WTerminal. Sirve de ejemplo exacto para la parte
>   de Windows (WinSlim) y de prueba de extremo a extremo.
>
> Lo que NO hace WTerminal es registrarse como servidor COM de
> `ITerminalHandoff`: hace falta el proxy/stub MIDL de esa interfaz y el
> registro de la delegación de conhost, que es la parte del sistema.
> documentacion/sistema/integracion-con-windows/ dice cómo se conecta.

*Rust · 705 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PTY_SIGNAL_RESIZE_WINDOW` | constante | `PTY_SIGNAL_RESIZE_WINDOW` de conpty: el código y luego ancho y alto, tres `u16` en little-endian. |
| `ADOPTED_ENV_ID` | constante | El id con el que se ve una consola traspasada en el selector. |
| `resize_signal` | función | El paquete de cambio de tamaño de la tubería de señales. |
| `parse_resize_signal` | función | Lee un paquete de señales (para el lado que tiene la pseudoconsola). |
| `adopted_environment` | función | La pestaña de una consola traspasada: no es una shell de WTerminal (sin alias, banner ni script de inicio), así que va como un programa. |
| `AdoptedConsole` | estructura | Las tuberías ya abiertas de una consola traspasada. |
| `open_console` | función | Abre lo que manda el sistema para traspasar una consola. |
| `open_console` | función | — |
| `wait_for_process` | función | Espera a que termine el proceso cliente y devuelve su código. |
| `wait_for_process` | función | — |
| `process_exe` | función | La ruta del ejecutable de un proceso vivo. |
| `process_exe` | función | — |
| `HandoffPipes` | estructura | Los nombres de las tuberías de un traspaso hecho por [`launch`]. |
| `HandoffPipes::unique` | función | Nombres únicos por proceso y por traspaso. |
| `HandoffPipes::adopt_request` | función | La petición `adopt` que le corresponde. |
| `prepare` | función | Paso 1: crea las tuberías (el sistema es su servidor). |
| `start` | función | Paso 3, cuando WTerminal ya abrió sus extremos: crea la pseudoconsola sobre ellas y arranca `command` dentro. |
| `wait` | función | Espera al programa y devuelve su código. |
| `launch` | función | `wterminal handoff-launch -- <orden>`: lo que haría el sistema. Crea las tuberías, le pide a la WTerminal abierta que las adopte (`adopt`), arranca la orden en una pseudoconsola sobre ellas y espera. Devuelve el código de salida de la orden (o el del contrato si no se pudo traspasar). |

## Relaciones

**Usa:** [`src-tauri/src/app/external_open.rs`](../app/external_open.rs.md), [`src-tauri/src/app/open_contract.rs`](../app/open_contract.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md), [`src-tauri/src/terminal/pty.rs`](pty.rs.md), [`src-tauri/src/terminal/stream.rs`](stream.rs.md)

**Lo usan:** [`src-tauri/src/app/external_open.rs`](../app/external_open.rs.md), [`src-tauri/src/platform/handoff_banner.rs`](../platform/handoff_banner.rs.md), [`src-tauri/src/platform/windows/handoff_server.rs`](../platform/windows/handoff_server.rs.md), [`src-tauri/src/terminal/pty.rs`](pty.rs.md), [`src-tauri/src/terminal/tabs.rs`](tabs.rs.md)

## Lo que garantizan sus pruebas

4 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La senal de tamano es la de conpty
- La consola traspasada es un programa y no una shell
- Una consola de verdad se traspasa a una sesion de pestana
- Cada traspaso tiene sus tuberias
