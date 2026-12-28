# `src/components/ProgramsSettings.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/ProgramsSettings.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): La pestaña Programas de Ajustes: una tarjeta por programa instalado, el control de cada ajuste, «Deshacer el último cambio» y los no instalados.

**Lo que dice el propio archivo:**

> Ajustes de los programas de la terminal (22-11, Romen: «añadir ajustes
> para las aplicaciones de la terminal y no solo para la terminal»). Cada
> valor se guarda donde lo lee el propio programa (`config/programs.rs`),
> así vale igual dentro y fuera de WTerminal.
>
> 23-11: lo guardado sale al momento (caché) y lo de ahora llega detrás;
> cada programa en su desplegable, con cuántos ajustes cambiaste; los
> desplegables enseñan el valor de verdad en vez de «lo que trae el
> programa», salvo cuando no se sabe cuál es.

*Svelte 5 · 367 líneas*

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`applyProgramDefaults`

## Relaciones

**Usa:** [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/components/SettingsPanel.svelte`](SettingsPanel.svelte.md)

## Textos traducidos

Usa 10 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`settings.applyProgramDefaults` · `settings.applyProgramDefaultsHint` · `settings.loading` · `settings.programsChanged` · `settings.programsDefault` · `settings.programsIntro` · `settings.programsMissing` · `settings.programsRefreshing` · `settings.programsSource` · `settings.programsUndo`

</details>
