# `src/lib/settings-fill.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/settings-fill.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Lo que Ajustes enseña del sistema (integración con Windows, PATH, plugins, perfiles): `fillWhenReady` lo rellena cuando llega, sin que el panel lo espere, y respeta lo que el usuario cambió mientras tanto.

**Lo que dice el propio archivo:**

> Lo que Ajustes enseña del sistema y no hace falta para usar el panel (25-12):
> la integración con Windows, el PATH, los plugins y los perfiles. Antes el
> panel esperaba a todo eso para enseñarse, y con 117 extensiones la primera
> consulta tardaba medio segundo: se veía «Cargando preferencias…» y un clic de
> ese rato no hacía nada. Ahora cada cosa se rellena sola cuando llega.

*TypeScript · 28 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Fill` | interfaz | — |
| `fillWhenReady` | función | Pide un dato y lo pone cuando llega. Si mientras tanto el usuario lo cambió con su interruptor, vale lo del interruptor: la respuesta es de antes. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md)
