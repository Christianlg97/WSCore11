# `src/lib/command-marks.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/command-marks.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Marcas OSC 133, puro para probarlo en Node: `CommandTracker` (qué es una orden, cómo acabó y cuánto tardó; `appCommand` apunta la orden que escribe un botón, que la pestaña no ve teclear, y si no hay prompt libre la ata al siguiente, como mucho 15 s después), `failureLine` (la fila de la marca de fallo: la de lo escrito), `outputRange`, `formatDuration` e `inferCmdExitCode` (en cmd, 9009 si la salida lleva el mensaje de Windows de orden que no existe).

**Lo que dice el propio archivo:**

> Marcas OSC 133: dónde empieza cada orden, dónde acaba su salida y cómo terminó.
>
> La shell escribe `A` al empezar el prompt, `B` al acabarlo, `C` cuando la
> orden empieza a correr y `D;código` cuando termina. Las marcas se leen dentro
> de xterm porque así caen en la fila exacta: el evento del backend llega por
> otro canal y su posición en el búfer ya no se puede saber.
>
> Una shell que no las emite no hace pasar nada por aquí y la terminal se
> comporta igual que siempre. El módulo es puro (solo importa tipos) para
> poder probarlo en Node con `scripts/test-frontend-logic.mjs`.

*TypeScript · 258 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `LineMark` | interfaz | Lo que usa de un `IMarker` de xterm: se mueve solo al entrar más salida. |
| `CommandRecord` | interfaz | — |
| `parseExitCode` | función | — |
| `CMD_NOT_FOUND_CODE` | constante | El código que deja cmd cuando la orden no existe. |
| `inferCmdExitCode` | función | cmd no da el código de salida en su marca `D`. Si la salida de la orden lleva el texto de Windows para «no se reconoce como un comando…» (leído del sistema en su idioma), la orden falló con 9009, como haría `ERRORLEVEL`. Se compara sin espacios: la terminal parte las filas largas y, si parte justo en un espacio, ese espacio se pierde al leer el búfer. |
| `CommandTracker` | clase | — |
| `failureLine` | función | La fila donde se pinta la marca de una orden fallida: la de lo escrito. Con un prompt de varias filas (el de Git Bash empieza con un salto de línea) `A` cae en la fila en blanco de encima, lejos de la orden. |
| `outputRange` | función | Filas `[inicio, fin]` de la salida, o null si la orden no escribió nada. Sin marca `C`, la salida empieza tras la última fila de la línea escrita. |
| `formatDuration` | función | «820 ms», «4,2 s» o «3 min 12 s», con el separador decimal del idioma. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md)
