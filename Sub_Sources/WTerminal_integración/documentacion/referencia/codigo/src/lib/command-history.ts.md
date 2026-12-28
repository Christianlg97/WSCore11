# `src/lib/command-history.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/command-history.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Órdenes escritas, puro para probarlo en Node: `rememberCommand` (sin vacías, sin duplicados, sin pegados de varias líneas, hasta 1000) y `searchCommands` (palabras en cualquier orden, la más reciente primero). Solo recibe lo escrito sobre un prompt marcado con OSC 133.

**Lo que dice el propio archivo:**

> Las órdenes escritas en las pestañas, para buscarlas y volver a escribirlas.
>
> Solo entra lo tecleado sobre un prompt que la shell marcó con OSC 133: lo
> que se escribe mientras corre una orden (la contraseña de `sudo`, un
> `read -s`, un `Read-Host`) llega sin prompt y nunca se guarda. Vive en
> memoria y se pierde al cerrar la aplicación: cada shell ya guarda el suyo
> en disco. El módulo es puro para probarlo en Node con
> `scripts/test-frontend-logic.mjs`.

*TypeScript · 38 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MAX_HISTORY` | constante | Tantas como líneas de historial guarda cada pestaña (`terminalScrollback`): con 1000 se olvidaba lo que aún se podía ver subiendo (27-12). Es el valor de fábrica de `commandHistoryMax` (0: no recordar ninguna). |
| `rememberCommand` | función | Añade al final; una orden repetida sube al final en vez de duplicarse. |
| `searchCommands` | función | La más reciente primero. Cada palabra buscada tiene que aparecer, en cualquier orden y sin distinguir mayúsculas. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/HistorySearch.svelte`](../components/HistorySearch.svelte.md), [`src/lib/appState.svelte.ts`](appState.svelte.ts.md)
