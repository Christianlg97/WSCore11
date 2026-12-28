# `scripts/test-e2e-footer-paint.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/test-e2e-footer-paint.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Lectura de PNG con sus cinco filtros y pie en su sitio, pintado en otro sitio o sin pintar.

**Lo que dice el propio archivo:**

> Prueba de tests/e2e/footer-paint.mjs con PNG hechos aquí: que lea las
> filas de la raya magenta con los cinco filtros de PNG y que distinga el pie
> en su sitio, pintado en otro sitio o sin pintar.

*JavaScript (Node) · 90 líneas · lo ejecuta `npm run test:e2e-footer-paint`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `chunk` | función | — |
| `png` | función | RGBA `width`×`height`, gris oscuro con la raya magenta en `markRows`, cada fila con su filtro (0 a 4, en turno). |

## Relaciones

**Usa:** [`tests/e2e/footer-paint.mjs`](../tests/e2e/footer-paint.mjs.md)
