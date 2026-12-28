# `src/lib/link-cache.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/link-cache.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): `invalidateLinkCache`: xterm guarda por fila los enlaces bajo el ratón y no los vuelve a pedir mientras el ratón siga en esa fila; tras cada escritura se olvida esa fila para que un enlace (URL u OSC 8) escrito bajo el ratón se detecte y abra con Ctrl+clic. Toca dos campos internos del `Linkifier`; `test:frontend-logic` comprueba que la versión de xterm los mantiene.

**Lo que dice el propio archivo:**

> Caché de enlaces de xterm bajo el ratón.
>
> xterm (6.0) pregunta a sus proveedores de enlaces (URL detectadas e
> hipervínculos OSC 8) por la fila que hay bajo el ratón y guarda la
> respuesta mientras el ratón siga en esa fila; solo la vuelve a pedir al
> cambiar de fila o al redimensionar. Si la salida de un programa escribe un
> enlace en la fila donde ya estaba el ratón, xterm sigue usando la respuesta
> de cuando estaba vacía: el enlace se pinta, pero ni se detecta ni abre con
> Ctrl+clic hasta salir de la fila y volver (lo encontró el E2E de enlaces con
> el hipervínculo OSC 8).
>
> No hay API pública para invalidarla, así que se tocan los dos campos
> internos del `Linkifier`. `scripts/test-frontend-logic.mjs` comprueba que la
> versión instalada de xterm los sigue teniendo.

*TypeScript · 34 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `invalidateLinkCache` | función | Olvida la fila de enlaces guardada: el siguiente movimiento del ratón vuelve a preguntar. Devuelve si encontró la caché. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md)
