# `src/lib/panels.svelte.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/panels.svelte.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Panel activo y navegación entre superficies.

**Lo que dice el propio archivo:**

> Qué panel lateral está abierto.
>
> En la versión Electron cada panel era un `<div class="hidden">` y quien lo
> abría iba escondiendo los otros cuatro a mano, uno por uno, en cada sitio
> desde el que se pudiera abrir alguno. Aquí solo hay un valor: abrir uno
> cierra el anterior sin que nadie tenga que acordarse de los demás.

*TypeScript · 45 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PanelId` | tipo | — |
| `panels` | constante | — |

## Relaciones

**Usa:** [`src/lib/performance.ts`](performance.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md), [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md), [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md), [`src/components/Panel.svelte`](../components/Panel.svelte.md), [`src/components/ProjectsPanel.svelte`](../components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/StorePanel.svelte`](../components/StorePanel.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/components/Toolbar.svelte`](../components/Toolbar.svelte.md)
