# `src/components/FirstSteps.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/FirstSteps.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Las guías de primeros pasos (21-11; avanzada desde el 04-12): diálogo con los pasos de `first-steps.ts`, el resaltado del botón del que habla cada uno (`first-steps-highlight`), las órdenes para copiar (`first-steps-command`), el botón que abre la herramienta (`first-steps-action`, la guía se aparta y luego sigue en ese paso), «Siguiente», «Atrás», «Saltar», «Ver la guía avanzada» y «Empezar». Terminar o saltar la básica (también con Esc) apaga `showFirstSteps`. Apunta cuándo se vio (`first-steps.visible`, `data-shown-ms`). App la monta siempre, no con Ajustes, y esconde los avisos de abajo mientras se ve (`first-steps-active`).

**Lo que dice el propio archivo:**

> Primeros pasos (21-11, Romen: «al abrir la app por primera vez, el
> usuario va a tener que ver todos los popup, ¿por qué no un tour?»).
>
> Sale sola la primera vez (`showFirstSteps`), nunca en E2E salvo que la
> prueba la abra, y se puede volver a abrir desde Ajustes y la paleta.
> Mientras se ve, App esconde los avisos de abajo; al cerrarla salen.
> Cada paso resalta el botón del que habla, si está a la vista.
>
> 04-12: dos guías. La básica, un poco más amplia (atajos, explorador,
> órdenes internas), y una avanzada opcional con todo en detalle: enseña
> las órdenes para copiarlas y ofrece abrir cada herramienta. Al abrir una
> herramienta la guía se aparta y, al volver a abrirla, sigue en ese paso.

*Svelte 5 · 464 líneas*

## Propiedades del componente

`active`

## Eventos

- `winslim:open-panel` (emite)

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`applyProgramDefaults`, `showFirstSteps`

## Relaciones

**Usa:** [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/first-steps.ts`](../lib/first-steps.ts.md), [`src/lib/performance.ts`](../lib/performance.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md)

## Textos traducidos

Usa 15 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`firstSteps.advancedLabel` · `firstSteps.advancedOffer` · `firstSteps.back` · `firstSteps.commandsLabel` · `firstSteps.copied` · `firstSteps.copy` · `firstSteps.counter` · `firstSteps.done` · `firstSteps.next` · `firstSteps.skip` · `firstSteps.windowsApply` · `installer.defaultTerminal` · `installer.explorer` · `installer.path` · `settings.applyProgramDefaults`

</details>
