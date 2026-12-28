# WTerminal · Windows portable

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 1. Windows portable

La release publica la aplicación sin instalar en
`WTerminal-Unpacked-<versión>.zip`: se extrae entero y se abre `wterminal.exe`,
que lleva a su lado `conpty.dll`, `OpenConsole.exe` y `WebView2Loader.dll`.

**Un solo archivo, solo si lo compilas tú.** `windows\build.ps1 -SingleFile` crea
además `WTerminal-<versión>-Portable.exe`. No va en las releases porque
[Defender bloquea ese formato](../problemas-conocidos/defender-marca-wterminal-como-troyano.md)
recién descargado. Es la misma aplicación: se abre con doble
clic, sin diálogo de extracción ni archivos a su lado. Lleva dentro
`conpty.dll`, `OpenConsole.exe` y los avisos de
terceros, añadidos al final del ejecutable y fuera de la imagen PE, así que
Windows no los carga al arrancar. La app coloca en silencio su ConPTY en
`%LOCALAPPDATA%\WTerminal\runtime\<huella>`, verificado por SHA-256 y
reutilizado mientras no cambie. El cargador de
WebView2 va enlazado en el ejecutable. Se actualiza solo si la release publica
un `-Portable.exe` nuevo, que reemplaza al que corre, como un AppImage.

En las dos formas, si falta el runtime de WebView2, el arranque lo
resuelve antes de crear la ventana (ver
[WebView2: si falta el runtime](webview2-si-falta-el-runtime.md#8-webview2-si-falta-el-runtime)). No crea accesos
directos. Las operaciones de sistema se descubren desde
LTools / WTools.

**Pregunta antes de tocar Windows.** Una copia sin instalar no apunta nada en
Windows hasta que se contesta el segundo paso de la guía del primer arranque:
poder escribir `wterminal` en cualquier consola (PATH), los menús del Explorador,
la terminal predeterminada y los ajustes recomendados de otros programas. Sale
todo marcado y se aplica con «Activar lo marcado»; saltarse la guía no cambia
nada, y todo sigue en Ajustes › Integración. La respuesta queda guardada y no se
vuelve a preguntar (`platform/first_run.rs`, `decided`).

**PATH desde una carpeta compartida (21-12).** Si la copia está en el
**Escritorio, Descargas, Documentos, la carpeta personal o los temporales**,
la casilla del PATH sale sin marcar: cualquier `git.exe` o `python.exe` que cayera en esa
carpeta taparía al de verdad. Si lo quieres igualmente, actívalo en Ajustes ›
Integración › «Invocar WTerminal desde el PATH» (`path_integration_set`). Y si la
carpeta que WTerminal añadió ya no contiene ningún `wterminal*.exe` (borraste o moviste el portable), el
siguiente arranque la quita del PATH y la copia que arranca ocupa su lugar
(`path_integration::ensure_default_enabled`).

---

[← Compatibilidad](compatibilidad.md) · [Windows instalable →](windows-instalable.md)
