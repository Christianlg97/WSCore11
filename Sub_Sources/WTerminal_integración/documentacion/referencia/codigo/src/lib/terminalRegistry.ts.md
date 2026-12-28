# `src/lib/terminalRegistry.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/terminalRegistry.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Relación `tabId → Terminal` que usa el listener único de `App.svelte`, y `tabId → TerminalControls` (`openSearch`, `saveOutput`, `copyLastOutput`, `jumpToCommand`, `submitLine`, `insertLine`) que cada `TerminalPane` registra para la paleta de comandos y la búsqueda en las órdenes escritas. `submitLine` teclea con `term.input` (la ruta de `onData`, nunca escribe en xterm) y rechaza sin tocar nada si la shell no está lista (`not-ready`), hay un programa a pantalla completa o ningún prompt (`busy`) o la línea tiene texto sin enviar (`draft`).

**Lo que dice el propio archivo:**

> Los xterm vivos, por pestaña.
>
> Los eventos del pty llegan a un único sitio (App.svelte se suscribe una vez,
> no un componente por pestaña) y hay que encaminarlos al xterm correcto. Un
> registro plano es más simple que pasar callbacks hacia arriba, y además
> permite que la salida que llegue justo entre el `close` de una pestaña y la
> destrucción de su componente no vaya a parar a ninguna parte.

*TypeScript · 170 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `registerTerminal` | función | — |
| `unregisterTerminal` | función | — |
| `getTerminal` | función | — |
| `bufferText` | función | Cada línea en la suya y las filas de una línea partida unidas. |
| `outputFileName` | función | Nombre propuesto al guardar la salida: el de la pestaña sin los caracteres que Windows no admite en un archivo, y la fecha para no pisar otro anterior. |
| `registerInputState` | función | — |
| `unregisterInputState` | función | — |
| `TerminalLineRejection` | tipo | Por qué una pestaña no aceptó una orden de la paleta de comandos. |
| `TerminalControls` | interfaz | Lo que la paleta de comandos puede pedir a una pestaña sin escribir en su xterm. Cada TerminalPane registra sus propias funciones al montarse. |
| `registerTerminalControls` | función | — |
| `unregisterTerminalControls` | función | — |
| `getTerminalControls` | función | — |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/App.svelte`](../App.svelte.md), [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md), [`src/components/CommandPalette.svelte`](../components/CommandPalette.svelte.md), [`src/components/HistorySearch.svelte`](../components/HistorySearch.svelte.md), [`src/components/TabBar.svelte`](../components/TabBar.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md)
