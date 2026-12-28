# `src/lib/terminal-columns.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/terminal-columns.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Cálculo de columnas de reserva, entrada y salida visible; reconoce el prompt (`isShellInputLine`) y el título del último banner (`bannerTitleRow`): con un prompt por debajo del título, la pestaña acepta teclas (`terminalStartupReady` en `TerminalPane.svelte`), sin mirar textos que cambian con el idioma o se ocultan.

*TypeScript · 253 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `TerminalRowWidth` | interfaz | — |
| `TerminalBufferCell` | interfaz | — |
| `TerminalBufferLine` | interfaz | — |
| `isShellInputLine` | función | Recogniza prompts comunes para no confundir el eco del comando con salida. |
| `bannerTitleRow` | función | La fila del último banner, por su título («WTerminal 1.0.0», quizá con el margen de la imagen), o -1. El nombre suelto no basta: también puede estar en la ruta del prompt (`C:\\WTerminal Projects>`). |
| `requiredTerminalColumns` | función | Calcula las columnas mínimas que necesita la rejilla en este momento: el viewport, el contenido lógico que sigue visible y cualquier reserva explícita para la línea que el usuario está editando. El scrollback que ya no se ve no participa, de modo que una ayuda larga no deja la PTY ancha. |
| `inputReservationColumns` | función | Reserva las columnas necesarias para la línea que se está editando y para el margen que el llamador pida. El margen corto sirve para teclas normales; una línea pegada puede pasar su longitud completa como `lookahead` cuando necesita llegar al Enter sin que ConPTY la reenvuelva. La reserva se libera al terminar la salida, así que no convierte el scrollback en ancho fijo. |
| `occupiedTerminalColumns` | función | Devuelve las columnas ocupadas por el contenido visible de una fila. `String.length` cuenta unidades UTF-16, no celdas de terminal: por ejemplo, un carácter CJK ocupa dos columnas aunque su longitud sea uno. Se ignoran espacios finales como en `translateToString(true)` y se limita la lectura a las columnas actuales, ya que xterm puede conservar celdas tras un resize. |
| `SCROLLBACK_CELL_BUDGET` | constante | Celdas que puede ocupar el historial de xterm. xterm guarda cada fila al ancho de la rejilla (tres enteros de 32 bits por celda), y la reserva horizontal llega a 16384 columnas con una línea de miles de caracteres: con 5000 líneas eran cerca de 1 GB por búfer, cada cambio de ancho lo rehacía y la interfaz se quedaba sin memoria («Out of Memory» de WebView2) compilando con cargo en modo detallado, cuyas órdenes de rustc ocupan miles de columnas (28-11, VM nueva). 20M celdas son unos 240 MB: las 10000 líneas de fábrica caben enteras hasta 2048 columnas. Con 40M (480 MB) el renderer seguía llegando a 2,9 GB: cada cambio de ancho tiene a la vez el búfer viejo y el nuevo, y el ancho oscila mientras compila. |
| `MIN_WIDE_SCROLLBACK` | constante | Lo mínimo que se conserva aunque la rejilla sea enorme. |
| `scrollbackForColumns` | función | El historial para una rejilla de `columns`: el que pidió el usuario mientras quepa en el presupuesto, y menos cuanto más ancha sea. Con la rejilla de siempre (1024 columnas) se conservan las 10000 líneas de fábrica; con la reserva de entrada de 4096, 5120. |
| `withoutTerminalControls` | función | El texto de un bloque de salida, sin secuencias de escape ni controles. |
| `OutputLineCarry` | interfaz | La línea lógica que un bloque de salida deja a medias para el siguiente. |
| `EMPTY_OUTPUT_LINE` | constante | — |
| `measureOutputChunk` | función | La línea más ancha de un bloque de salida tal como llega de la PTY, contando la que dejó a medias el bloque anterior. Los espacios finales no ocupan: zsh (`PROMPT_SP`) rellena la fila entera antes de cada prompt, y si ConPTY partía esos espacios en dos bloques, el segundo los contaba y salía una barra horizontal vacía. Los movimientos del cursor sí cuentan: zsh-syntax-highlighting repinta lo tecleado volviendo atrás (`CSI n D`) y saltando al final (`CSI n C`), y si se quitaban sin mover la columna, cada repintado sumaba la línea otra vez y también salía la barra. |
| `longestVisibleLogicalLineWidth` | función | Mide el ancho lógico máximo que realmente se ve en la ventana de xterm. Las filas blandamente envueltas se reconstruyen como una sola línea, pero el scrollback lejano no puede mantener la PTY artificialmente ancha. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/lib/input-selection.ts`](input-selection.ts.md)
