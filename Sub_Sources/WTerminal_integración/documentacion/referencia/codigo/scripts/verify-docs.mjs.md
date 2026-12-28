# `scripts/verify-docs.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/verify-docs.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Existencia de enlaces y rutas locales documentadas.

*JavaScript (Node) · 118 líneas · lo ejecuta `npm run check:docs`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `isIgnored` | función | linux/build.sh aparta temporalmente la instalación Windows en un directorio `.node_modules.windows.<pid>`. No forma parte del árbol fuente y contiene README de terceros con enlaces relativos que no son responsabilidad del proyecto; ignorarlo evita falsos positivos durante la build cruzada. |
| `walk` | función | — |
| `headingAnchors` | función | Anclas de los encabezados con el mismo criterio que GitHub: minúsculas, fuera la puntuación (se conservan letras con tilde, números, `_` y `-`), espacios a guiones y `-1`, `-2`… para los repetidos. |
