# `src/components/Panel.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/Panel.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Contenedor común de los paneles, cabecera y cierre. Se desplaza la lista (`.panel-scroll`); sin alto para ella (`data-ui-short`, de `theme.ts::shortViewport`), el panel entero.

**Lo que dice el propio archivo:**

> Armazón común de los paneles de la barra: la caja flotante, su cabecera,
> el cierre al pulsar fuera o con Escape, y el redimensionado. El contenido
> lo pone cada panel.
>
> La caja se posiciona respecto a la VENTANA, no respecto al botón que la
> abre: así nunca se sale por el lado derecho ni queda más ancha que la
> ventana, que es lo que obligaba a maximizar para ver sus botones.
>
> El redimensionado va por asas propias y no por `resize: both` de CSS: esa
> pone su asa en la esquina INFERIOR DERECHA, y el panel está anclado por la
> derecha, así que ensanchar lo sacaría de la pantalla. Las asas están en el
> borde izquierdo y el inferior, que son los que crecen hacia dentro.

*Svelte 5 · 602 líneas*

## Propiedades del componente

`id`, `title`, `subtitle`, `error`, `false`, `count`, `countLabel`, `width`, `410`, `height`, `children`, `header`, `sideNav`, `false`, `footer`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`uiScale`

## Relaciones

**Usa:** [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/panels.svelte.ts`](../lib/panels.svelte.ts.md), [`src/lib/performance.ts`](../lib/performance.ts.md), [`src/lib/theme.ts`](../lib/theme.ts.md)

**Lo usan:** [`src/components/DependenciesPanel.svelte`](DependenciesPanel.svelte.md), [`src/components/ProjectsPanel.svelte`](ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](ScriptsPanel.svelte.md), [`src/components/SettingsPanel.svelte`](SettingsPanel.svelte.md), [`src/components/StorePanel.svelte`](StorePanel.svelte.md)

## Textos traducidos

Usa 2 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`common.close` · `panel.resizeHint`

</details>
