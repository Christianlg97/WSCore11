# `src-tauri/src/platform/handoff_banner.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/handoff_banner.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): El banner en las consolas traspasadas: qué ejecutables son shells y cómo se escribe en su consola antes de su primera línea, sin tocar sus archivos de arranque.

**Lo que dice el propio archivo:**

> El banner de WTerminal en las consolas que Windows le traspasa.
>
> Anteponerlo a la salida no sirve: OpenConsole coloca parte del texto en
> posiciones absolutas y lo pisaría. Lo escribe el servidor de traspaso en la
> propia consola, conectándose a ella como un programa más, en cuanto se
> conecta la shell y antes de su primera línea. Si `cmd` se adelanta, se pone por
> encima de lo que haya escrito; si se adelanta otra shell, no se escribe. Ni las
> shells ni sus archivos de arranque se tocan.
>
> La shell escribe cuando quiere, también mientras se escribe el banner. Por eso
> nada de lo que se hace aquí vacía la pantalla ni supone dónde está el cursor.
>
> Solo lo llevan las shells: los demás programas (python, ping), no.

*Rust · 1342 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `shell_label` | función | Cómo se llama una shell en el banner, por el nombre de su ejecutable; nada si no es una shell. |
| `wanted` | función | La shell que lleva banner al traspasar la consola de `process`: si lo es y el usuario no lo ha quitado en Ajustes. |
| `prepare` | función | — |
| `greet` | función | Lo escribe en la consola de `pid`. Devuelve cuántas veces hubo que rehacerlo, o nada si no hay banner porque la shell se adelantó. Con cmd se pone por encima: de dónde está su cursor se ocupa la consola. Los editores de línea de las demás (PSReadLine, reedline) recuerdan la fila de su prompt y moverla los descolocaría. Este proceso no puede tener consola propia. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`handoffBanner`, `showSystemBanner`

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/identity.rs`](../config/identity.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/packages/actions.rs`](../packages/actions.rs.md), [`src-tauri/src/system/mod.rs`](../system/mod.rs.md), [`src-tauri/src/terminal/handoff.rs`](../terminal/handoff.rs.md)

**Lo usan:** [`src-tauri/src/platform/windows/handoff_server.rs`](windows/handoff_server.rs.md)

## Lo que garantizan sus pruebas

21 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Servidor que escribe el banner
- El banner va antes de lo que escribe la shell
- El banner nunca queda detras de una shell rapida
- Shells rapidas con el equipo cargado
- Muchas shells rapidas
- Arreglar el banner no pisa lo que escribe la shell
- Arreglar con la shell escribiendo
- El banner entra por encima de una shell que ya espera
- Banner con cmd en su prompt
- La shell nunca se queda con los modos apagados
- Escribir con los modos apagados
- Lo que escribe la shell no se pierde nunca
- Escribir a la vez que la shell
- Si la shell cambia el modo no quedan codigos a la vista
- Escribir con el modo cambiando
- Con todo preparado el texto sale al momento
- Con un programa ya en marcha no se escribe nada
- Si el programa ya ha terminado no se espera
- Conectarse a un programa terminado
- Solo las shells llevan banner
- Toda shell que ofrece wterminal es una shell
