# `src/lib/floating-tip.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/floating-tip.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Posición de tarjetas flotantes (`position: fixed`) dentro de un panel: `placeFloatingTip` calcula en coordenadas de la ventana junto a la fila (debajo, o encima si no caben unos 170 px) y `fitFloatingTip` devuelve el desplazamiento que mete la tarjeta ya medida dentro del panel por los cuatro lados, sin bucle si es más grande que él. La usa la tarjeta de carpetas de Ajustes.

**Lo que dice el propio archivo:**

> Rectángulo en coordenadas de la ventana, como `getBoundingClientRect`.

*TypeScript · 65 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `ViewportRect` | interfaz | Rectángulo en coordenadas de la ventana, como `getBoundingClientRect`. |
| `FloatingTipPlacement` | interfaz | Posición de una tarjeta flotante con `position: fixed`. |
| `FloatingTipOptions` | interfaz | — |
| `placeFloatingTip` | función | Coloca la tarjeta junto a la fila `anchor`, dentro de `bounds` (el panel), en coordenadas de la ventana. Un elemento `position: fixed` se resuelve respecto a la ventana: `container-type` no crea bloque contenedor para él (solo `transform`, `filter` o `contain: layout` lo harían), así que unas coordenadas relativas al panel la dibujaban desplazada fuera de él. Debajo de la fila si caben unos `expectedHeight` píxeles; si no, encima. |
| `fitFloatingTip` | función | Desplazamiento que mete la tarjeta ya pintada (`tip`, medida en la ventana) dentro de `bounds`. Al medir el resultado real también corrige un bloque contenedor inesperado o una altura distinta de la supuesta. Si la tarjeta es más grande que el contenedor, manda el borde superior o izquierdo, de modo que la vuelta siguiente ya no la mueve. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md)
