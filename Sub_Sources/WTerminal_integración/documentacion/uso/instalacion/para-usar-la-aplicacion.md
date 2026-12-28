# WTerminal · Para usar la aplicación

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 1. Para usar la aplicación

No hace falta nada adicional en la distribución
instalable. En Windows la interfaz usa el runtime WebView2 de Microsoft, que
Windows 11 y los Windows 10 al día ya traen. Las releases no llevan su
instalador dentro (son unos 215 MB de los ~223 de cada paquete): si falta, el
arranque lo detecta antes de crear la ventana y lo instala desde Microsoft, o
desde un instalador puesto junto al ejecutable, sin necesitar nada más (ver
[WebView2: si falta el runtime](webview2-si-falta-el-runtime.md#8-webview2-si-falta-el-runtime)). Para equipos
sin Internet existe la variante `-WebView2 Offline` de la build. En Linux,
el AppImage necesita las bibliotecas de escritorio habituales (WebKitGTK 2.40
o posterior), que cualquier distribución mantenida ya trae. El JavaScript se
compila para un único estándar, ES2023, igual en Windows (WebView2) y Linux
(`vite.config.ts`).

---

[Para compilarla →](para-compilarla.md)
