# `src/components/ThemeEditor.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/ThemeEditor.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): El editor de temas de color de Personalización (27-12): colores por grupos con su código, muestra de la ventana con los del borrador, aviso de contraste, temas propios y los 16 colores ANSI con sus paletas de partida.

**Lo que dice el propio archivo:**

> El editor de temas de Ajustes › Personalización (27-12, Romen: «el apartado de
> crear temas rompe mucho la estética visual y es muy básico» y «los colores
> ANSI propios no me parecen del todo bien explicados»). Los colores van por
> grupos, cada uno con su código para copiar o pegar, y la muestra enseña la
> ventana entera con los colores del BORRADOR, antes de quedarse con ellos.

*Svelte 5 · 521 líneas*

## Propiedades del componente

`draft`, `changed`, `onedit`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`accentColor`, `accentSoftColor`, `customThemes`, `fastfetchColor`, `terminalAnsiColors`, `terminalBackground`, `terminalCursorColor`, `terminalForeground`, `terminalSelectionColor`, `themeId`, `uiBackgroundColor`, `uiBorderColor`, `uiDangerColor`, `uiFavoriteColor`, `uiMutedColor`, `uiOnlineColor`, `uiSuccessColor`, `uiSurfaceAltColor`, `uiSurfaceColor`, `uiTextColor`, `uiWarningColor`

## Relaciones

**Usa:** [`src/components/SkinPreview.svelte`](SkinPreview.svelte.md), [`src/components/SkinViews.svelte`](SkinViews.svelte.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/skin-labels.ts`](../lib/skin-labels.ts.md), [`src/lib/skin-parts.ts`](../lib/skin-parts.ts.md), [`src/lib/theme.ts`](../lib/theme.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/components/SettingsPanel.svelte`](SettingsPanel.svelte.md)

## Textos traducidos

Usa 56 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`settings.accent` · `settings.accentSoft` · `settings.ansiBlack` · `settings.ansiBlue` · `settings.ansiBright` · `settings.ansiBrightColumn` · `settings.ansiColor` · `settings.ansiCyan` · `settings.ansiGreen` · `settings.ansiMagenta` · `settings.ansiNormal` · `settings.ansiOwn` · `settings.ansiOwnHint` · `settings.ansiPalette` · `settings.ansiPaletteHint` · `settings.ansiRed` · `settings.ansiStart` · `settings.ansiUseBlack` · `settings.ansiUseBlue` · `settings.ansiUseCyan` · `settings.ansiUseGreen` · `settings.ansiUseMagenta` · `settings.ansiUseRed` · `settings.ansiUseWhite` · `settings.ansiUseYellow` · `settings.ansiWhite` · `settings.ansiYellow` · `settings.bannerColor` · `settings.colorCode` · `settings.cursorColor` · `settings.customThemeHint` · `settings.customThemeName` · `settings.customThemeSave` · `settings.customThemeUpdate` · `settings.terminal` · `settings.terminalBg` · `settings.terminalFg` · `settings.terminalSelection` · `settings.themeColorsHint` · `settings.themeContrast` · `settings.themeEditor` · `settings.themeEditorHint` · `settings.themeGroupStates` · `settings.themeGroupUi` · `settings.uiBackground` · `settings.uiBorder` · `settings.uiDanger` · `settings.uiFavorite` · `settings.uiMuted` · `settings.uiOnline` · `settings.uiSuccess` · `settings.uiSurface` · `settings.uiSurfaceAlt` · `settings.uiText` · `settings.uiWarning` · `skin.edit.colors`

</details>
