# `src/lib/appState.svelte.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/appState.svelte.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): `AppStore`: pestañas, paneles, inventario, preferencias y serialización de operaciones de ciclo de vida.

**Lo que dice el propio archivo:**

> El estado que comparte toda la interfaz: pestañas, entornos y preferencias.
>
> En la versión Electron esto vivía en variables sueltas de renderer.js. Aquí
> es un único objeto con runas, así que los componentes se recalculan solos
> cuando cambia y no hace falta repintar nada a mano.

*TypeScript · 1169 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MAX_PANES` | constante | Cuántas terminales caben a la vez en la rejilla. Cuatro es el límite en el que cada una sigue siendo usable a tamaño de ventana normal. |
| `MAX_TAB_NAME` | constante | Una pestaña mide como mucho 220 px: un nombre más largo no se llegaría a ver. |
| `TAB_COLORS` | constante | Los colores que se pueden poner a una pestaña. Se leen bien sobre los temas claros y oscuros porque solo pintan el borde izquierdo, no el texto. |
| `TabColor` | tipo | — |
| `BusyTab` | interfaz | Una orden larga en una pestaña (ver `busy-tabs.ts`). |
| `ToolPrompt` | interfaz | El popup de «falta una herramienta» (20-12): qué falta y por qué se pide. |
| `CommandDoneNotice` | interfaz | — |
| `app` | constante | — |

## Eventos

- `winslim:banner-settings-changed` (emite)
- `winslim:environment-switch-cancelled` (emite)
- `winslim:environment-switch-started` (emite)

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`autoDetectAfterInstall`, `bannerImagePath`, `busyDoneMarkSeconds`, `busyTabColor`, `busyTabColors`, `busyTabExclude`, `busyTabGroup`, `busyTabRename`, `busyTabRules`, `busyTabUngroup`, `busyTabUngroupSeconds`, `commandDoneNoticeSeconds`, `commandHistoryMax`, `hiddenEnvironmentIds`, `skinId`, `skinStyle`, `suggestMissingTools`, `terminalAnsiColors`, `terminalOnlyMode`, `themeId`, `themeRecolorAll`

## Relaciones

**Usa:** [`src/lib/api.ts`](api.ts.md), [`src/lib/busy-tabs.ts`](busy-tabs.ts.md), [`src/lib/command-history.ts`](command-history.ts.md), [`src/lib/command-palette.ts`](command-palette.ts.md), [`src/lib/first-steps.ts`](first-steps.ts.md), [`src/lib/keyed-serial-queue.ts`](keyed-serial-queue.ts.md), [`src/lib/localization.ts`](localization.ts.md), [`src/lib/skin-parts.ts`](skin-parts.ts.md), [`src/lib/skin.ts`](skin.ts.md), [`src/lib/theme.ts`](theme.ts.md), [`src/lib/types.ts`](types.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md), [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md), [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md), [`src/components/BarItems.svelte`](../components/BarItems.svelte.md), [`src/components/CommandPalette.svelte`](../components/CommandPalette.svelte.md), [`src/components/ControlFace.svelte`](../components/ControlFace.svelte.md), [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md), [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md), [`src/components/FirstSteps.svelte`](../components/FirstSteps.svelte.md), [`src/components/GithubAdmin.svelte`](../components/GithubAdmin.svelte.md), [`src/components/GithubRepoManager.svelte`](../components/GithubRepoManager.svelte.md), [`src/components/HistorySearch.svelte`](../components/HistorySearch.svelte.md), [`src/components/InstallQueueStatus.svelte`](../components/InstallQueueStatus.svelte.md), [`src/components/MenuItems.svelte`](../components/MenuItems.svelte.md), [`src/components/MissingToolDialog.svelte`](../components/MissingToolDialog.svelte.md), [`src/components/Panel.svelte`](../components/Panel.svelte.md), [`src/components/ProfileImport.svelte`](../components/ProfileImport.svelte.md), [`src/components/ProgramsSettings.svelte`](../components/ProgramsSettings.svelte.md), [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/SettingsResetDialog.svelte`](../components/SettingsResetDialog.svelte.md), [`src/components/SkinEditor.svelte`](../components/SkinEditor.svelte.md), [`src/components/SkinPreview.svelte`](../components/SkinPreview.svelte.md), [`src/components/SkinViews.svelte`](../components/SkinViews.svelte.md), [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md), [`src/components/TabBar.svelte`](../components/TabBar.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/components/ThemeEditor.svelte`](../components/ThemeEditor.svelte.md), [`src/components/Toolbar.svelte`](../components/Toolbar.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md), [`src/lib/install-queue.svelte.ts`](install-queue.svelte.ts.md), [`tests/ui/toolbar.js`](../../tests/ui/toolbar.js.md)

## Textos traducidos

Usa 3 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`app.adminTitle` · `skin.style.original` · `skin.style.user`

</details>
