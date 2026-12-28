# `src/lib/server-repls.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/server-repls.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Los REPL que son clientes de un servidor (MySQL, PostgreSQL, Redis…): `serverReplExample` da la orden de ejemplo que enseña el aviso de `App.svelte` cuando se cierran porque el servidor no responde.

**Lo que dice el propio archivo:**

> REPL que son clientes de un servidor: sin él se cierran con el error de su
>  programa, que no dice qué hacer. Cada uno, con una orden de ejemplo para
>  abrirlo desde una shell con los datos del usuario.

*TypeScript · 16 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `serverReplExample` | función | `lang:mysql`, `plugin:lang:mysql` o `wsl:Ubuntu:lang:mysql`. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/App.svelte`](../App.svelte.md)
