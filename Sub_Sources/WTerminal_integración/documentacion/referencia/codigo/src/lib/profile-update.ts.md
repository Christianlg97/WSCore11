# `src/lib/profile-update.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/profile-update.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): El aviso de guardar en el perfil los ajustes cambiados (21-11): `preferencesFingerprint` (huella sin lo que la app escribe sola), `latestProfile` y `shouldOfferProfileUpdate`. App compara la huella al abrir y al cerrar Ajustes.

**Lo que dice el propio archivo:**

> El aviso de guardar en el perfil los ajustes cambiados (21-11, Romen:
> «cuando cambias algún ajuste, no ofrece guardarlo»).
>
> Se compara la huella de los ajustes al abrir Ajustes con la de al cerrarlo.
> No cuenta lo que la app escribe sola (el tamaño de la terminal), igual que `customized_preferences` en el backend.

*TypeScript · 62 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SELF_WRITTEN_PREFERENCES` | constante | — |
| `preferencesFingerprint` | función | Huella estable de los ajustes que elige el usuario. |
| `fingerprintWhenSettled` | función | La huella de los ajustes en cuanto acaben los guardados que ya estaban en marcha (`pending`), sin esperar a los que se encolen después. Al cerrar Ajustes con un cambio, su guardado automático sigue en vuelo; si se vuelve a abrir enseguida, la huella «de antes» salía sin ese cambio y, al deshacer algo en la nueva sesión, no se ofrecía guardar en el perfil (build 120, intermitentes, 08-12). `read` se registra ya en la cola: corre antes que cualquier guardado posterior. |
| `fingerprintDiff` | función | Qué ajustes cambian de una huella a otra (para el registro: por qué se ofreció o no guardar en el perfil). |
| `latestProfile` | función | El perfil que se ofrece actualizar: el guardado más reciente. |
| `shouldOfferProfileUpdate` | función | Si al cerrar Ajustes hay que ofrecer guardar en el perfil. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`viewportCols`, `viewportRows`

## Relaciones

**Usa:** [`src/lib/types.ts`](types.ts.md)

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/App.svelte`](../App.svelte.md)
