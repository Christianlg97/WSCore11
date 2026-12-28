# `src/lib/settings-reset.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/settings-reset.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Reparto de las preferencias en los apartados de «Restablecer» (`RESET_GROUPS`, con su riesgo: `safe`, `caution` o `danger`), `keysForGroups`, `dangerousGroups` y `tabState`. Puro: una prueba exige que cada preferencia de fábrica esté en exactamente un apartado.

**Lo que dice el propio archivo:**

> Qué restablece cada casilla del diálogo de «Restablecer» (13-11, Romen:
> «el botón de restablecer pedirá una confirmación, explicando que restablece
> TODO… con casillas por categorías, los 3 apartados de ajustes y sus
> subapartados, informando de qué hace y del peligro de cada acción»).
>
> Antes, un clic lo devolvía todo a fábrica sin preguntar: el 13-11 eso movió
> la carpeta propia a la de fábrica y rompió aider, llm e IPython. Cada
> preferencia está en exactamente un apartado (lo comprueba
> `scripts/test-frontend-logic.mjs` contra `default_settings.toml`).

*TypeScript · 224 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `RESET_TABS` | constante | Las pestañas con algo que restablecer. |
| `ResetTab` | tipo | — |
| `ResetRisk` | tipo | `safe`: solo cambia cómo se ve. `caution`: cambia cómo se comporta, sin perder nada tuyo. `danger`: borra algo tuyo o rompe lo que dependía de él. |
| `ResetGroup` | interfaz | — |
| `RESET_GROUPS` | constante | — |
| `keysForGroups` | función | Las preferencias que restablecen estos apartados, sin repetir. |
| `dangerousGroups` | función | Los apartados peligrosos entre los elegidos (el diálogo los resume). |
| `tabState` | función | Estado de la casilla de una pestaña: todas, ninguna o algunas. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`accentColor`, `accentSoftColor`, `actionCommandsAtOnce`, `agentChat`, `agentChatAdvisor`, `agentChatAdvisorSend`, `agentChatAllowBypass`, `agentChatAutoTitle`, `agentChatCanEdit`, `agentChatCleanup`, `agentChatCleanupDays`, `agentChatForgetNative`, `agentChatGuide`, `agentChatHelpMaxDays`, `agentChatHelpMaxMessages`, `agentChatHistory`, `agentChatMaxAttachments`, `agentChatMaxOpen`, `agentChatNativeSessions`, `agentChatPinHelp`, `agentChatRemember`, `agentChatRestore`, `agentChatShowResumed`, `agentControl`, `agentGuideLanguage`, `agentTabGuide`, `aiKeyOffer`, `applyProgramDefaults`, `associationEditor`, `autoDetectAfterInstall`, `autoOpenFirstGroup`, `autoStartDocker`, `bannerHiddenItems`, `bannerImage`, `bannerImageColumns`, `bannerImagePath`, `busyDoneMarkSeconds`, `busyTabColor`, `busyTabColors`, `busyTabExclude`, `busyTabGroup`, `busyTabRename`, `busyTabRules`, `busyTabSeconds`, `busyTabSecondsLowPower`, `busyTabUngroup`, `busyTabUngroupSeconds`, `checkPackageUpdatesOnStartup`, `checkProjectUpdatesOnStartup`, `checkUpdatesOnStartup`, `checkWslVirtualization`, `clearReprintBanner`, `commandDoneNotice`, `commandDoneNoticeSeconds`, `commandDoneOtherTab`, `commandDoneSeconds`, `commandDoneSecondsLowPower`, `commandHistoryMax`, `copyOnSelect`, `customThemes`, `defaultEnvironmentId`, `defaultScriptEnvironmentId`, `exclusiveAccordionGroups`, `externalControl`, `externalOpenTarget`, `fastfetchColor`, `favoriteReplIds`, `fileManagerId`, `githubSessionMode`, `handoffBanner`, `hiddenEnvironmentIds`, `keepActionCommandLine`, `lowDiskWarnGb`, `lowPowerMode`, `lowPowerSuggest`, `ltoolsEnabled`, `manualAliasesText`, `offerGsudo`, `offerPortableProfile`, `offerProfileUpdate`, `offerShellAssist`, `packageUpdateAllSkip`, `packageUpdateMutedSources`, `packageUpdateReminderHours`, `probeLowPriority`, `probeMaxParallel`, `profileAutoSave`, `profileParts`, `profileSettingsKeys`, `pythonReplVisibleWidth`, `regenerableAutoClean`, `regenerableAutoCleanDays`, `regenerableCleanCaches`, `regenerableCleanDetection`, `regenerableCleanDownloads`, `regenerableCleanLogs`, `scriptRunCommands`, `scriptsHereDepth`, `shellAssist`, `shellAssistArgumentColor`, `shellAssistBash`, `shellAssistCmd`, `shellAssistCommandColor`, `shellAssistErrorColor`, `shellAssistListView`, `shellAssistPowershell`, `shellAssistSuggestionColor`, `shellAssistSuggestionItalic`, `shellAssistSyntax`, `shellAssistZsh`, `shortcutClearTerminal`, `shortcutClosePanel`, `shortcutCloseTab`, `shortcutCommandPalette`, `shortcutCopyLastOutput`, `shortcutCyclePanes`, `shortcutExplorerCd`, `shortcutExplorerFollow`, `shortcutGoToTab`, `shortcutNewTab`, `shortcutNextCommand`, `shortcutNextTab`, `shortcutOpenDependencies`, `shortcutOpenProjects`, `shortcutOpenScripts`, `shortcutOpenSettings`, `shortcutOpenSystemExplorer`, `shortcutPaneDown`, `shortcutPaneLeft`, `shortcutPaneRight`, `shortcutPaneUp`, `shortcutPreviousCommand`, `shortcutPreviousTab`, `shortcutRefreshEnvironments`, `shortcutRenameTab`, `shortcutSaveTerminalOutput`, `shortcutSearchHistory`, `shortcutSearchTerminal`, `shortcutTerminalFontDown`, `shortcutTerminalFontReset`, `shortcutTerminalFontUp`, `shortcutToggleAgentChat`, `shortcutToggleExplorer`, `shortcutToggleTerminalOnly`, `shortcutUiScaleDown`, `shortcutUiScaleReset`, `shortcutUiScaleUp`, `showAgentChatButton`, `showDependenciesPanel`, `showEnvironmentSelector`, `showExplorerPanel`, `showFirstSteps`, `showLanguageButton`, `showProjectsPanel`, `showRefreshButton`, `showScriptsPanel`, `showSystemBanner`, `showTabBar`, `showTerminalOnlyGuide`, `skinId`, `skinStyle`, `startAsAdmin`, `startMaximized`, `suggestMissingTools`, `suggestRepositoryImport`, `terminalAnsiColors`, `terminalBackground`, `terminalCommandMarks`, `terminalCursorBlink`, `terminalCursorColor`, `terminalCursorStyle`, `terminalFontCustom`, `terminalFontFamily`, `terminalFontSize`, `terminalFontWeight`, `terminalForeground`, `terminalLetterSpacing`, `terminalLineHeight`, `terminalLinks`, `terminalLinksConfirm`, `terminalMenuHidden`, `terminalOnlyMode`, `terminalPadding`, `terminalRightClick`, `terminalScrollSensitivity`, `terminalScrollback`, `terminalSelectionColor`, `themeHighContrast`, `themeId`, `themeRecolorAll`, `toolchainStoreAiModels`, `toolchainStoreCategoryDirs`, `toolchainStoreConfig`, `toolchainStoreDir`, `toolchainStoreDisabled`, `toolchainStoreDownloads`, `toolchainStoreEnabled`, `toolchainStorePlugins`, `toolchainStorePrograms`, `toolchainStoreProjects`, `toolchainStoreReplHistory`, `toolchainStoreToolchains`, `toolchainStoreTools`, `uiBackgroundColor`, `uiBorderColor`, `uiDangerColor`, `uiDensity`, `uiFavoriteColor`, `uiFontFamily`, `uiMutedColor`, `uiOnlineColor`, `uiScale`, `uiSuccessColor`, `uiSurfaceAltColor`, `uiSurfaceColor`, `uiTextColor`, `uiWarningColor`, `viewportCols`, `viewportRows`, `webview2Missing`

## Relaciones

**Usa:** [`src/lib/settings-tabs.ts`](settings-tabs.ts.md)

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/SettingsResetDialog.svelte`](../components/SettingsResetDialog.svelte.md), [`src/lib/profile-parts.ts`](profile-parts.ts.md)
