# WTerminal · Flujo: una orden interna (`:theme ocean`)

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Una orden interna

> Qué pasa cuando escribes una línea que empieza por `:` en una pestaña: por qué
> no llega a la shell, cómo se decide qué es y cómo se contesta en tu idioma.

## Lo que ve el usuario

1. Escribe `:theme ocean` en el prompt de cmd, PowerShell o bash, e Intro.
2. La línea desaparece del prompt y vuelve a aparecer, atenuada, encima de la
   respuesta: «Tema aplicado: Océano.»
3. Toda la aplicación cambia de tema; la shell no ha recibido nada (no sale
   «no se reconoce como un comando»).

## La cadena, paso a paso

| # | Dónde | Qué pasa |
|---|---|---|
| 1 | [`TerminalPane.svelte`](../referencia/codigo/src/components/TerminalPane.svelte.md) › `term.onData` | Mientras escribes, la pestaña lleva un **espejo** de la línea (`mirroredLine`). Al pulsar Intro con una línea que empieza por `:`, en vez de mandar el Intro a la shell llama a `runInternal(line)`. |
| 2 | `TerminalPane.svelte` › `runInternal` | Pregunta al backend si es una orden: `api.parseInternalCommand(line)` → `invoke('internal_command_parse')`. |
| 3 | [`internal_commands.rs`](../referencia/codigo/src-tauri/src/terminal/internal_commands.rs.md) › `parse` | Parser estricto: solo líneas completas que empiezan por `:` y un verbo conocido (`theme`, `panel`, `set`, `ui-scale`, `keys`…, con sus alias). Devuelve `{ action, argument }` o nada. **Si no es una orden, la línea se deja a la shell tal cual**: `echo :repl` o `:desconocido` llegan a la shell. |
| 4 | `TerminalPane.svelte` | Espera a que se haya pintado lo pendiente (`outputInputReady`), **borra lo escrito de la línea de la shell** carácter a carácter (también funciona en cmd, donde `Ctrl+U` no borra) y manda un Intro vacío para que la shell deje una fila de prompt estable. |
| 5 | `TerminalPane.svelte` › `configureTheme` | Busca el tema por id o por nombre en el idioma de la interfaz, calcula el cambio completo (`themePreferencePatch`: el id y sus colores) y lo guarda: `app.savePreferences(...)`, el mismo camino que Ajustes ([guardar un ajuste](guardar-un-ajuste.md)). |
| 6 | `TerminalPane.svelte` › `writeInternal` | Escribe la respuesta **directamente en xterm** (no en la shell), **en la fila del prompt vacío** que dejó el Intro del paso 4 (`internalOutputOnPromptRow`), para que no salgan dos prompts seguidos: primero repite la orden atenuada (`pendingInternalEcho`; con «Dejar a la vista la línea» encendido no hace falta, porque la orden sigue detrás de su prompt), luego el texto, sacado del catálogo con `app.t` / `translated` («Tema aplicado: {name}.» en el idioma de la interfaz). |
| 7 | `TerminalPane.svelte` › `flushInternalOutput` | Cuando xterm ha pintado la respuesta, desplaza esas filas al historial y devuelve el cursor a donde lo tiene ConPTY: si no, el siguiente eco de la shell sobrescribiría la respuesta. |

Algunas órdenes no contestan en xterm sino en la shell: `:help` y `:alias`
escriben `ayuda` (o `ayuda <sección>`) en la pestaña, y la ayuda la imprime el
alias que WTerminal le dejó a esa shell, generado por
[`aliases.rs`](../referencia/codigo/src-tauri/src/terminal/aliases.rs.md) ›
`build_help_topic_text` en el idioma de la interfaz.

## Las otras dos entradas

| Desde | Cómo llega al mismo parser |
|---|---|
| La paleta (`Ctrl+Shift+P`) | [`App.svelte`](../referencia/codigo/src/App.svelte.md) › `runPaletteEntry`: comprueba con el mismo `parseInternalCommand` que es una orden y la teclea en la pestaña activa (`submitToActiveTerminal`); desde ahí sigue el paso 1. Una línea que no es orden no se teclea («No es un comando interno. Prueba :help.»). |
| Una IA con `wterminal --ctl :theme ocean` | [`agent_control.rs`](../referencia/codigo/src-tauri/src/app/agent_control.rs.md) › `classify`: las órdenes `:` se escriben en una pestaña de shell libre, a la vista; `:set` que cambia algo pide permiso al usuario ([la IA maneja WTerminal](la-ia-maneja-wterminal.md)). |

## Diagrama

```mermaid
flowchart TD
    Intro["Intro con «:theme ocean»<br/>TerminalPane.svelte, term.onData"] --> Parse{"terminal/internal_commands.rs<br/>parse"}
    Parse -- "None: no es una orden interna<br/>(:desconocido, o :default-terminal fuera de Windows)" --> Shell["Va a la shell tal cual<br/>(y es la shell la que contesta)"]
    Parse -- "acción «theme», argumento «ocean»" --> Borra["Borra la línea de la shell<br/>y manda un Intro vacío"]
    Borra --> Arg{"¿argumento válido?"}
    Arg -- "no («ocean2»)" --> Lista["writeInternal: el error<br/>y cómo ver la lista (:theme list)"]
    Arg -- "sí" --> Hace["configureTheme<br/>app.savePreferences (la cola de Ajustes)"]
    Hace --> Responde["writeInternal: la orden atenuada<br/>y «Tema aplicado: Océano.» en el idioma activo (app.t)"]
    Lista --> Cursor
    Responde --> Cursor["flushInternalOutput:<br/>el cursor vuelve a donde lo tiene ConPTY"]
```

## Si algo falla

| Síntoma | Por qué |
|---|---|
| La shell dice «no se reconoce» | La línea no era una orden: un verbo mal escrito o argumentos que la orden no admite (`:repl` sin nombre, `:alias algo`). `:help internos` las lista. |
| No pasa nada en un REPL | En Python o Node la orden no se borra ni se ejecuta como código: se enseña la lista de órdenes internas en su lugar. |
| «[No se encontró el tema «x». Usa :theme list.]» | El id o el nombre no existe; `:theme list` los enseña con su id. |

## Qué lo prueba

- Rust: las pruebas de `internal_commands.rs` (reconoce el vocabulario, no secuestra órdenes de la shell, `:ui-scale` y `:keys`).
- E2E: `internal-commands` (cada orden tecleada y su respuesta), `internal-set` (`:set`), `command-palette` (las mismas desde la paleta, con el eco pegado al prompt).
- `verify-i18n`: ninguna respuesta de `writeInternal` puede llevar texto fuera del catálogo.

## Para profundizar

- [Órdenes internas y alias](../uso/ordenes-y-alias/README.md)
- [Diagrama: órdenes internas y su idioma](../arquitectura/diagramas/ordenes-internas-y-su-idioma.md)
