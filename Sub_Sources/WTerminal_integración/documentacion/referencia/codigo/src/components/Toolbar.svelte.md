# `src/components/Toolbar.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/Toolbar.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Selector de entorno y navegación principal. Nombra grupos y entornos con `environmentGroupLabel`/`environmentLabel` de `command-palette.ts`, igual que la paleta. Al abrir el menú guarda el orden de lo que pinta (`shownIds`): lo que el inventario publique con el menú abierto (WSL llega unos segundos después que el resto) va al final, en secciones propias, y no mueve la opción bajo el puntero; al volver a abrirlo, cada entorno en su grupo.

**Lo que dice el propio archivo:**

> Barra superior: selector de entorno de la pestaña activa y accesos que la
> versión Electron tenía en `#toolbar`. Los paneles de scripts, explorador,
> proyectos y ajustes se añaden en las fases siguientes de la migración.

*Svelte 5 · 952 líneas*

## Propiedades del componente

`onOpenDeps`, `onOpenSettings`, `onOpenScripts`, `onOpenProjects`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`favoriteReplIds`, `language`, `showDependenciesPanel`, `showEnvironmentSelector`, `showLanguageButton`, `showProjectsPanel`, `showRefreshButton`, `showScriptsPanel`

## Relaciones

**Usa:** [`src/components/BarItems.svelte`](BarItems.svelte.md), [`src/components/ControlFace.svelte`](ControlFace.svelte.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/command-palette.ts`](../lib/command-palette.ts.md), [`src/lib/localization.ts`](../lib/localization.ts.md), [`src/lib/panels.svelte.ts`](../lib/panels.svelte.ts.md), [`src/lib/skin-parts.ts`](../lib/skin-parts.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md), [`tests/ui/toolbar.js`](../../tests/ui/toolbar.js.md)

## Textos traducidos

Usa 14 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`env.detecting` · `env.favorite` · `env.refresh` · `env.search` · `palette.action.openRepl` · `settings.languageAuto` · `toolbar.adminBadge` · `toolbar.adminBadgeHint` · `toolbar.deps` · `toolbar.environment` · `toolbar.language` · `toolbar.projects` · `toolbar.scripts` · `toolbar.settings`

</details>
