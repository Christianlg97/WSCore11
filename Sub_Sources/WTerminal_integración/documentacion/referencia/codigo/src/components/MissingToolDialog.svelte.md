# `src/components/MissingToolDialog.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/MissingToolDialog.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): El popup de herramienta que falta (20-12): sale cuando un panel pide algo que no está instalado (clonar sin Git, entrar en GitHub sin `gh`). «Sí» lanza su instalación con `runInstallAction` en una pestaña, a la vista; «No» lo cierra, «Más tarde» no vuelve a ofrecerlo en esta sesión y «No volver a mostrar» apaga `suggestMissingTools`. Lo abre `app.offerToolInstall`.

**Lo que dice el propio archivo:**

> El popup de «falta una herramienta» (20-12, Romen: «ante errores como
> este, no solo informar al usuario, si no aparecer un popup, con las
> opciones de siempre, sí, no, más tarde y no volver a mostrar, ofreciendo
> instalar dicha herramienta directamente, para no buscarla, o
> confundirse»).
>
> «Sí» lanza la acción del catálogo en una pestaña, a la vista, como el
> botón «Instalar» de Entorno y dependencias; cuando termina, la app repite
> la detección sola (`appState` › `noteCommandFinished`) y la herramienta
> se puede usar sin reiniciar. Si en este sistema no hay instalación
> automática, «Sí» abre Entorno y dependencias.

*Svelte 5 · 211 líneas*

## Relaciones

**Usa:** [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md)

## Textos traducidos

Usa 11 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`deps.actionFailed` · `missingTool.installing` · `missingTool.later` · `missingTool.no` · `missingTool.noTab` · `missingTool.question` · `missingTool.questionManual` · `missingTool.title` · `missingTool.yes` · `missingTool.yesManual` · `notice.never`

</details>
