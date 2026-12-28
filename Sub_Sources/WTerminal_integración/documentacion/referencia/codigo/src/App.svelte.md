# `src/App.svelte`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `src/App.svelte`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Raíz y composición; registra una vez listeners PTY, colas de salida, atajos, avisos de actualización y carga inicial. Monta los paneles bajo demanda. `runAppAction` es el único manejador de las acciones de la aplicación (lo usan los atajos y la paleta de comandos); `runPaletteEntry` ejecuta cada entrada de la paleta con el manejador que ya tenía y `submitToActiveTerminal` teclea `clear` o un comando `:` en la pestaña activa por la ruta del teclado.

**Lo que dice el propio archivo:**

> Raíz de la interfaz. Aquí se cargan el estado inicial y las suscripciones
> a los eventos del pty: una sola vez para toda la app, no una por pestaña.

*Svelte 5 · 2738 líneas*

## Eventos

- `winslim:environment-switch-started` (escucha)
- `winslim:explorer-cd` (emite)
- `winslim:explorer-follow` (emite)
- `winslim:first-ready` (escucha)
- `winslim:open-current-directory` (emite)
- `winslim:open-panel` (emite)
- `winslim:open-panel` (escucha)
- `winslim:open-settings` (escucha)
- `winslim:terminal-exited` (emite)
- `winslim:terminal-output-busy` (emite)
- `winslim:terminal-output-idle` (emite)
- `winslim:terminal-output-refreshed` (emite)

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`agentChat`, `checkPackageUpdatesOnStartup`, `checkProjectUpdatesOnStartup`, `checkUpdatesOnStartup`, `checkWslVirtualization`, `lowDiskWarnGb`, `lowPowerMode`, `lowPowerSuggest`, `offerGsudo`, `offerPortableProfile`, `offerProfileUpdate`, `offerShellAssist`, `packageUpdateAllSkip`, `packageUpdateMutedSources`, `packageUpdateReminderHours`, `shellAssist`, `shellAssistBash`, `shellAssistCmd`, `shellAssistPowershell`, `shellAssistZsh`, `shortcutClearTerminal`, `shortcutClosePanel`, `shortcutCloseTab`, `shortcutCommandPalette`, `shortcutCopyLastOutput`, `shortcutCyclePanes`, `shortcutExplorerCd`, `shortcutExplorerFollow`, `shortcutGoToTab`, `shortcutNewTab`, `shortcutNextCommand`, `shortcutNextTab`, `shortcutOpenDependencies`, `shortcutOpenProjects`, `shortcutOpenScripts`, `shortcutOpenSettings`, `shortcutOpenSystemExplorer`, `shortcutPaneDown`, `shortcutPaneLeft`, `shortcutPaneRight`, `shortcutPaneUp`, `shortcutPreviousCommand`, `shortcutPreviousTab`, `shortcutRefreshEnvironments`, `shortcutRenameTab`, `shortcutSaveTerminalOutput`, `shortcutSearchHistory`, `shortcutTerminalFontDown`, `shortcutTerminalFontReset`, `shortcutTerminalFontUp`, `shortcutToggleAgentChat`, `shortcutToggleExplorer`, `shortcutToggleTerminalOnly`, `shortcutUiScaleDown`, `shortcutUiScaleReset`, `shortcutUiScaleUp`, `showDependenciesPanel`, `showExplorerPanel`, `showFirstSteps`, `showProjectsPanel`, `showScriptsPanel`, `showTabBar`, `showTerminalOnlyGuide`, `skinStyle`, `suggestMissingTools`, `suggestRepositoryImport`, `terminalFontSize`, `terminalOnlyMode`, `uiScale`

## Relaciones

