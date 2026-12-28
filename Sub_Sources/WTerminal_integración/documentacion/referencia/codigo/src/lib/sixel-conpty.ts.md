# `src/lib/sixel-conpty.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/sixel-conpty.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Imágenes Sixel alineadas con ConPTY: ConPTY las mide como un VT340 (celda virtual de 10×20 y píxel 2:1 salvo atributos de trama) y baja `floor(alto·aspecto/20)` filas; antes de que `@xterm/addon-image` coloque la imagen se encaja, sin deformarla, en esa caja de celdas para que el cursor de xterm acabe en la misma fila. Solo en Windows.

**Lo que dice el propio archivo:**

> Imágenes Sixel alineadas con ConPTY.
>
> ConPTY deja pasar el Sixel hasta xterm, pero también lo interpreta para
> mover su propio cursor, y lo hace como un VT340: cada celda mide 10×20
> píxeles virtuales y cada píxel Sixel ocupa `aspecto` píxeles de alto (2:1
> si la imagen no dice otra cosa). Tras una imagen de 60 píxeles, ConPTY ha
> bajado seis filas. El complemento de imágenes de xterm usa la celda real
> (unos 8×21 px) y habría bajado dos: a partir de ahí cada uno está en una
> fila distinta y el eco de la orden siguiente sale despegado del prompt.
>
> Windows Terminal lo resuelve escalando la imagen a esa celda virtual. Aquí
> se hace lo mismo justo antes de que el complemento la coloque: la imagen
> ocupa la caja de celdas que ha contado ConPTY, se dibuja sin deformarse
> dentro de ella y el cursor de xterm acaba en la misma fila que el de ConPTY.

*TypeScript · 161 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `VT340_CELL` | constante | Celda virtual del VT340 que usa ConPTY para medir imágenes Sixel. |
| `CellSize` | interfaz | — |
| `SixelBox` | interfaz | — |
| `sixelPixelAspect` | función | Alto de cada píxel Sixel respecto a su ancho. Los atributos de trama (`"Pan;Pad;Ph;Pv`) mandan; si no están, lo decide el primer parámetro del DCS según la tabla de DEC. |
| `sixelHasRaster` | función | ¿La imagen empieza con atributos de trama (`"Pan;Pad;Ph;Pv`)? |
| `conptySixelBox` | función | Caja de celdas que reserva ConPTY para una imagen de `width`×`height` píxeles Sixel. Sin atributos de trama, ConPTY deja el cursor en la fila donde empezaría la banda siguiente (`floor(v)` filas más abajo). Con ellos (`"Pan;Pad;Ph;Pv`, lo que mandan chafa, img2sixel o fastfetch) conoce el alto de antemano y lo deja en la fila de su último píxel (`ceil(v) - 1`). Solo cambia cuando la imagen ocupa un número exacto de celdas (23-11: una de 60 px a 1:1 dejaba xterm una fila por debajo y, con el alto de línea 1,2, la orden siguiente salía descolocada). El complemento de xterm deja el cursor en la última fila de la imagen (`filas - 1`), así que la caja mide esas filas más una. |
| `alignSixelWithConpty` | función | Engancha el complemento de imágenes para que cada Sixel ocupe las celdas que cuenta ConPTY. Devuelve la función que deshace el enganche. Si la versión del complemento no expone lo necesario no hace nada: la imagen se verá igual, pero sin esta corrección. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md)
