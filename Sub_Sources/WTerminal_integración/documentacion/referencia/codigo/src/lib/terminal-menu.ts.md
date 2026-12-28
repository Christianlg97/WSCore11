# `src/lib/terminal-menu.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/terminal-menu.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): El menú del clic derecho de la terminal, modular (20-12): sus opciones (`TERMINAL_MENU_ITEMS`, igual que en `preferences.rs`), sus nombres en Ajustes, leer y cambiar `terminalMenuHidden` (las que no salen) y qué hace el clic derecho según `terminalRightClick` (`rightClickAction`: menú, pegar o copiar/pegar; con Mayús, siempre el menú).

**Lo que dice el propio archivo:**

> El menú del clic derecho de la terminal, modular (20-12, Romen: «hacer el
> menú contextual modular, elegir qué aparece»). Cada opción tiene su id; el
> ajuste `terminalMenuHidden` guarda las que NO salen, separadas por comas,
> para que una opción nueva salga sola sin tener que añadirla a mano. La misma
> lista está en `config/preferences.rs` (`TERMINAL_MENU_ITEMS`) y
> `test-frontend-logic` comprueba que coinciden.

*TypeScript · 93 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `TERMINAL_MENU_ITEMS` | constante | — |
| `TerminalMenuItem` | tipo | — |
| `TERMINAL_MENU_HIDDEN_DEFAULT` | constante | Las que vienen ocultas de fábrica: las dos que llegaron el 20-12, para que el menú de siempre no cambie sin pedirlo. |
| `TERMINAL_MENU_LABELS` | constante | El nombre de cada opción en Ajustes: las mismas claves que el menú. |
| `TERMINAL_MENU_CONTROLS` | constante | Cada opción, con el nombre que tiene en los temas (`theme-parts.json`). |
| `hiddenMenuItems` | función | Las opciones ocultas que dice el ajuste; lo desconocido se ignora. Sin ajuste (preferencias aún sin cargar), las de fábrica. |
| `withMenuItem` | función | El ajuste con una opción mostrada u oculta, en el orden del menú. |
| `TERMINAL_RIGHT_CLICK` | constante | Qué hace el clic derecho en la terminal (`terminalRightClick`): abrir el menú (de fábrica), pegar como las consolas de Windows, o copiar si hay selección y si no pegar, como Windows Terminal. Con Mayús, siempre el menú. |
| `TerminalRightClick` | tipo | — |
| `rightClickAction` | función | — |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/SkinPreview.svelte`](../components/SkinPreview.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/lib/skin-labels.ts`](skin-labels.ts.md)
