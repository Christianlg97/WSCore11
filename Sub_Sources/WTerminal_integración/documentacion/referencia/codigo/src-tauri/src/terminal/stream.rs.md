# `src-tauri/src/terminal/stream.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/stream.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Decodificación UTF-8 incremental, separación de clear y eventos PTY.

**Lo que dice el propio archivo:**

> De bytes crudos del pty a eventos para el frontend.
>
> Dos pasos, los dos con estado entre lecturas:
>
> 1. `Utf8Decoder` — el pty entrega bytes y una lectura puede cortar un
>    carácter multibyte por la mitad. node-pty resolvía esto con el
>    `StringDecoder` de Node; aquí se retienen los bytes incompletos hasta
>    que llega el resto. Sin esto, una `ñ` a caballo entre dos lecturas
>    llegaba al xterm como dos rombos.
>
> 2. `ClearSplitter` — port de `splitOnClearMarker` de `main.js`: separa de
>    la salida el marcador de limpieza que la shell emite como cambio de
>    título (ver `CLEAR_MARKER` en aliasProfiles.js).

*Rust · 271 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `CLEAR_MARKER` | constante | El aviso de limpieza viaja como título (OSC 0) porque ConPTY no reenvía la salida tal cual, sino el resultado de repintar su buffer: un `echo` borrado por el `cls` inmediatamente posterior se pierde por el camino. Los cambios de título sí llegan siempre. El sufijo aleatorio garantiza que cada limpieza sea un título distinto (uno repetido no generaría evento). |
| `PtyEvent` | enumeración | — |
| `Utf8Decoder` | estructura | Decodificador UTF-8 incremental sobre un flujo de bytes. |
| `Utf8Decoder::new` | función | — |
| `Utf8Decoder::push` | función | — |
| `ClearSplitter` | estructura | Separa los marcadores de limpieza del texto, conservando el orden exacto entre texto -> clear -> texto. |
| `ClearSplitter::new` | función | — |
| `ClearSplitter::reset` | función | — |
| `ClearSplitter::push` | función | — |

## Relaciones

**Lo usan:** [`src-tauri/src/environments/agent_chat.rs`](../environments/agent_chat.rs.md), [`src-tauri/src/lib.rs`](../lib.rs.md), [`src-tauri/src/terminal/aliases.rs`](aliases.rs.md), [`src-tauri/src/terminal/handoff.rs`](handoff.rs.md), [`src-tauri/src/terminal/pty.rs`](pty.rs.md), [`src-tauri/src/terminal/tabs.rs`](tabs.rs.md)

## Lo que garantizan sus pruebas

12 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Un caracter partido entre dos lecturas se recompone
- El texto ascii pasa intacto
- Los bytes invalidos no bloquean el flujo
- Un emoji partido en tres trozos se recompone
- Sin marcador todo es texto
- El marcador se saca de la salida
- Un titulo normal no se confunde con una limpieza
- Un osc partido entre dos lecturas se retiene hasta cerrarse
- El terminador st tambien cierra el marcador
- Un escape suelto no retiene la salida indefinidamente
- Dos limpiezas seguidas dan dos eventos
- Reset olvida lo retenido al reemplazar el pty
