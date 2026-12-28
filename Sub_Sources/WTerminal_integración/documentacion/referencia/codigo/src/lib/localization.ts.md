# `src/lib/localization.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/localization.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Comparación y búsqueda localizada; texto de marca por plataforma.

**Lo que dice el propio archivo:**

> Utilidades puras de idioma e identidad compartidas por todos los paneles.
> Mantenerlas aquí evita que cada vista fije por su cuenta el español o una
> de las dos marcas de la aplicación.

*TypeScript · 89 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `foldLocalized` | función | — |
| `includesLocalized` | función | — |
| `compareLocalized` | función | — |
| `messageTranslator` | función | Traduce los mensajes que redacta Rust con las frases de `locales/messages/`: `{}` es lo que rellena cada mensaje, que a su vez puede ser otro («No se pudo leer X: la carpeta ya no existe»). |
| `translateMessages` | función | — |
| `platformBrandText` | función | Adapta textos compartidos a la identidad real de la build. Los reemplazos largos van primero para no convertir “WTerminal Projects” en “LTerminals”. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/CommandPalette.svelte`](../components/CommandPalette.svelte.md), [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md), [`src/components/ExplorerSidebar.svelte`](../components/ExplorerSidebar.svelte.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/components/Toolbar.svelte`](../components/Toolbar.svelte.md), [`src/lib/api.ts`](api.ts.md), [`src/lib/appState.svelte.ts`](appState.svelte.ts.md)
