# `src/lib/command-palette.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/command-palette.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Registro y filtrado de la paleta, puro para probarlo en Node: `PALETTE_APP_ACTIONS` (acciones de `runAppAction` con su atajo y su comando `:` equivalente), `PALETTE_INTERNAL_COMMANDS` (los `:` que informan en la terminal), `buildPaletteEntries` (entradas a partir de preferencias, entornos, temas, fuentes, idiomas y acciones fijadas de LTools, con el motivo si están deshabilitadas), `filterPaletteEntries` (sin tildes, por palabras, comando y sinónimos; subsecuencia como último recurso; deshabilitadas detrás), `paletteResults` (ofrece una línea `:` nueva tal cual), `nextPaletteIndex`, `formatShortcut` y la traducción de grupos de entornos que comparte con `Toolbar.svelte`.

**Lo que dice el propio archivo:**

> Paleta de comandos: registro de entradas y filtrado.
>
> No inventa acciones ni un lenguaje de configuración. Cada entrada describe
> algo que la aplicación ya sabe hacer —un atajo de `shortcuts.ts`, un botón de
> la barra, el selector de entornos, un comando interno `:` o una acción fijada
> de LTools— y `App.svelte` la ejecuta con el mismo manejador que ya usaba ese
> atajo, botón o comando. Lo que solo existe dentro de una terminal (la salida
> de `:help`, `:terminal list`…) se teclea en ella por la ruta normal de
> entrada, así que el interceptor de `:` y la resincronización con ConPTY son
> los de una orden escrita a mano.
>
> El módulo es puro (solo importa tipos) para poder probarlo en Node con
> `scripts/test-frontend-logic.mjs`.

