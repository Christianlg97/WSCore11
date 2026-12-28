# `src/lib/full-screen-app.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/full-screen-app.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Modo pantalla completa de una pestaña: `fullScreenTransition` decide, a partir de los DECSET/DECRST que pasan por xterm, cuándo un programa usa la pantalla alternativa (`?1049`: Amp, OpenCode, vim) o la salida sincronizada en línea (`?2026`: Ink, es decir Claude Code o Gemini) y cuándo termina; las pestañas `ai:*` lo están siempre. En ese modo `TerminalPane` da a la PTY el ancho visible exacto (`pty_resize` con `exact`) en vez de la reserva de 1024 columnas de las shells, que hacía dibujar a esas IA fuera de la vista. En Windows también el REPL de Python (`environmentFullScreenReason`: la pestaña `lang:python` es `python-environment`; `isInteractivePythonCommandLine`: `python` o `py` sin script tecleado en el prompt de una shell es `python-command`, que termina al volver el prompt como `ai-command`), salvo que se apague `pythonReplVisibleWidth`; ver [Problemas conocidos](../../../../uso/problemas-conocidos/README.md#problemas-conocidos). El backend deja que esos entornos hereden el ancho exacto al sustituir a otro (`tabs.rs` `keeps_exact_width`). Al estrechar la ventana, `scheduleFullScreenRepaint` da a ConPTY una columna menos y luego el ancho real para que repinte la pantalla entera sin letras sueltas de la anterior; el vaciado de xterm y ese repintado van dentro de una actualización sincronizada (`?2026`), así que la pantalla en blanco de en medio no llega a verse (antes la caja de la IA parpadeaba un instante).

**Lo que dice el propio archivo:**

> Programas a pantalla completa dentro de una pestaña: las IA de terminal
> (Claude Code, Amp, Gemini, Codex, OpenCode…) y los clásicos (vim, htop,
> less). Dibujan para el ancho que anuncia la PTY, así que con la reserva de
> 1024 columnas de las shells pintaban fuera de la vista. Aquí se decide
> cuándo la pestaña debe usar el ancho visible (`TerminalPane.svelte`).
>
> La salida sincronizada (`ESC[?2026h`) NO sirve de señal: ConPTY envuelve
> en ella sus propios repintados, también los de una shell sin nada más.

*TypeScript · 152 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `FullScreenAppReason` | tipo | Por qué la pestaña está en modo pantalla completa. |
| `endsWithShellPrompt` | función | Órdenes tecleadas que terminan cuando la shell vuelve a su prompt. |
| `FULL_SCREEN_MIN_COLS` | constante | Columnas mínimas en este modo: menos no deja dibujar ni una caja. |
| `AI_COMMAND_MIN_MS` | constante | Tras teclear una IA, cuánto se espera antes de aceptar que el prompt que se ve es el de vuelta (y no la propia línea recién enviada). |
| `isAiEnvironmentId` | función | — |
| `aiCommandName` | función | La IA de terminal que abre la orden enviada, o `null`: su primera palabra, sin comillas, ruta ni extensión (`claude`, `& 'C:\…\amp.cmd'`, `.\codex.exe`). Coincide con el id de su entorno (`ai:<nombre>`). |
| `isAiCommandLine` | función | — |
| `EnvironmentWidthOptions` | interfaz | Cuándo debe una pestaña usar el ancho visible solo por su entorno. |
| `environmentFullScreenReason` | función | El modo pantalla completa que impone el entorno de la pestaña, o `null` si es una shell normal (con la reserva horizontal). |
| `isInteractivePythonCommandLine` | función | La orden abre el REPL interactivo de Python: `python`, `py -3.12`, `python3 -q`, `python -i script.py`. No un script, `-c` ni `-m` (`python -m pip install …`), que imprimen y vuelven a la shell. |
| `flattenCsiParams` | función | Los parámetros de una secuencia CSI tal y como los entrega xterm (`(number \| number[])[]`), aplanados. |
| `fullScreenTransition` | función | El estado tras un DECSET (`set = true`, `ESC[?…h`) o DECRST (`ESC[?…l`). Devuelve `undefined` si la secuencia no cambia nada. Una IA o Python (pestaña u orden tecleada) manda sobre la pantalla alternativa que use por dentro. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md)
