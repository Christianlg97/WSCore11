# WTerminal · Wine puede ejecutar el frontend y aun así mostrar una ventana negra

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Problemas conocidos](README.md)

## 8. Wine puede ejecutar el frontend y aun así mostrar una ventana negra

En la
auditoría, WebView2 llegó a `frontend.mounted` y `app.ready-for-input`, creó
`cmd.exe` y respondió al handshake, pero la superficie visible siguió negra,
también con Wine-Staging 11.17 y un prefijo limpio. Es un límite de presentación
de WebView2/DirectComposition en Wine, no una prueba de que Windows nativo falle.
El smoke headless valida entrada/salida de comandos mediante pipes. La ventana
visible y ConPTY real deben validarse en Windows nativo.

---

[← El primer arranque tras compilar puede tardar](el-primer-arranque-tras-compilar-puede-tardar.md) · [El REPL de Elm no contesta y se queda al 100 % de CPU →](el-repl-de-elm-no-contesta-y-se-queda-al-100-de-cpu.md)
