# `src/lib/banner-image.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/banner-image.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Imagen a la izquierda del banner: `findBannerBlocks` reconoce cada banner por su título tras un margen de 10 a 42 espacios, el que dejó el backend al imprimirlo (`bannerImagePadding`, `BANNER_IMAGE_GAP` igual que en Rust) y `attachBannerImages` coloca una decoración de xterm anclada a ese título (encima del margen y centrada en él con el mismo hueco a cada lado, `bannerImageBox`, y también debajo, `bannerImageHeight`, para que un prompt pegado al banner no toque la imagen; sin pasar por ConPTY), la retira si el texto cambia y sigue a la configuración y a la imagen elegida.

**Lo que dice el propio archivo:**

> Imagen a la izquierda del banner del sistema.
>
> El backend compone el banner en lo que queda tras un margen de
> `columnas + BANNER_IMAGE_GAP` espacios (`system_info::banner_image_padding`),
> y esos espacios llegan igual a ConPTY y a xterm. La imagen no pasa nunca por
> ConPTY, así que su cursor sigue donde xterm lo espera: es una decoración de
> xterm anclada a la línea del título, encima de ese margen y con el mismo
> hueco contra el borde que contra el texto (`bannerImageBox`). El banner se
> reconoce por su título precedido de un margen de entre 10 y 42 espacios (8 a
> 40 columnas más la separación), lo que cubre por igual el banner inicial,
> `:banner`, `clear`, `sysinfo` y los repintados de ConPTY; cada banner recibe
> una imagen del ancho de su propio margen, así que uno impreso antes de
> cambiar el ancho en Ajustes sigue bien cubierto. La decoración se desplaza
> con el texto y desaparece con él (al limpiar, al salir del historial o si
> otra salida lo sobrescribe).

*TypeScript · 268 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `BANNER_IMAGE_GAP` | constante | Columnas entre la imagen y el texto; igual que `BANNER_IMAGE_GAP` en Rust. |
| `bannerImageHeight` | función | Alto de la imagen dentro de las filas del banner: deja debajo el mismo hueco que a los lados (`BANNER_IMAGE_GAP` columnas, medidas con el ancho de celda real). El banner acaba en su última línea de datos y lo siguiente lo pone la shell: cmd y Git Bash dejan una línea en blanco antes del prompt, pero PowerShell 7, bash de WSL o NSudo lo pintan en la fila de al lado y quedaba pegado al borde de la imagen. |
| `BANNER_IMAGE_MIN_COLUMNS` | constante | Columnas posibles de la imagen (`bannerImageColumns`, 8–40). |
| `BANNER_IMAGE_MAX_COLUMNS` | constante | — |
| `BannerImageConfig` | interfaz | — |
| `BannerBlock` | interfaz | — |
| `bannerImagePadding` | función | Margen que deja el backend: las columnas de la imagen más la separación. |
| `bannerImageBox` | función | Celdas del margen que ocupa la imagen: el mismo hueco (`BANNER_IMAGE_GAP`) contra el borde de la ventana que contra el texto. Ocupar todo el margen la centraba solo cuando la limitaba el alto (banner compacto); en el grande, más alto que ancho, la limita el ancho y quedaba pegada al borde izquierdo. |
| `findBannerBlocks` | función | Bloques de banner en unas líneas de texto (sin espacios al final). Un bloque empieza en una línea que es un margen de entre 10 y 42 espacios seguido exactamente del título, y sigue mientras las líneas tengan ese mismo margen y texto justo después. Un título suelto, sin al menos una línea de datos, no cuenta: sería otra salida que lo menciona. |
| `BannerImageController` | interfaz | — |
| `attachBannerImages` | función | Coloca y retira las imágenes de los banners visibles. Se revisa la vista tras cada escritura (como mucho una vez por fotograma), al redimensionar y al desplazarse; los banners que salen de la vista conservan su imagen. La primera escritura de cada fotograma se revisa en el acto, antes de que xterm pinte: esperar al fotograma siguiente dejaba ver el texto sin su imagen. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`scripts/verify-test-surface.mjs`](../../scripts/verify-test-surface.mjs.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md)
