# `src/lib/terminal-prompt.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/terminal-prompt.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Reconocimiento de prompt y señales de disponibilidad de REPL.

**Lo que dice el propio archivo:**

> Lenguaje de un entorno REPL: `lang:tcl`, `plugin:lang:tcl` y los de WSL
> (`wsl:Ubuntu:lang:tcl`) dan `tcl`. Antes solo se quitaba un `lang:` inicial y
> los REPL de WSL no reconocían su prompt (build 96: tcl, SBCL, Maxima y
> SWI-Prolog dejaban la entrada bloqueada hasta el plazo de seguridad).

*TypeScript · 109 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `replLanguageId` | función | Lenguaje de un entorno REPL: `lang:tcl`, `plugin:lang:tcl` y los de WSL (`wsl:Ubuntu:lang:tcl`) dan `tcl`. Antes solo se quitaba un `lang:` inicial y los REPL de WSL no reconocían su prompt (build 96: tcl, SBCL, Maxima y SWI-Prolog dejaban la entrada bloqueada hasta el plazo de seguridad). |
| `interactiveReplPromptIsVisible` | función | Interactive REPLs may use prompts that do not end in the usual `>`, `$` or `#`. Recognize their documented/default prompt shapes so startup readiness does not keep input locked until the safety timeout. |
| `interactiveReplBannerSignalsReady` | función | Gforth intentionally shows no prompt before its first line; its boot banner means ready. |
| `interactiveReplInputLine` | función | Return the editable input after a REPL-specific prompt, or null if unknown. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md)
