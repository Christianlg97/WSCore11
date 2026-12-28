# `src-tauri/src/platform/system_info.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/system_info.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Datos de sistema y hardware para banner e información. `build_banner`/`build_banner_with` componen el banner; con la imagen activada lo hacen en lo que queda tras el margen de `banner_image_padding` y desplazan cada línea con espacios.

**Lo que dice el propio archivo:**

> Panel de información del sistema estilo fastfetch/neofetch, que se imprime
> una vez como salida normal al abrir cada pestaña y bajo demanda con
> `sysinfo` o `:banner preset full`.
>
> Port de `electron/main/systemInfo.js`. Donde el original usaba el módulo
> `os` de Node, aquí está el crate `sysinfo`; el resto (identidad real del SO,
> GPU, discos) sigue leyéndose igual: del registro en Windows, de
> `/etc/os-release` en Linux y de `sw_vers` en macOS.

*Rust · 2563 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `clean_identity_value` | función | Quita adornos que no aportan (emojis, tildes decorativas de los nombres personalizados tipo "🚀 ~ LTerminal 10 ~ 🚀") y colapsa espacios: el banner se escribe en un archivo que la consola lee en su propia página de códigos, donde cualquier carácter no ASCII acabaría como "?". |
| `OsIdentity` | estructura | — |
| `os_identity` | función | — |
| `banner_data_ready` | función | Indica si ya están disponibles todos los datos lentos para una impresión explícita del banner. |
| `hardware_data_ready` | función | — |
| `disks_data_ready` | función | — |
| `prewarm_hardware_info` | función | Precarga el snapshot estático en segundo plano. Con una caché válida es una lectura local mínima; en el primer arranque las sondas se ejecutan en paralelo y el hilo que construya el banner comparte ese mismo resultado. |
| `motherboard_info` | función | — |
| `gpu_info` | función | — |
| `ram_speed_info` | función | — |
| `LOW_PANE_BANNER_MIN_ROWS` | constante | Filas desde las que una casilla baja (menos de 12) lleva el banner de una línea: la línea más las cinco filas de trabajo y el prompt. |
| `BANNER_IMAGE_GAP` | constante | Columnas de separación entre la imagen del banner y su texto. |
| `BANNER_IMAGE_MIN_TEXT_COLUMNS` | constante | Lo que debe quedarle al texto para que la imagen tenga sitio. |
| `banner_image_padding` | función | Margen izquierdo que se reserva para la imagen del banner: sus columnas más la separación, o 0 si está apagada o el panel es tan estrecho que el texto se quedaría sin sitio. El frontend reconoce el banner por su título precedido de exactamente este margen (`src/lib/banner-image.ts`). |
| `build_banner` | función | — |
| `banner_preferences` | función | Las preferencias del banner. Las pruebas unitarias deben ser reproducibles y no depender del settings.json del usuario que lanza `cargo test`; la imagen tiene las suyas (`build_banner_with`) y las demás miden el texto sin margen. |
| `BannerFacts` | estructura | Lo que cuenta el banner de este equipo. Leerlo es lo que tarda; componer el texto para un tamaño, no. |
| `BannerFacts::read` | función | — |
| `build_banner_with` | función | `build_banner` con unas preferencias y unos datos concretos. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`bannerHiddenItems`, `bannerImage`, `bannerImageColumns`

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/identity.rs`](../config/identity.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/config/skins.rs`](../config/skins.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/terminal/current_dir.rs`](../terminal/current_dir.rs.md)

**Lo usan:** [`src-tauri/src/system/mod.rs`](../system/mod.rs.md)

## Lo que garantizan sus pruebas

45 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El modelo de cpu se lee entero y sin relleno
- Cada disco se muestra con su capacidad sin ruta completa
- Cuatro pantallas pueden usar un resumen de discos
- Las rutas de montaje largas se acortan a su carpeta final
- El banner vertical compacto conserva la informacion esencial
- El banner compacto separa titulo y sistema
- La cache de hardware exige esquema y maquina correctos
- La cache de hardware se reabre sin perder campos
- Los emojis y adornos desaparecen del nombre
- Los espacios repetidos se colapsan
- Las tildes normales se conservan
- Un valor vacio no rompe nada
- Los tamanos se muestran en gigabytes
- El uptime omite los tramos vacios pero nunca los minutos
- El porcentaje de uso no divide por cero
- Se parsea la salida de reg query
- Una clave de registro vacia no da valores
- Se lee el nombre bonito de os release
- Wmic devuelve la primera tarjeta tras la cabecera
- Lspci se queda con el modelo
- Gpu quita el sufijo tecnico y prefiere el modelo comercial
- Gpu prefiere el registro si wmi devuelve un adaptador generico
- La caja alinea las columnas y cierra a la misma anchura
- El banner real se genera con los datos universales del sistema
- El banner legible mantiene un formato compacto unico
- Una casilla baja lleva el banner de una linea y una minima ninguno
- El banner mantiene el mismo formato al cambiar la rejilla
- El banner compacto conserva datos esenciales sin rutas de disco
- Una rejilla mantiene el mismo formato en todas sus casillas
- El uptime tiene linea propia en compacto
- Cinco filas de trabajo dejan el banner fuera
- Una casilla demasiado baja no deja la cola del banner
- La imagen reserva su margen solo si el texto sigue cabiendo
- Con imagen cada linea del banner empieza tras el mismo margen
- El banner abre con el nombre de la terminal
- Un nombre vacio usa la identidad de la build
- El nombre abre el banner
- Ninguna linea del banner pasa del ancho de la terminal
- El banner de ancho extremo no desborda ni pierde su cabecera
- Cada panel de una rejilla recibe un banner autocontenido
- En una casilla muy estrecha el banner pierde el marco
- Sin saber el ancho se supone una terminal de ochenta
- Lo que no cabe se recorta con puntos suspensivos
- El banner traducido usa las etiquetas del catalogo
- La identidad del sistema nunca queda vacia

## Textos traducidos

Usa 15 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`banner.cpu` · `banner.datetime` · `banner.drives` · `banner.environment` · `banner.gpu` · `banner.hardware` · `banner.kernel` · `banner.memory` · `banner.motherboard` · `banner.pc` · `banner.session` · `banner.storage` · `banner.system` · `banner.unknown` · `banner.uptime`

</details>
