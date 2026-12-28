# `src/lib/browser-context-menu.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/browser-context-menu.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Quita el menú del clic derecho del navegador interno («Atrás», «Actualizar», «Imprimir») donde la app no pone uno suyo; lo deja en campos de texto y sobre texto seleccionado (`keepsBrowserContextMenu`, `installBrowserContextMenuFilter`).

**Lo que dice el propio archivo:**

> Menú del clic derecho del navegador interno (21-11, Romen: «al hacer clic
> derecho en ciertas zonas sale ese mensaje de html, ¿podemos quitarlo?»).
>
> WebView2 enseña su propio menú («Atrás», «Actualizar», «Guardar como»,
> «Imprimir», «Más herramientas») donde la app no pone uno suyo: la barra de
> pestañas vacía, los márgenes, los paneles. Nada de eso tiene sentido en una
> aplicación de escritorio y «Atrás»/«Actualizar» pueden recargar la interfaz.
>
> Se deja solo donde ayuda: en un campo de texto (cortar, copiar, pegar) y
> sobre texto seleccionado (copiar). Los menús propios de la app (terminal,
> pestañas, explorador) llaman antes a `preventDefault` y no llegan aquí.

*TypeScript · 55 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `ContextMenuTarget` | interfaz | Lo justo de un elemento para decidir, sin depender del DOM real. |
| `keepsBrowserContextMenu` | función | `true`: se deja el menú del navegador (campo de texto o texto seleccionado). |
| `installBrowserContextMenuFilter` | función | Instala el filtro en la ventana. Devuelve cómo quitarlo. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/main.ts`](../main.ts.md)
