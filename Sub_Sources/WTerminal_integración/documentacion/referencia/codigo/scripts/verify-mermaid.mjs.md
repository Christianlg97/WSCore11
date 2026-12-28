# `scripts/verify-mermaid.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/verify-mermaid.mjs`

**Lo que dice el propio archivo:**

> Los diagramas de la documentación se escriben a mano, pero que se dibujen se
> comprueba solo (13-12): cada bloque ```mermaid de README.md y de
> documentacion/ se renderiza con Mermaid fijado en un Edge o Chrome sin
> ventana. Falla si alguno no compila.
>
>   node scripts/verify-mermaid.mjs [--strict] [--out <carpeta>]
>
> Sin navegador o sin red no se puede comprobar: avisa y sale bien, salvo con
> --strict. --out guarda cada diagrama como SVG y `diagramas.json` con el
> resumen; `scripts/build-report.mjs` lo usa para enseñarlos en el informe.
> El navegador se busca en WTERMINAL_MERMAID_BROWSER, en las rutas de Edge y
> Chrome de Windows (también EdgeCore, el de las ediciones LTSC) y en el PATH.

*JavaScript (Node) · 178 líneas · lo ejecuta `npm run check:diagrams`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MERMAID_VERSION` | constante | Versión fijada: la misma que dibuja GitHub, para no aceptar sintaxis nueva. |
| `mermaidBlocks` | función | Los bloques Mermaid de un texto, con la línea donde empieza cada uno. |
| `collectDiagrams` | función | Todos los diagramas escritos a mano: README raíz y documentacion/. |
| `findBrowser` | función | El primer Edge o Chrome que haya, o null. |
| `renderPageHtml` | función | La página que dibuja los diagramas y deja el resultado en el DOM. |
| `checkDiagrams` | función | Dibuja todos los diagramas. Devuelve { status, browser, total, failed, ... }: status es 'ok', 'failed' o 'skipped' (sin navegador o sin Mermaid). |

## Relaciones

**Usa:** [`scripts/lib/docs.mjs`](lib/docs.mjs.md)

**Lo usan:** [`scripts/build-report.mjs`](build-report.mjs.md), [`scripts/test-build-report.mjs`](test-build-report.mjs.md)
