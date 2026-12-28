# `src/lib/input-selection.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/input-selection.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Cortar o borrar una selección de la línea que se escribe: `promptInputStart` (dónde acaba el prompt), `columnAtTextIndex`/`contentEndColumn` (texto a celdas, caracteres anchos), `inputSelectionEdit` (flechas hasta el final de la selección y un DEL por carácter, solo dentro de lo escrito o tocando el cursor) y `selectionSearchText` (texto para «Buscar» del menú).

**Lo que dice el propio archivo:**

> Cortar o borrar una selección de la línea que se está escribiendo.
>
> xterm selecciona celdas de la pantalla, pero quien edita la línea es la
> shell (cmd, PSReadLine, readline, el REPL) con su propio cursor. Para quitar
> lo seleccionado se le mandan las teclas que pulsaría el usuario: flechas
> hasta el final de la selección y un retroceso por carácter. Se cuentan
> caracteres, no celdas, para que un emoji o un carácter CJK (dos celdas) no
> desplace la edición.
>
> Solo se edita si la selección cae dentro de lo escrito tras el prompt (por
> ejemplo `Hola, soy Romen` dentro de `echo "Hola, soy Romen"`) o si uno de
> sus extremos toca el cursor (programas sin prompt reconocible, como nano):
> así una selección del historial nunca se convierte en cientos de retrocesos.

*TypeScript · 127 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `BufferPoint` | interfaz | Posición en el búfer: columna (0, celdas) y fila absoluta (0). |
| `MAX_EDIT_KEYS` | constante | Tope de teclas por edición, como el de la selección editable anterior. |
| `comparePoints` | función | — |
| `promptInputStart` | función | Dónde empieza lo escrito tras un prompt conocido (índice en el texto de la línea), o `null` si la línea no empieza por un prompt reconocible. Son los mismos prompts que reconoce `isShellInputLine`: cmd (`C:\ruta>`), PowerShell (`PS C:\ruta> `), bash/zsh (`usuario@equipo:~$ `, `$ `, `# `) y los de starship u oh-my-zsh (`❯ `, `➜ `). |
| `columnAtTextIndex` | función | Columna (en celdas) del carácter número `index` del texto de una línea. La mitad derecha de un carácter ancho no cuenta como carácter. |
| `contentEndColumn` | función | Columna siguiente a la última celda con texto (0 si la línea está vacía). |
| `InputSelectionContext` | interfaz | — |
| `InputSelectionEdit` | interfaz | — |
| `inputSelectionEdit` | función | — |
| `selectionSearchText` | función | Lo seleccionado como texto de búsqueda: la primera línea con contenido, sin espacios a los lados y como mucho 200 caracteres. |

## Relaciones

**Usa:** [`src/lib/terminal-columns.ts`](terminal-columns.ts.md)

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`scripts/verify-test-surface.mjs`](../../scripts/verify-test-surface.mjs.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md)
