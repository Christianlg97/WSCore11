# `src/components/TerminalPane.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/TerminalPane.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Crea xterm/FitAddon/SearchAddon, enruta entrada, mide y redimensiona rejilla, conserva scrollback, foco y cursor. La liberación del ancho horizontal usa `wideReleaseTimer`; el ajuste tardío usa `fitQuietTimer`, de modo que el segundo no cancele al primero tras una salida corta. Carga `@xterm/addon-web-links` y el `linkHandler` de los OSC 8 según `terminalLinks` (`syncTerminalLinks`), abre solo con Ctrl+clic, enseña la confirmación `terminal-link-dialog` y delega en `api.openTerminalLink`. Registra `openSearch` y `submitLineFromApp` en `terminalRegistry.ts` para la paleta de comandos: la línea se teclea con `term.input`, de modo que el interceptor de `:` (`runInternal` + `writeInternal`, que resincroniza su salida con ConPTY) o la shell la reciben como una orden escrita a mano.

**Lo que dice el propio archivo:**

> Un xterm por pestaña. El componente se monta cuando nace la pestaña y no
> se destruye al cambiar de una a otra: el panel se oculta con CSS, pero el
> xterm y su historial siguen vivos. Destruirlo perdería el scrollback.
>
> Port de `createXtermForTab` y sus alrededores en renderer.js.

*Svelte 5 · 7742 líneas*

## Propiedades del componente

`tabId`, `active`

## Eventos

- `winslim:environment-switch-cancelled` (escucha)
- `winslim:environment-switch-requested` (escucha)
- `winslim:environment-switch-started` (escucha)
- `winslim:first-ready` (emite)
- `winslim:open-current-directory` (escucha)
- `winslim:open-panel` (emite)
- `winslim:open-settings` (emite)
- `winslim:terminal-exited` (escucha)
- `winslim:terminal-focused` (emite)
- `winslim:terminal-output-busy` (escucha)
- `winslim:terminal-output-idle` (escucha)
- `wterminal:agent-chat-history-changed` (emite)

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`agentChat`, `agentChatAdvisor`, `aiKeyOffer`, `bannerHiddenItems`, `bannerImage`, `busyTabColor`, `busyTabExclude`, `busyTabRename`, `busyTabSeconds`, `busyTabSecondsLowPower`, `commandDoneNotice`, `commandDoneOtherTab`, `commandDoneSeconds`, `commandDoneSecondsLowPower`, `copyOnSelect`, `customThemes`, `fastfetchColor`, `handoffBanner`, `keepActionCommandLine`, `lowPowerMode`, `pythonReplVisibleWidth`, `shortcutSearchTerminal`, `showDependenciesPanel`, `showExplorerPanel`, `showProjectsPanel`, `showScriptsPanel`, `showSystemBanner`, `terminalBackground`, `terminalCursorBlink`, `terminalCursorColor`, `terminalCursorStyle`, `terminalFontSize`, `terminalFontWeight`, `terminalForeground`, `terminalLetterSpacing`, `terminalLineHeight`, `terminalLinks`, `terminalLinksConfirm`, `terminalMenuHidden`, `terminalPadding`, `terminalRightClick`, `terminalScrollSensitivity`, `terminalScrollback`, `terminalSelectionColor`, `uiDensity`, `uiScale`

## Relaciones

