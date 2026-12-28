# `src/components/SettingsResetDialog.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/SettingsResetDialog.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Diálogo de «Restablecer» (13-11): casillas por pestaña y por apartado, cada una con lo que hace y su riesgo; nada marcado de entrada, el foco en «Cancelar» y un resumen en rojo si se marca algo que borra cosas tuyas. Confirma con las preferencias de esos apartados.

**Lo que dice el propio archivo:**

> Confirmación de «Restablecer» (13-11, Romen): antes un clic devolvía todo
> a fábrica sin avisar. Aquí se elige qué apartados, cada uno con lo que
> hace y su riesgo, y nada viene marcado: «Cancelar» es lo que se enfoca.

*Svelte 5 · 399 líneas*

## Relaciones

**Usa:** [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/settings-reset.ts`](../lib/settings-reset.ts.md), [`src/lib/settings-tabs.ts`](../lib/settings-tabs.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/components/SettingsPanel.svelte`](SettingsPanel.svelte.md)

## Textos traducidos

Usa 16 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`common.cancel` · `profileOffer.failed` · `profileOffer.saving` · `settings.resetDialog.all` · `settings.resetDialog.confirm` · `settings.resetDialog.confirmAll` · `settings.resetDialog.dangerSummary` · `settings.resetDialog.intro` · `settings.resetDialog.noProfile` · `settings.resetDialog.none` · `settings.resetDialog.profiles` · `settings.resetDialog.riskCaution` · `settings.resetDialog.riskDanger` · `settings.resetDialog.riskSafe` · `settings.resetDialog.title` · `settings.saveProfileNow`

</details>
