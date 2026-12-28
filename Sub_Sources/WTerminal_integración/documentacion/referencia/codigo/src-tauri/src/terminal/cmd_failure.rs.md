# `src-tauri/src/terminal/cmd_failure.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/cmd_failure.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Órdenes fallidas en cmd, que no da código en su marca `D`: `cmd_not_found_text` lee una vez de `cmd.exe` (como datos, `FormatMessageW`) el mensaje 9009, «… no se reconoce como un comando interno o externo» en el idioma de Windows, y devuelve su parte fija. El frontend la busca en la salida (`inferCmdExitCode` de `command-marks.ts`).

**Lo que dice el propio archivo:**

> Órdenes fallidas en cmd.
>
> cmd no puede dar el código de salida en su prompt: su marca OSC 133 `D` va
> sin código, así que la pestaña nunca sabía si una orden había fallado (ni
> marca roja ni modo consejero). Para el caso más común, una orden que no
> existe (`epo` en vez de `echo`), cmd escribe siempre el mismo mensaje de
> Windows: el número 9009 de `cmd.exe`, en el idioma del sistema
> («"%1" no se reconoce como un comando interno o externo, …» en español).
> Ese número es además el código que deja en `ERRORLEVEL`.
>
> Aquí se lee ese texto del propio Windows, una sola vez, y la pestaña lo busca
> en la salida de cada orden de cmd (`src/lib/command-marks.ts`,
> `inferCmdExitCode`). Leerlo del sistema, y no de una lista fija, vale para
> cualquier idioma de Windows.

*Rust · 161 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `cmd_not_found_text` | `—` | `cmdNotFoundText` | [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md) | La parte fija del mensaje de cmd para una orden que no existe, sin el nombre de la orden; en español, `" no se reconoce como un comando interno o externo,`. `None` fuera de Windows o si el sistema no la da: entonces nada cambia. |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `NOT_FOUND_CODE` | constante | El código que deja cmd en `ERRORLEVEL` cuando la orden no existe; es también el número del mensaje en `cmd.exe`. |

## Lo que garantizan sus pruebas

3 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Se queda con lo que va pegado al nombre de la orden
- Sin texto suficiente no hay nada que buscar
- El texto de windows es el que escribe cmd
