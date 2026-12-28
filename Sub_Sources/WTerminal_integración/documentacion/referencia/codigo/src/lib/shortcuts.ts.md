# `src/lib/shortcuts.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/shortcuts.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Normalización, comparación y defaults de atajos, incluido `shortcutCommandPalette` (`Ctrl+Shift+P`).

**Lo que dice el propio archivo:**

> Contrato único para los atajos editables de la aplicación.
>
> Los nombres se guardan como `Ctrl+Shift+Backslash`, pero la tecla física se
> compara también con `KeyboardEvent.code`. Esto evita que el atajo de división
> dependa de si el teclado entrega `\\` o `|` al pulsar Shift.

*TypeScript · 265 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SHORTCUT_PREFERENCE_KEYS` | constante | — |
| `ShortcutPreferenceKey` | tipo | — |
| `SHORTCUT_DEFINITIONS` | constante | Acciones que se pueden grabar en Ajustes. Las claves de traducción son compartidas con los botones existentes para que el catálogo siga siendo único, también cuando el usuario cambia de idioma. |
| `normalizeShortcut` | función | Devuelve una representación estable, o cadena vacía si no es un atajo. |
| `shortcutFromEvent` | función | Convierte una pulsación en el formato que entiende `matchesShortcut`. Exigir al menos una tecla modificadora evita secuestrar letras, espacio o flechas que la shell necesita para editar la línea. |
| `matchesShortcut` | función | — |
| `matchesPaneShortcut` | función | Los cuatro atajos de navegación de panel reservan el Ctrl físico izquierdo cuando incluyen Ctrl. El estado se mantiene en App.svelte porque el evento de la letra ya no contiene qué tecla Ctrl se mantuvo pulsada. |
| `SHELL_RESERVED_SHORTCUTS` | constante | Combinaciones que las shells usan para editar la línea (readline de bash y zsh, PSReadLine, cmd): un atajo de la app con una de ellas gana dentro de la terminal y la shell deja de recibirla. Ajustes lo avisa al grabarlo. |
| `shortcutConflicts` | función | Con qué choca un atajo: con la edición de línea de las shells o con otro atajo de la app. Solo informa; grabarlo sigue siendo decisión del usuario. |
| `goToTabIndex` | función | «Ir a la pestaña N» (22-11): el atajo guardado es el de la pestaña 1 («Ctrl+Shift+1»); con los mismos modificadores, 2…9 van a las pestañas 2 a 9 y 0 a la 10. Devuelve la posición (0-9) o `null`. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`shortcutClearTerminal`, `shortcutClosePanel`, `shortcutCloseTab`, `shortcutCommandPalette`, `shortcutCopyLastOutput`, `shortcutCyclePanes`, `shortcutExplorerCd`, `shortcutExplorerFollow`, `shortcutGoToTab`, `shortcutNewTab`, `shortcutNextCommand`, `shortcutNextTab`, `shortcutOpenDependencies`, `shortcutOpenProjects`, `shortcutOpenScripts`, `shortcutOpenSettings`, `shortcutOpenSystemExplorer`, `shortcutPaneDown`, `shortcutPaneLeft`, `shortcutPaneRight`, `shortcutPaneUp`, `shortcutPreviousCommand`, `shortcutPreviousTab`, `shortcutRefreshEnvironments`, `shortcutRenameTab`, `shortcutSaveTerminalOutput`, `shortcutSearchHistory`, `shortcutSearchTerminal`, `shortcutTerminalFontDown`, `shortcutTerminalFontReset`, `shortcutTerminalFontUp`, `shortcutToggleAgentChat`, `shortcutToggleExplorer`, `shortcutToggleTerminalOnly`, `shortcutUiScaleDown`, `shortcutUiScaleReset`, `shortcutUiScaleUp`

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/App.svelte`](../App.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/lib/command-palette.ts`](command-palette.ts.md)

## Textos traducidos

Usa 37 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`menu.copyLastOutput` · `palette.action.clearTerminal` · `palette.action.closePanel` · `palette.action.closeTab` · `palette.action.cyclePanes` · `palette.action.explorerCd` · `palette.action.explorerFollow` · `palette.action.nextCommand` · `palette.action.openDependencies` · `palette.action.openProjects` · `palette.action.openScripts` · `palette.action.openSettings` · `palette.action.openSystemExplorer` · `palette.action.previousCommand` · `palette.action.refreshEnvironments` · `palette.action.renameTab` · `palette.action.saveTerminalOutput` · `palette.action.searchHistory` · `palette.action.terminalFontDown` · `palette.action.terminalFontReset` · `palette.action.terminalFontUp` · `palette.action.toggleAgentChat` · `palette.action.toggleExplorer` · `palette.action.uiScaleDown` · `palette.action.uiScaleReset` · `palette.action.uiScaleUp` · `settings.shortcutCommandPalette` · `settings.shortcutGoToTab` · `settings.shortcutNewTab` · `settings.shortcutNextTab` · `settings.shortcutPaneDown` · `settings.shortcutPaneLeft` · `settings.shortcutPaneRight` · `settings.shortcutPaneUp` · `settings.shortcutPreviousTab` · `settings.shortcutSearchTerminal` · `settings.shortcutToggleTerminalOnly`

</details>
