# WTerminal · conpty.dll

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 5. conpty.dll

En Windows la app **necesita** `conpty.dll`, `OpenConsole.exe` y
`WebView2Loader.dll` junto al ejecutable. Los dos recursos ConPTY se obtienen
durante el build desde el paquete oficial de Microsoft
`Microsoft.Windows.Console.ConPTY` (`1.24.260710001`), y se extraen solo tras
verificar el SHA-512 publicado por NuGet, las rutas exactas del ZIP, sus CRC,
los tamaños y la arquitectura PE x64. Se guardan en `src-tauri/vendor/conpty/`, una carpeta ignorada y
generada; no se versionan binarios PE en el repositorio. El tercero lo aporta
la dependencia de WebView2 al compilar para Windows. El ConPTY del sistema falla en algunos Windows
recortados con `STATUS_DLL_INIT_FAILED`, y el error tarda más de dos minutos en
aparecer: las pestañas se quedan en blanco sin decir por qué. `build.rs` copia
ConPTY en cada compilación y los scripts de build descargan/preparan la pareja
si no está presente o no coincide con la versión fijada. El instalador/portable
incluye los recursos junto al ejecutable.

Cargo 1.100 cambió el formato del build-dir: la salida de cada paquete pasó de
`target/<perfil>/build/<paquete>-<hash>/out` a
`target/<perfil>/build/<paquete>/<hash>/out`, y los tests ya no van a `deps/`,
sino a esa misma `out`. `build.rs` busca la carpeta del ejecutable por la
`build` que contiene `OUT_DIR`, no subiendo tres niveles, y
`windows/build.ps1` (`Find-WebView2Loader`) acepta los dos formatos al buscar
`WebView2Loader.dll`. Antes, en la VM nueva (28-11), ConPTY acababa en
`target/release/build` y la build se paraba sin `WebView2Loader.dll`. Con el
formato nuevo, el build script no sabe dónde quedarán los tests, así que estos
usan el ConPTY del sistema. En un Windows recortado cuyo ConPTY falle, los
tests que abren una PTY necesitarían la copia junto a su ejecutable.

---

[← Wine para la validación cruzada](wine-para-la-validacion-cruzada.md) · [Compatibilidad →](compatibilidad.md)