*TypeScript · 608 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PaletteGroupId` | tipo | — |
| `PALETTE_GROUPS` | constante | Orden en que se pintan los grupos cuando no hay búsqueda. |
| `PaletteAppAction` | tipo | Acciones que `App.svelte` ya atiende para los atajos y los botones. |
| `PaletteAction` | tipo | — |
| `PaletteEntry` | interfaz | — |
| `Translate` | tipo | — |
| `PalettePinnedAction` | tipo | Lo que de la acción fijada necesita la paleta, ya resuelto con los helpers de `ltools-selection.ts` que comparte con la Biblioteca. |
| `PaletteContext` | interfaz | — |
| `PALETTE_APP_ACTIONS` | constante | Las acciones de App, en el orden en que se ven sin búsqueda. Los sinónimos van sin traducir a propósito (ids y nombres de órdenes): la etiqueta traducida ya cubre el idioma activo. |
| `PALETTE_INTERNAL_COMMANDS` | constante | Comandos `:` que solo informan dentro de la terminal (o cambian algo escribiendo su confirmación allí). Los que equivalen a una acción de la app ya aparecen arriba con su comando como pista. |
| `formatShortcut` | función | `ctrl+shift+backslash` → `Ctrl+Shift+\`. Acepta también lo guardado a mano con otra capitalización; un valor vacío sigue vacío. |
| `environmentGroupLabel` | función | Mismo criterio que el selector de la barra (`Toolbar.svelte`). |
| `environmentLabel` | función | — |
| `keepShownOrder` | función | Orden de una lista que ya está a la vista: lo que se pintó (`shown`, sus ids en ese orden) se queda donde estaba y lo que llegue después va al final, en el orden de `items`; lo que ya no está, se quita. Sin `shown`, `items` tal cual. El inventario de entornos llega en tandas (WSL y parte de los REPL unos segundos después del resto) y cada tanda empujaba hacia abajo lo que el usuario iba a pulsar: las distros WSL van en «Shells del sistema», encima de NSudo y gsudo, y en la build 106 un clic en «NSudo · PowerShell» abrió «WSL: Ubuntu · fish». Lo usan el selector de la barra y la paleta. |
| `buildPaletteEntries` | función | Construye todas las entradas a partir del estado actual de la app. |
| `isTypableInternalLine` | función | Una línea `:` válida para teclearla tal cual: ASCII imprimible y una sola línea, igual que lo que el espejo de entrada de TerminalPane reconoce. El verbo lo valida después el parser Rust (`internal_command_parse`). |
| `foldPaletteText` | función | Quita mayúsculas y diacríticos: «pestana» encuentra «pestaña». |
| `filterPaletteEntries` | función | Filtra y ordena. Sin búsqueda conserva el orden del registro; con ella, cada palabra debe aparecer en la etiqueta, el comando, el detalle o los sinónimos, y gana lo que empieza por lo escrito. Si ninguna entrada contiene todas las palabras, se admite la etiqueta como subsecuencia («nvpst» → «Nueva pestaña»). Las deshabilitadas van detrás. |
| `paletteResults` | función | Resultado visible: si lo escrito es una línea `:` que no coincide con ninguna entrada, primero se ofrece ejecutarla tal cual en la terminal. |
| `nextPaletteIndex` | función | Índice siguiente al pulsar una tecla de navegación en la lista, o `null` si la tecla no es de navegación. La lista da la vuelta con las flechas. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`customThemes`, `language`, `shortcutClearTerminal`, `shortcutClosePanel`, `shortcutCloseTab`, `shortcutCopyLastOutput`, `shortcutCyclePanes`, `shortcutExplorerCd`, `shortcutExplorerFollow`, `shortcutNewTab`, `shortcutNextCommand`, `shortcutNextTab`, `shortcutOpenDependencies`, `shortcutOpenProjects`, `shortcutOpenScripts`, `shortcutOpenSettings`, `shortcutOpenSystemExplorer`, `shortcutPreviousCommand`, `shortcutPreviousTab`, `shortcutRefreshEnvironments`, `shortcutRenameTab`, `shortcutSaveTerminalOutput`, `shortcutSearchHistory`, `shortcutSearchTerminal`, `shortcutTerminalFontDown`, `shortcutTerminalFontReset`, `shortcutTerminalFontUp`, `shortcutToggleAgentChat`, `shortcutToggleExplorer`, `shortcutToggleTerminalOnly`, `shortcutUiScaleDown`, `shortcutUiScaleReset`, `shortcutUiScaleUp`, `showDependenciesPanel`, `showExplorerPanel`, `showProjectsPanel`, `showScriptsPanel`, `skinId`, `skinStyle`, `terminalFontFamily`, `terminalOnlyMode`, `themeId`

## Relaciones

**Usa:** [`src/lib/shortcuts.ts`](shortcuts.ts.md), [`src/lib/types.ts`](types.ts.md)

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/App.svelte`](../App.svelte.md), [`src/components/CommandPalette.svelte`](../components/CommandPalette.svelte.md), [`src/components/HistorySearch.svelte`](../components/HistorySearch.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/components/Toolbar.svelte`](../components/Toolbar.svelte.md), [`src/lib/appState.svelte.ts`](appState.svelte.ts.md)

## Textos traducidos

Usa 84 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`env.notInstalled` · `env.unverified` · `group.ai` · `group.android` · `group.containers` · `group.docker` · `group.elevated` · `group.languages` · `group.system` · `group.wsl` · `menu.copyLastOutput` · `palette.action.clearTerminal` · `palette.action.closePanel` · `palette.action.closeTab` · `palette.action.cyclePanes` · `palette.action.explorerCd` · `palette.action.explorerFollow` · `palette.action.font` · `palette.action.language` · `palette.action.newTab` · `palette.action.nextCommand` · `palette.action.nextTab` · `palette.action.openAdvancedGuide` · `palette.action.openDependencies` · `palette.action.openFirstSteps` · `palette.action.openProjects` · `palette.action.openRepl` · `palette.action.openScripts` · `palette.action.openSettings` · `palette.action.openSystemExplorer` · `palette.action.panes` · `palette.action.panesOne` · `palette.action.previousCommand` · `palette.action.previousTab` · `palette.action.refreshEnvironments` · `palette.action.renameTab` · `palette.action.saveTerminalOutput` · `palette.action.searchHistory` · `palette.action.searchTerminal` · `palette.action.skin` · `palette.action.skinStyle` · `palette.action.switchEnvironment` · `palette.action.terminalFontDown` · `palette.action.terminalFontReset` · `palette.action.terminalFontUp` · `palette.action.theme` · `palette.action.toggleAgentChat` · `palette.action.toggleExplorer` · `palette.action.toggleTerminalOnly` · `palette.action.uiScaleDown` · `palette.action.uiScaleReset` · `palette.action.uiScaleUp` · `palette.action.watchRunningTabs` · `palette.disabled.currentEnvironment` · `palette.disabled.hiddenPanel` · `palette.disabled.noTab` · `palette.disabled.shellOnly` · `palette.disabled.singleTab` · `palette.disabled.unavailable` · `palette.group.appearance` · `palette.group.environments` · `palette.group.internal` · `palette.group.ltools` · `palette.group.panels` · `palette.group.tabs` · `palette.group.terminal` · `palette.internal.alias` · `palette.internal.bannerCompact` · `palette.internal.bannerFull` · `palette.internal.bannerList` · `palette.internal.fontList` · `palette.internal.help` · `palette.internal.helpInternal` · `palette.internal.keys` · `palette.internal.languageList` · `palette.internal.setList` · `palette.internal.shellCurrent` · `palette.internal.shellList` · `palette.internal.skinList` · `palette.internal.terminalList` · `palette.internal.themeList` · `palette.internal.uiScale` · `palette.runInternal` · `settings.skinNone`

</details>
