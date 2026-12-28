# `scripts/lib/docs.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `scripts/lib/docs.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Dónde está la documentación para los verificadores: `docsFiles`, `docsFolder` y `docsCorpus` (README raíz más `documentacion/`, sin la referencia generada).

**Lo que dice el propio archivo:**

> La documentación del proyecto (13-12): el README raíz es el índice y el
> contenido está en documentacion/, una página por tema. Los verificadores
> que antes leían un único README.md leen de aquí.

*JavaScript (Node) · 40 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `DOCS_DIR` | constante | — |
| `GENERATED_DOCS_DIR` | constante | La referencia del código la genera un script: no cuenta como texto escrito. |
| `docsFiles` | función | Las páginas `.md` de una carpeta de la documentación (recursivo, en orden). |
| `docsFolder` | función | El texto de todas las páginas de una carpeta, una detrás de otra. |
| `docsCorpus` | función | Todo lo escrito a mano: el README raíz y documentacion/ (sin la referencia generada). |

## Relaciones

**Lo usan:** [`scripts/verify-flow-documentation.mjs`](../verify-flow-documentation.mjs.md), [`scripts/verify-mermaid.mjs`](../verify-mermaid.mjs.md), [`scripts/verify-test-surface.mjs`](../verify-test-surface.mjs.md)
