# `src/lib/settings-tabs.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/settings-tabs.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Las nueve categorías de Ajustes, en su orden: la única lista, para el panel, «Restablecer», los avisos y las pruebas.

**Lo que dice el propio archivo:**

> Las categorías de Ajustes, en su orden. Es la única lista: la usan el panel,
> «Restablecer», los avisos apagados, la guía y sus pruebas, así que un ajuste
> que cambie de sitio cambia en todos a la vez. Los ids no se renombran: los
> usan las pruebas y los enlaces (`settings-tab-<id>`).

*TypeScript · 24 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SETTINGS_TABS` | constante | — |
| `SettingsTabId` | tipo | — |
| `settingsTabLabel` | función | — |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/SettingsResetDialog.svelte`](../components/SettingsResetDialog.svelte.md), [`src/lib/first-steps.ts`](first-steps.ts.md), [`src/lib/notices.ts`](notices.ts.md), [`src/lib/settings-reset.ts`](settings-reset.ts.md)

## Textos traducidos

Usa 9 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`settings.about` · `settings.aiTab` · `settings.application` · `settings.environmentsTab` · `settings.integration` · `settings.personalization` · `settings.profilesTab` · `settings.programs` · `settings.terminal`

</details>
