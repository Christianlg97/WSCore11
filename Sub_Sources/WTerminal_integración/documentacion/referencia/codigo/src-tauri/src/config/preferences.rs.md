# `src-tauri/src/config/preferences.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/preferences.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Esquema, defaults, validación y persistencia de preferencias. Temas: `effective_palette` y `NEUTRAL_THEME_ID`, temas propios (`CustomTheme`, como mucho 24, ids `custom-…`), paleta ANSI de 16 colores y fuente propia validada; aspecto de las sugerencias (`shellAssistSuggestionColor`…`shellAssistListView`). Atajos: `safe_shortcut` normaliza cada `shortcut*`, conserva `""` como «sin asignar» y devuelve el de fábrica si falta o no es un atajo válido.

**Lo que dice el propio archivo:**

> Preferencias editables desde la UI.
>
> Port de `electron/main/preferences.js`. Igual que allí, este módulo no
> depende de Tauri: la validación se puede probar en cualquier plataforma y
> en CI sin arrancar la ventana.

*Rust · 3310 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `default_settings_text` | función | El texto de `default_settings.toml`, con sus comentarios: la guía de los agentes de IA explica cada ajuste con ellos (`agent_guide`). |
| `Palette` | estructura | — |
| `ThemePreset` | estructura | — |
| `THEME_FAMILIES` | constante | Familias de color del catálogo, en el orden en que se muestran. Cada tema pertenece a una y cada familia tiene al menos dos variantes (un tono más técnico y otro más suave); el total es múltiplo de cinco para que la cuadrícula de Ajustes quede completa. |
| `THEME_PRESETS` | estática | — |
| `NEUTRAL_THEME_ID` | constante | El tema cuya base neutra (fondo negro, superficies grises) comparten todos los demás mientras no se pida recolorear toda la interfaz. |
| `effective_palette` | función | La paleta que aplica un tema de fábrica. Sin `recolor_all` solo cambian el acento, su versión suave y la selección sobre la base de «Negro y plata»; con `recolor_all` (apagado de fábrica desde el 27-12) lo recolorea todo. |
| `CustomTheme` | estructura | Un tema guardado por el usuario: los mismos colores que un tema de fábrica y, si se definió, su paleta ANSI de 16 colores. Viaja con las preferencias, así que también sale en «Exportar perfil». |
| `CustomPalette` | estructura | — |
| `FontFamily` | estructura | — |
| `SYMBOL_FALLBACKS` | constante | Respaldo común de todas las fuentes, antes del `monospace` genérico: los iconos Nerd Font que pintan fastfetch, starship u oh-my-posh (la fuente de símbolos que incluye la app y la oficial si está instalada) y los emoji y símbolos del sistema. Sin él, esos glifos salen como cuadros vacíos. |
| `FONT_FAMILIES` | estática | Cada familia prueba primero su variante Nerd Font (mismas métricas, con iconos) por si está instalada. |
| `TERMINAL_MENU_ITEMS` | constante | Las opciones del menú del clic derecho de la terminal, en su orden; la misma lista que `src/lib/terminal-menu.ts` (20-12). |
| `Preferences` | estructura | Las preferencias tal y como viajan al renderer y se guardan en disco. Los nombres son los mismos que en la versión Electron, así que un `settings.json` existente se lee sin conversión. |
| `STATUS_DANGER` | constante | Los colores de estado de fábrica (los de `app.css`), iguales en todos los temas: los temas no los definen y el usuario los cambia en Apariencia. |
| `STATUS_WARNING` | constante | — |
| `STATUS_SUCCESS` | constante | — |
| `STATUS_FAVORITE` | constante | — |
| `STATUS_ONLINE` | constante | — |
| `theme_by_id` | función | — |
| `sanitize_preferences` | función | Convierte cualquier entrada — el JSON del disco, lo que mande el renderer, nada en absoluto — en unas preferencias completas y dentro de rango. |
| `current` | función | Las preferencias guardadas en disco, ya validadas. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`accentColor`, `accentSoftColor`, `actionCommandsAtOnce`, `agentChat`, `agentChatAdvisor`, `agentChatAdvisorSend`, `agentChatAllowBypass`, `agentChatAutoTitle`, `agentChatCanEdit`, `agentChatCleanup`, `agentChatCleanupDays`, `agentChatForgetNative`, `agentChatGuide`, `agentChatHelpMaxDays`, `agentChatHelpMaxMessages`, `agentChatHistory`, `agentChatMaxAttachments`, `agentChatMaxOpen`, `agentChatNativeSessions`, `agentChatPinHelp`, `agentChatRemember`, `agentChatRestore`, `agentChatShowResumed`, `agentControl`, `agentGuideLanguage`, `agentTabGuide`, `aiKeyOffer`, `applyProgramDefaults`, `associationEditor`, `autoDetectAfterInstall`, `autoOpenFirstGroup`, `autoStartDocker`, `bannerHiddenItems`, `bannerImage`, `bannerImageColumns`, `bannerImagePath`, `busyDoneMarkSeconds`, `busyTabColor`, `busyTabColors`, `busyTabExclude`, `busyTabGroup`, `busyTabRename`, `busyTabRules`, `busyTabSeconds`, `busyTabSecondsLowPower`, `busyTabUngroup`, `busyTabUngroupSeconds`, `checkPackageUpdatesOnStartup`, `checkProjectUpdatesOnStartup`, `checkUpdatesOnStartup`, `checkWslVirtualization`, `clearReprintBanner`, `commandDoneNotice`, `commandDoneNoticeSeconds`, `commandDoneOtherTab`, `commandDoneSeconds`, `commandDoneSecondsLowPower`, `commandHistoryMax`, `copyOnSelect`, `customThemes`, `defaultEnvironmentId`, `defaultScriptEnvironmentId`, `exclusiveAccordionGroups`, `externalControl`, `externalOpenTarget`, `fastfetchColor`, `favoriteReplIds`, `fileManagerId`, `githubSessionMode`, `handoffBanner`, `hiddenEnvironmentIds`, `keepActionCommandLine`, `language`, `lowDiskWarnGb`, `lowPowerMode`, `lowPowerSuggest`, `ltoolsEnabled`, `manualAliasesText`, `offerGsudo`, `offerPortableProfile`, `offerProfileUpdate`, `offerShellAssist`, `packageUpdateAllSkip`, `packageUpdateMutedSources`, `packageUpdateReminderHours`, `probeLowPriority`, `probeMaxParallel`, `profileAutoSave`, `profileParts`, `profileSettingsKeys`, `pythonReplVisibleWidth`, `regenerableAutoClean`, `regenerableAutoCleanDays`, `regenerableCleanCaches`, `regenerableCleanDetection`, `regenerableCleanDownloads`, `regenerableCleanLogs`, `scriptRunCommands`, `scriptsHereDepth`, `shellAssist`, `shellAssistArgumentColor`, `shellAssistBash`, `shellAssistCmd`, `shellAssistCommandColor`, `shellAssistErrorColor`, `shellAssistListView`, `shellAssistPowershell`, `shellAssistSuggestionColor`, `shellAssistSuggestionItalic`, `shellAssistSyntax`, `shellAssistZsh`, `shortcutClearTerminal`, `shortcutClosePanel`, `shortcutCloseTab`, `shortcutCommandPalette`, `shortcutCopyLastOutput`, `shortcutCyclePanes`, `shortcutExplorerCd`, `shortcutExplorerFollow`, `shortcutGoToTab`, `shortcutNewTab`, `shortcutNextCommand`, `shortcutNextTab`, `shortcutOpenDependencies`, `shortcutOpenProjects`, `shortcutOpenScripts`, `shortcutOpenSettings`, `shortcutOpenSystemExplorer`, `shortcutPaneDown`, `shortcutPaneLeft`, `shortcutPaneRight`, `shortcutPaneUp`, `shortcutPreviousCommand`, `shortcutPreviousTab`, `shortcutRefreshEnvironments`, `shortcutRenameTab`, `shortcutSaveTerminalOutput`, `shortcutSearchHistory`, `shortcutSearchTerminal`, `shortcutTerminalFontDown`, `shortcutTerminalFontReset`, `shortcutTerminalFontUp`, `shortcutToggleAgentChat`, `shortcutToggleExplorer`, `shortcutToggleTerminalOnly`, `shortcutUiScaleDown`, `shortcutUiScaleReset`, `shortcutUiScaleUp`, `showAgentChatButton`, `showDependenciesPanel`, `showEnvironmentSelector`, `showExplorerPanel`, `showFirstSteps`, `showLanguageButton`, `showProjectsPanel`, `showRefreshButton`, `showScriptsPanel`, `showSystemBanner`, `showTabBar`, `showTerminalOnlyGuide`, `skinId`, `skinStyle`, `startAsAdmin`, `startMaximized`, `suggestMissingTools`, `suggestRepositoryImport`, `terminalAnsiColors`, `terminalBackground`, `terminalCommandMarks`, `terminalCursorBlink`, `terminalCursorColor`, `terminalCursorStyle`, `terminalFontCustom`, `terminalFontFamily`, `terminalFontSize`, `terminalFontWeight`, `terminalForeground`, `terminalLetterSpacing`, `terminalLineHeight`, `terminalLinks`, `terminalLinksConfirm`, `terminalMenuHidden`, `terminalOnlyMode`, `terminalPadding`, `terminalRightClick`, `terminalScrollSensitivity`, `terminalScrollback`, `terminalSelectionColor`, `themeHighContrast`, `themeId`, `themeRecolorAll`, `toolchainStoreAiModels`, `toolchainStoreCategoryDirs`, `toolchainStoreConfig`, `toolchainStoreDir`, `toolchainStoreDisabled`, `toolchainStoreDownloads`, `toolchainStoreEnabled`, `toolchainStorePlugins`, `toolchainStorePrograms`, `toolchainStoreProjects`, `toolchainStoreReplHistory`, `toolchainStoreToolchains`, `toolchainStoreTools`, `uiBackgroundColor`, `uiBorderColor`, `uiDangerColor`, `uiDensity`, `uiFavoriteColor`, `uiFontFamily`, `uiMutedColor`, `uiOnlineColor`, `uiScale`, `uiSuccessColor`, `uiSurfaceAltColor`, `uiSurfaceColor`, `uiTextColor`, `uiWarningColor`, `viewportCols`, `viewportRows`, `webview2Missing`

