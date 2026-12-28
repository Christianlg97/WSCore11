# `src/components/SkinEditor.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/SkinEditor.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): El editor de temas instalables: opciones de la pieza elegida, sitio, menús, lados de cada barra, colores, estilos, datos y CSS; guarda, deshace y exporta.

**Lo que dice el propio archivo:**

> El editor de temas instalables (Ajustes › Personalización): se pulsa una
> pieza de la vista previa y se cambia cómo se ve o dónde va. Trabaja sobre
> `app.skinDraft`; al guardar, Rust valida el archivo entero.

*Svelte 5 · 552 líneas*

## Propiedades del componente

`start`, `onclose`, `onexport`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`accentColor`, `customThemes`

## Relaciones

**Usa:** [`src/components/SkinPreview.svelte`](SkinPreview.svelte.md), [`src/components/SkinViews.svelte`](SkinViews.svelte.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/skin-labels.ts`](../lib/skin-labels.ts.md), [`src/lib/skin-parts.ts`](../lib/skin-parts.ts.md), [`src/lib/theme.ts`](../lib/theme.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/components/SettingsPanel.svelte`](SettingsPanel.svelte.md)

## Textos traducidos

Usa 132 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`ghm.description` · `missingTool.no` · `projects.ghNewName` · `settings.accent` · `settings.accentSoft` · `settings.ansiBlack` · `settings.ansiBlue` · `settings.ansiBright` · `settings.ansiCyan` · `settings.ansiGreen` · `settings.ansiMagenta` · `settings.ansiPalette` · `settings.ansiRed` · `settings.ansiWhite` · `settings.ansiYellow` · `settings.colorCode` · `settings.cursorColor` · `settings.fontSize` · `settings.fontWeightBold` · `settings.save` · `settings.skinExport` · `settings.skinExportHint` · `settings.skinNone` · `settings.terminalBg` · `settings.terminalFg` · `settings.terminalSelection` · `settings.uiBackground` · `settings.uiBorder` · `settings.uiDanger` · `settings.uiFavorite` · `settings.uiMuted` · `settings.uiOnline` · `settings.uiSuccess` · `settings.uiSurface` · `settings.uiSurfaceAlt` · `settings.uiText` · `settings.uiWarning` · `skin.edit.activeBackground` · `skin.edit.activeBorderColor` · `skin.edit.activeColor` · `skin.edit.after` · `skin.edit.align` · `skin.edit.author` · `skin.edit.auto` · `skin.edit.back` · `skin.edit.background` · `skin.edit.before` · `skin.edit.borderColor` · `skin.edit.borderStyle` · `skin.edit.borderWidth` · `skin.edit.both` · `skin.edit.bottom` · `skin.edit.bottomLeft` · `skin.edit.bottomRight` · `skin.edit.center` · `skin.edit.clear` · `skin.edit.color` · `skin.edit.colors` · `skin.edit.content` · `skin.edit.corners` · `skin.edit.css` · `skin.edit.dashed` · `skin.edit.default` · `skin.edit.dotted` · `skin.edit.double` · `skin.edit.end` · `skin.edit.fixed` · `skin.edit.font` · `skin.edit.gap` · `skin.edit.gradient` · `skin.edit.hidden` · `skin.edit.hint` · `skin.edit.hoverBackground` · `skin.edit.hoverBorderColor` · `skin.edit.hoverColor` · `skin.edit.icon` · `skin.edit.iconSide` · `skin.edit.iconSize` · `skin.edit.id` · `skin.edit.italic` · `skin.edit.label` · `skin.edit.left` · `skin.edit.letterSpacing` · `skin.edit.live` · `skin.edit.marginBottom` · `skin.edit.marginLeft` · `skin.edit.marginRight` · `skin.edit.marginTop` · `skin.edit.menu` · `skin.edit.menuItems` · `skin.edit.menuName` · `skin.edit.menuNew` · `skin.edit.middle` · `skin.edit.opacity` · `skin.edit.order` · `skin.edit.paddingX` · `skin.edit.paddingY` · `skin.edit.panelButtons` · `skin.edit.piece` · `skin.edit.protected` · `skin.edit.radius` · `skin.edit.reset` · `skin.edit.right` · `skin.edit.saved` · `skin.edit.shadow` · `skin.edit.shellHint` · `skin.edit.side` · `skin.edit.sides` · `skin.edit.size` · `skin.edit.solid` · `skin.edit.space` · `skin.edit.start` · `skin.edit.styleAdd` · `skin.edit.styleCopy` · `skin.edit.styleName` · `skin.edit.styleNew` · `skin.edit.styleRemove` · `skin.edit.stylesHint` · `skin.edit.svg` · `skin.edit.text` · `skin.edit.thickness` · `skin.edit.top` · `skin.edit.topLeft` · `skin.edit.topRight` · `skin.edit.transparent` · `skin.edit.uppercase` · `skin.edit.version` · `skin.edit.viewColors` · `skin.edit.width` · `skin.edit.yes` · `skin.style.original` · `store.undo`

</details>