**Usa:** [`src/components/ControlFace.svelte`](ControlFace.svelte.md), [`src/components/MenuItems.svelte`](MenuItems.svelte.md), [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/banner-image.ts`](../lib/banner-image.ts.md), [`src/lib/busy-tabs.ts`](../lib/busy-tabs.ts.md), [`src/lib/command-marks.ts`](../lib/command-marks.ts.md), [`src/lib/command-palette.ts`](../lib/command-palette.ts.md), [`src/lib/full-screen-app.ts`](../lib/full-screen-app.ts.md), [`src/lib/input-selection.ts`](../lib/input-selection.ts.md), [`src/lib/keep-inside.ts`](../lib/keep-inside.ts.md), [`src/lib/link-cache.ts`](../lib/link-cache.ts.md), [`src/lib/localization.ts`](../lib/localization.ts.md), [`src/lib/panels.svelte.ts`](../lib/panels.svelte.ts.md), [`src/lib/performance.ts`](../lib/performance.ts.md), [`src/lib/shortcuts.ts`](../lib/shortcuts.ts.md), [`src/lib/sixel-conpty.ts`](../lib/sixel-conpty.ts.md), [`src/lib/skin-parts.ts`](../lib/skin-parts.ts.md), [`src/lib/terminal-columns.ts`](../lib/terminal-columns.ts.md), [`src/lib/terminal-links.ts`](../lib/terminal-links.ts.md), [`src/lib/terminal-menu.ts`](../lib/terminal-menu.ts.md), [`src/lib/terminal-prompt.ts`](../lib/terminal-prompt.ts.md), [`src/lib/terminal-ready.ts`](../lib/terminal-ready.ts.md), [`src/lib/terminal-scroll.ts`](../lib/terminal-scroll.ts.md), [`src/lib/terminalRegistry.ts`](../lib/terminalRegistry.ts.md), [`src/lib/theme.ts`](../lib/theme.ts.md), [`src/lib/types.ts`](../lib/types.ts.md), [`src/lib/windows-integration.ts`](../lib/windows-integration.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md)

## Textos traducidos

Usa 148 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`agentChat.advice` · `agentChat.adviceAsk` · `agentChat.adviceQuestion` · `agentChat.disabled` · `agentChat.pinDone` · `agentChat.pinMissing` · `agentChat.unpinDone` · `common.close` · `explorer.failed` · `explorer.openInSystem` · `menu.deleteKey` · `menu.editableHint` · `menu.search` · `menu.searchSelection` · `notice.never` · `settings.controlPipe` · `settings.defaultTerminal` · `settings.defaultTerminalAdmin` · `settings.defaultTerminalBanner` · `settings.defaultTerminalHandoff` · `settings.defaultTerminalMissing` · `settings.defaultTerminalNo` · `settings.defaultTerminalNow` · `settings.defaultTerminalOpen` · `settings.defaultTerminalUnsupportedOs` · `settings.defaultTerminalUsage` · `settings.defaultTerminalWindowsTerminal` · `settings.defaultTerminalYes` · `settings.personalization` · `settings.skins` · `settings.uiScaleLimited` · `skin.trial` · `terminal.aiKeyCancel` · `terminal.aiKeyChange` · `terminal.aiKeyDismiss` · `terminal.aiKeyEnter` · `terminal.aiKeyInvalid` · `terminal.aiKeyNeeded` · `terminal.aiKeyNote` · `terminal.aiKeyNoteLinux` · `terminal.aiKeyPlaceholder` · `terminal.aiKeyRejected` · `terminal.aiKeySave` · `terminal.aiKeyStoreFailed` · `terminal.aiTabHint` · `terminal.aiTabHintOpen` · `terminal.bannerActions` · `terminal.bannerHidden` · `terminal.bannerProfiles` · `terminal.bannerShortcuts` · `terminal.bannerStatus` · `terminal.bannerUpdated` · `terminal.bannerUsage` · `terminal.bannerUsageShort` · `terminal.cmd.checkPanel` · `terminal.cmd.colorFormat` · `terminal.cmd.fontApplied` · `terminal.cmd.fontNotFound` · `terminal.cmd.fontsHeader` · `terminal.cmd.invalidValue` · `terminal.cmd.keysHeader` · `terminal.cmd.keysNoMatch` · `terminal.cmd.keysNone` · `terminal.cmd.keysUsage` · `terminal.cmd.languageApplied` · `terminal.cmd.languageNotFound` · `terminal.cmd.languagesHeader` · `terminal.cmd.onOff` · `terminal.cmd.panelUnknown` · `terminal.cmd.panelsClosed` · `terminal.cmd.panelsList` · `terminal.cmd.panesAppliedMany` · `terminal.cmd.panesAppliedOne` · `terminal.cmd.panesCurrentMany` · `terminal.cmd.panesCurrentOne` · `terminal.cmd.panesInvalid` · `terminal.cmd.platformUnsupported` · `terminal.cmd.positiveInteger` · `terminal.cmd.shellCurrent` · `terminal.cmd.shellNotFound` · `terminal.cmd.shellSwitchFailed` · `terminal.cmd.shellUnavailable` · `terminal.cmd.shellUsage` · `terminal.cmd.shellsEmpty` · `terminal.cmd.shellsHeader` · `terminal.cmd.skinCleared` · `terminal.cmd.skinNotFound` · `terminal.cmd.skinStyleApplied` · `terminal.cmd.skinStyleNotFound` · `terminal.cmd.terminalHeader` · `terminal.cmd.terminalMissingValue` · `terminal.cmd.terminalUnknown` · `terminal.cmd.terminalUpdated` · `terminal.cmd.terminalUsage` · `terminal.cmd.terminalValues` · `terminal.cmd.themeApplied` · `terminal.cmd.themeNotFound` · `terminal.cmd.themesHeader` · `terminal.cmd.uiScaleInvalid` · `terminal.cmd.uiScaleStatus` · `terminal.cmd.unavailableTag` · `terminal.cmd.unknownName` · `terminal.cmd.usage` · `terminal.cmd.validNumber` · `terminal.commandDoneOther` · `terminal.commandDoneUnnamed` · `terminal.commandDoneWhere` · `terminal.commandFailed` · `terminal.commandFailedOther` · `terminal.commandFinished` · `terminal.commandList` · `terminal.dynamicOutput` · `terminal.fullProfile` · `terminal.helpFallback` · `terminal.hiddenCount` · `terminal.internalCommands` · `terminal.linkBlockedFile` · `terminal.linkBlockedScheme` · `terminal.linkBlockedUnsafe` · `terminal.linkCancel` · `terminal.linkConfirmFile` · `terminal.linkConfirmHost` · `terminal.linkConfirmTitle` · `terminal.linkConfirmWeb` · `terminal.linkHover` · `terminal.linkOpen` · `terminal.linkOpenFailed` · `terminal.noCommandOutput` · `terminal.outputCopied` · `terminal.outputSaveFailed` · `terminal.outputSaved` · `terminal.quickActionsMigration` · `terminal.quickActionsStatus` · `terminal.quickActionsUsage` · `terminal.replMissing` · `terminal.searchNext` · `terminal.searchNoMatches` · `terminal.searchPlaceholder` · `terminal.searchPrevious` · `terminal.setBoolean` · `terminal.setDone` · `terminal.setList` · `terminal.setNumber` · `terminal.setRejected` · `terminal.setUnknown` · `terminal.starting` · `toolbar.deps` · `toolbar.settings`

</details>