## Relaciones

**Usa:** [`src-tauri/src/app/open_contract.rs`](../app/open_contract.rs.md), [`src-tauri/src/app/profile_parts.rs`](../app/profile_parts.rs.md), [`src-tauri/src/config/i18n.rs`](i18n.rs.md), [`src-tauri/src/config/settings.rs`](settings.rs.md), [`src-tauri/src/config/toolchain_store.rs`](toolchain_store.rs.md)

**Lo usan:** [`src-tauri/src/app/agent_control.rs`](../app/agent_control.rs.md), [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/app/external_open.rs`](../app/external_open.rs.md), [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/app/run_rule.rs`](../app/run_rule.rs.md), [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/config/i18n.rs`](i18n.rs.md), [`src-tauri/src/config/programs.rs`](programs.rs.md), [`src-tauri/src/config/regenerable.rs`](regenerable.rs.md), [`src-tauri/src/config/skins.rs`](skins.rs.md), [`src-tauri/src/config/store_adopt.rs`](store_adopt.rs.md), [`src-tauri/src/config/toolchain_store.rs`](toolchain_store.rs.md), [`src-tauri/src/environments/agent_chat.rs`](../environments/agent_chat.rs.md), [`src-tauri/src/environments/agent_chat_history.rs`](../environments/agent_chat_history.rs.md), [`src-tauri/src/environments/agent_guide.rs`](../environments/agent_guide.rs.md), [`src-tauri/src/environments/ai_keys.rs`](../environments/ai_keys.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/lib.rs`](../lib.rs.md), [`src-tauri/src/packages/actions/updates.rs`](../packages/actions/updates.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/packages/ltools.rs`](../packages/ltools.rs.md), [`src-tauri/src/platform/first_run.rs`](../platform/first_run.rs.md), [`src-tauri/src/platform/handoff_banner.rs`](../platform/handoff_banner.rs.md), [`src-tauri/src/platform/script_associations.rs`](../platform/script_associations.rs.md), [`src-tauri/src/platform/system_info.rs`](../platform/system_info.rs.md), [`src-tauri/src/platform/windows/webview2.rs`](../platform/windows/webview2.rs.md), [`src-tauri/src/platform/windows_integration.rs`](../platform/windows_integration.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md), [`src-tauri/src/scripts/types.rs`](../scripts/types.rs.md), [`src-tauri/src/terminal/console_ui.rs`](../terminal/console_ui.rs.md), [`src-tauri/src/terminal/links.rs`](../terminal/links.rs.md), [`src-tauri/src/terminal/session_files.rs`](../terminal/session_files.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md), [`src-tauri/src/updater/commands.rs`](../updater/commands.rs.md)

## Lo que garantizan sus pruebas

42 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El catalogo de temas va por familias de al menos dos
- Una entrada vacia da los valores de fabrica
- Toda fuente cae en iconos y emoji antes del monospace generico
- La documentacion dice el valor de fabrica de cada ajuste
- Los limites que eran fijos se configuran y se acotan
- La carpeta de una categoria no es una raiz de disco ni pisa la de otra
- Los numeros se recortan al rango
- Los decimales se redondean como en javascript
- La altura de linea admite hasta cinco
- Los elementos del banner se validan sin duplicados ni valores desconocidos
- Ocultar y volver a mostrar un elemento del banner deja el ajuste igual
- Todos los colores del tema se pueden cambiar
- Un id desconocido cae al valor por defecto
- Los colores del tema rellenan los que faltan
- El menu del clic derecho se elige opcion a opcion
- De fabrica negro y plata sin recolorear ni alto contraste
- Cian tecnico recolorea la interfaz cuando se pide
- El tema de alto contraste amarillo pasa a la casilla de alto contraste
- Los temas de fabrica comparten la base neutra salvo el acento
- Los temas propios se validan y se pueden elegir
- La paleta ansi y la fuente propia se validan
- Solo se acepta hexadecimal de seis digitos
- Los booleanos respetan su lado por defecto
- Los enlaces vienen activados y con confirmacion
- Las sondas van con prioridad baja y en automatico de fabrica
- Las pestanas ocupadas vienen como se pidio y se limpian
- Python usa el ancho visible de fabrica y se puede apagar
- Las ordenes de las acciones salen de una vez de fabrica
- El chat de agentes y el consejero vienen activados
- Abrir desde fuera y las asociaciones se sanean
- Ofrecer la clave de una ia viene activado y se puede apagar
- El id de entorno rechaza caracteres de control
- El id de gestor solo admite letras numeros y guiones
- El json conserva los nombres de la version electron
- Los atajos se normalizan para todos los teclados
- La paleta de comandos tiene atajo de fabrica editable
- Guardar sin tocar nada no cambia ninguna preferencia
- Un atajo vacio queda sin asignar y uno invalido vuelve al de fabrica
- Los atajos de panel vacios no disparan la migracion
- Migra solo el conjunto completo de atajos de flechas heredado
- Cada panel se puede desactivar sin afectar a los demas
- Los ids de tema y fuente son unicos