**Usa:** [`src/components/AgentChats.svelte`](components/AgentChats.svelte.md), [`src/components/CommandPalette.svelte`](components/CommandPalette.svelte.md), [`src/components/DependenciesPanel.svelte`](components/DependenciesPanel.svelte.md), [`src/components/ExplorerSidebar.svelte`](components/ExplorerSidebar.svelte.md), [`src/components/FirstSteps.svelte`](components/FirstSteps.svelte.md), [`src/components/HistorySearch.svelte`](components/HistorySearch.svelte.md), [`src/components/InstallQueueStatus.svelte`](components/InstallQueueStatus.svelte.md), [`src/components/MissingToolDialog.svelte`](components/MissingToolDialog.svelte.md), [`src/components/ProjectsPanel.svelte`](components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](components/ScriptsPanel.svelte.md), [`src/components/SettingsPanel.svelte`](components/SettingsPanel.svelte.md), [`src/components/StorePanel.svelte`](components/StorePanel.svelte.md), [`src/components/TabBar.svelte`](components/TabBar.svelte.md), [`src/components/TerminalPane.svelte`](components/TerminalPane.svelte.md), [`src/components/Toolbar.svelte`](components/Toolbar.svelte.md), [`src/lib/api.ts`](lib/api.ts.md), [`src/lib/appState.svelte.ts`](lib/appState.svelte.ts.md), [`src/lib/command-palette.ts`](lib/command-palette.ts.md), [`src/lib/first-steps.ts`](lib/first-steps.ts.md), [`src/lib/install-queue.svelte.ts`](lib/install-queue.svelte.ts.md), [`src/lib/low-disk.ts`](lib/low-disk.ts.md), [`src/lib/notices.ts`](lib/notices.ts.md), [`src/lib/panels.svelte.ts`](lib/panels.svelte.ts.md), [`src/lib/performance.ts`](lib/performance.ts.md), [`src/lib/profile-update.ts`](lib/profile-update.ts.md), [`src/lib/server-repls.ts`](lib/server-repls.ts.md), [`src/lib/shortcuts.ts`](lib/shortcuts.ts.md), [`src/lib/terminal-render.ts`](lib/terminal-render.ts.md), [`src/lib/terminalRegistry.ts`](lib/terminalRegistry.ts.md), [`src/lib/theme.ts`](lib/theme.ts.md), [`src/lib/types.ts`](lib/types.ts.md)

**Lo usan:** [`src/main.ts`](main.ts.md)

## Textos traducidos

Usa 83 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`adminNeeded.text` · `agentChat.disabled` · `agentControl.action` · `agentControl.allow` · `agentControl.allowSession` · `agentControl.ask` · `agentControl.deny` · `agentControl.internal` · `common.close` · `gsudoOffer.failed` · `gsudoOffer.install` · `gsudoOffer.text` · `lowPower.enable` · `lowPower.reasonCpu` · `lowPower.reasonMemory` · `lowPower.reasonSlow` · `lowPower.suggestion` · `notice.never` · `palette.cancelled` · `palette.disabled.noTab` · `palette.disabled.shellOnly` · `palette.disabled.unavailable` · `palette.failed` · `palette.noRunningTabs` · `palette.rejected.busy` · `palette.rejected.draft` · `palette.rejected.notInternal` · `palette.rejected.notReady` · `profileOffer.failed` · `profileOffer.save` · `profileOffer.saving` · `profileOffer.text` · `profileOffer.textAuto` · `profileOffer.where` · `profileUpdate.current` · `profileUpdate.saveCurrent` · `profileUpdate.saveNew` · `profileUpdate.text` · `projects.import` · `projects.importDismissRepo` · `projects.importSuggestion` · `scripts.ltools.confirm` · `scripts.ltools.runFailed` · `settings.restartAsAdmin` · `settings.terminalOnlyMode` · `shellAssistOffer.install` · `shellAssistOffer.text` · `skin.edit.liveBar` · `skin.keep` · `skin.trial` · `skin.undo` · `startup.errorTitle` · `suggestion.dismiss` · `suggestion.install` · `suggestion.missing` · `tabs.exited` · `tabs.needsServer` · `terminal.commandDoneClose` · `terminal.commandDoneGo` · `terminal.terminalOnlyGuide` · `terminal.terminalOnlyGuideNoShortcut` · `toolbar.deps` · `update.available` · `update.failed` · `update.install` · `update.installing` · `update.into` · `update.later` · `update.packagesAll` · `update.packagesAvailable` · `update.packagesChoose` · `update.packagesMute` · `update.packagesMuteTitle` · `update.packagesNow` · `update.packagesOnlyTitle` · `update.projectsAvailable` · `update.projectsClones` · `update.projectsNoAsset` · `update.projectsNow` · `update.projectsOpen` · `update.projectsRelease` · `wslVirtualization.noHardware` · `wslVirtualization.platformDisabled`

</details>
