# `scripts/create-single-file-portable.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/create-single-file-portable.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Solo con `-SingleFile`: crea el portable de un solo `.exe` (`wterminal.exe` + `conpty.dll`, `OpenConsole.exe`, los avisos y, solo en la variante `-WebView2 Offline`, el instalador de WebView2, tras la imagen PE, con índice JSON y cola `WTPORT01`); `--verify` lo compara con la carpeta unpacked. No es un autoextraíble: arranca con doble clic. La build lo copia solo a una carpeta vacía, pasa el E2E completo con `E2E_EXPECT_SINGLE_FILE=1` (ConPTY desde la caché de runtime) y exige que no deje nada a su lado.

**Lo que dice el propio archivo:**

> Portable de un solo archivo: `wterminal.exe` con sus archivos de apoyo
> añadidos al final, fuera de la imagen PE. No es un autoextraíble: Windows
> arranca el ejecutable directamente y la app lee de su propio archivo lo que
> necesita cuando lo necesita (ver `src-tauri/src/config/single_file.rs`).
>
> Formato: [imagen PE][archivo 1]…[archivo N][índice JSON][cola de 32 bytes]
> La cola son tres u64 little-endian (inicio de los archivos, posición y
> longitud del índice) seguidos de la marca `WTPORT01`.

*JavaScript (Node) · 193 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PORTABLE_MAGIC` | constante | — |
| `EMBEDDED_FILES` | constante | Lo que va dentro, en este orden. `WebView2Loader.dll` no hace falta: el cargador de WebView2 está enlazado estáticamente en `wterminal.exe`. |
| `createSingleFilePortable` | función | Crea el portable. Escribe a un temporal junto al destino y lo renombra al final: nunca queda un `-Portable.exe` a medias con el nombre definitivo. |
| `readSingleFilePortable` | función | Lee el índice de un portable. Igual que `Payload::read` en Rust, pero sin firma Authenticode (la release no se firma; si se firmara, la build lo haría después de esta comprobación). |
| `verifySingleFilePortable` | función | Comprueba un portable contra la carpeta de la que salió: la imagen PE es `wterminal.exe` byte a byte y cada archivo embebido coincide por SHA-256 con el índice y con el original. |

## Relaciones

**Lo usan:** [`scripts/test-single-file-portable.mjs`](test-single-file-portable.mjs.md)
