# `src/lib/settings-draft.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/settings-draft.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): El borrador de Ajustes mientras carga (09-12): `draftAfterLoad` pone lo que el usuario tocó mientras se leían los valores encima de lo recién leído, en vez de perderlo.

**Lo que dice el propio archivo:**

> El borrador de Ajustes mientras se cargan los valores (09-12).
>
> Al abrir Ajustes el panel sigue enseñando el borrador de la vez anterior
> mientras pide los valores al backend (y, desde la build 120, mientras acaba
> un guardado que seguía en vuelo). Al terminar, el borrador se rehacía con lo
> recién leído y lo que el usuario hubiera tocado en ese rato se perdía sin
> decir nada (build 121: la prueba marcó una casilla a los 80 ms de abrir y el
> cambio no llegó a guardarse). Ahora lo tocado mientras cargaba se vuelve a
> poner encima de lo recién leído.

*TypeScript · 35 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `changedFields` | función | Los campos de `current` que no valen lo mismo en `base`. |
| `draftAfterLoad` | función | El borrador al acabar de cargar: lo recién leído (`fresh`), encima lo que la sesión anterior cambió y aún no se había guardado (`unsaved`: cargar cancela su guardado automático) y encima lo que el usuario cambió mientras cargaba (de `atStart` a `now`). `edited` dice si hay algo que guardar. Volver a poner algo que ya llegó al backend no cambia nada. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md)
