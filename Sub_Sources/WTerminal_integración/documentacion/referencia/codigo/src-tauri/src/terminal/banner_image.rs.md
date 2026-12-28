# `src-tauri/src/terminal/banner_image.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/banner_image.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Imagen propia del banner: `banner_image_read` la valida por su firma (`image_mime`: PNG, JPEG, GIF, WebP, BMP, ICO, SVG con `<svg`) y tamaño (`MAX_BANNER_IMAGE_BYTES`, 8 MB) y la devuelve como `data:`.

**Lo que dice el propio archivo:**

> Imagen propia del banner.
>
> El backend solo reserva un margen a la izquierda del banner
> (`system_info::banner_image_padding`); la imagen la pinta el frontend como
> una decoración de xterm anclada a la línea del título, así ConPTY nunca la
> ve y su cursor sigue donde xterm lo espera. Aquí se lee la imagen que elige
> el usuario y se entrega como `data:`: solo formatos reconocibles por su
> firma y de un tamaño razonable.

*Rust · 128 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `banner_image_read` | `path: String` | `readBannerImage` | [`src/lib/appState.svelte.ts`](../../../src/lib/appState.svelte.ts.md) | `banner:imageRead`: la imagen propia del banner como `data:`. |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MAX_BANNER_IMAGE_BYTES` | constante | Más que suficiente para un logo; evita mandar al WebView un archivo enorme elegido por error. |
| `image_mime` | función | Tipo MIME por la firma del archivo. La extensión solo cuenta para SVG, que es texto, y aun así debe contener una etiqueta `<svg`. |
| `read_data_url` | función | Lee la imagen y la devuelve como URL `data:`. |

## Lo que garantizan sus pruebas

2 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La imagen se reconoce por su firma y no por la extension
- Se entrega como data url y se rechaza lo que no es imagen
