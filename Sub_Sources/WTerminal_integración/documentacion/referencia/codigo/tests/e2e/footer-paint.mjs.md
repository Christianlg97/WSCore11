# `tests/e2e/footer-paint.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `tests/e2e/footer-paint.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Lee la captura de WebDriver (PNG) y comprueba que el pie de Ajustes se pinta donde lo pone el DOM (raya magenta del escenario `settings-nav`, 07-12).

**Lo que dice el propio archivo:**

> Dónde pinta de verdad la WebView el pie de Ajustes (07-12). En el equipo de
> Romen, la barra «Cambios guardados automáticamente / Restablecer» se quedó a
> media pantalla, encima de «Modo de permisos», tras abrir desplegables de
> Programas y moverse arriba y abajo. Si el DOM la coloca bien y aun así se ve
> en otro sitio, es la composición de la WebView, y eso solo se ve en los
> píxeles: el E2E le pone al pie una raya magenta arriba y aquí se busca en la
> captura.

*JavaScript (Node) · 113 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `decodePng` | función | PNG de 8 bits por canal (RGB o RGBA, sin entrelazar), el que devuelve WebDriver. Los CRC no se comprueban: la imagen viene del propio driver. |
| `isMark` | función | Magenta puro (el de la raya del E2E), con margen para el suavizado. |
| `markedRows` | función | Filas de la imagen donde al menos `minPixels` píxeles entre `x0` y `x1` son la marca. |
| `footerPaintProblem` | función | Compara dónde se ve la raya con dónde la pone el DOM (`expectedTop`, en píxeles CSS). `null` si cuadra; si no, qué pasa. `visible` dice si el DOM deja el borde superior del pie dentro de la zona que se ve del scroll. |

## Relaciones

**Lo usan:** [`scripts/test-e2e-footer-paint.mjs`](../../scripts/test-e2e-footer-paint.mjs.md), [`tests/e2e/smoke.mjs`](smoke.mjs.md)
