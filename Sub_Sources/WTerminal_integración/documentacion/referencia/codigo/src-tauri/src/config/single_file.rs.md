# `src-tauri/src/config/single_file.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/single_file.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Portable de un solo `.exe`: lee los archivos añadidos tras la imagen PE (respetando una firma Authenticode posterior), coloca `conpty.dll`/`OpenConsole.exe` en `%LOCALAPPDATA%\WTerminal\runtime\<huella>` verificados por SHA-256, saca el instalador de WebView2 (solo lo lleva la variante Offline) si falta el runtime y valida el `-Portable.exe` que descarga el actualizador.

**Lo que dice el propio archivo:**

> El portable de un solo archivo: lo que el ejecutable lleva dentro.
>
> `WTerminal-<versión>-Portable.exe` es el mismo `wterminal.exe` de la
> carpeta unpacked con sus archivos de apoyo (`conpty.dll`,
> `OpenConsole.exe`, el instalador de WebView2 y los avisos de terceros)
> añadidos al final del archivo, fuera de la imagen PE. Windows no carga esa
> cola al arrancar el proceso: solo se lee la parte que hace falta y cuando
> hace falta. Así el portable se abre con un doble clic, sin el diálogo de un
> autoextraíble ni una carpeta descomprimida en `%TEMP%`.
>
> Formato (lo escribe `scripts/create-single-file-portable.mjs`):
>
> ```text
> [imagen PE][archivo 1]…[archivo N][índice JSON][cola de 32 bytes]
> ```
>
> La cola son tres `u64` little-endian (inicio de los archivos, posición y
> longitud del índice) seguidos de la marca `WTPORT01`. Si el ejecutable se
> firma después con Authenticode, la firma queda detrás: la búsqueda empieza
> donde la cabecera PE declara la tabla de certificados.

*Rust · 705 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MAGIC` | constante | Marca final de la cola. Va al final para que el último byte nunca sea cero y el relleno que añade una firma posterior no se confunda con la cola. |
| `CONPTY_FILES` | constante | Lo que necesita la terminal para usar su propio ConPTY. |
| `HANDOFF_FILES` | constante | El proxy COM del traspaso de consolas (terminal predeterminada de Windows, `platform/default_terminal.rs`). Se saca solo si se usa. |
| `WEBVIEW2_INSTALLER` | constante | Instalador de WebView2 que se ejecuta solo si falta el runtime. |
| `Entry` | estructura | — |
| `Payload` | estructura | Los archivos embebidos en un ejecutable concreto. |
| `current` | función | El contenido embebido del ejecutable que está corriendo, o `None` si es el `wterminal.exe` normal de la carpeta unpacked o del instalador. |
| `is_single_file` | función | `true` si esta copia es el portable de un solo archivo. |
| `runtime_cache_root` | función | Dónde se dejan los archivos que el portable necesita en disco: `%LOCALAPPDATA%\WTerminal\runtime` (datos locales, no itinerantes). En E2E vive dentro del perfil aislado de la prueba. |
| `Payload::read` | función | Lee el índice de `path`. `Ok(None)` si el archivo no lleva contenido embebido; `Err` si lo lleva pero el índice no es coherente. |
| `Payload::entry` | función | — |
| `Payload::extract` | función | Escribe `name` en `destination` comprobando su SHA-256 por el camino. Se escribe a un temporal junto al destino y se renombra al final: otra instancia que arranque a la vez nunca ve un archivo a medias. |
| `Payload::matches` | función | `true` si `path` ya tiene exactamente el contenido de `name`. |
| `Payload::materialize` | función | Deja `names` en una carpeta de `cache_root` propia de este contenido y la devuelve. Los archivos que ya estén y coincidan no se reescriben: un `conpty.dll` cargado por otra instancia no se puede reemplazar. |
| `prune_runtime_cache` | función | Borra las carpetas de versiones anteriores dentro de `cache_root`. Solo toca nombres con la forma que genera `materialize`. Cada carpeta empieza por su `conpty.dll`: si otra instancia antigua sigue viva la tiene cargada, Windows no deja borrarla y la carpeta entera se queda para la próxima vez (borrar antes `OpenConsole.exe` dejaría a esa instancia sin pestañas nuevas). |
| `verify_executable` | función | Comprueba que `path` es un portable de un solo archivo completo: lo usa el actualizador antes de reemplazar el ejecutable en marcha. |

## Relaciones

**Usa:** [`src-tauri/src/config/identity.rs`](identity.rs.md), [`src-tauri/src/config/paths.rs`](paths.rs.md)

**Lo usan:** [`src-tauri/src/platform/default_terminal.rs`](../platform/default_terminal.rs.md), [`src-tauri/src/platform/windows/mod.rs`](../platform/windows/mod.rs.md), [`src-tauri/src/platform/windows/webview2.rs`](../platform/windows/webview2.rs.md), [`src-tauri/src/updater/self_update.rs`](../updater/self_update.rs.md)

## Lo que garantizan sus pruebas

9 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Un ejecutable sin contenido embebido no es el portable
- Lee el indice y extrae cada archivo verificado
- La firma authenticode posterior no oculta el contenido
- Un archivo alterado no se extrae
- Un indice que apunta fuera se rechaza
- Los nombres del indice no pueden salir de la carpeta
- La cache se reutiliza y las versiones viejas se borran
- Una version antigua en uso no se desmonta a medias
- El actualizador exige un portable completo
