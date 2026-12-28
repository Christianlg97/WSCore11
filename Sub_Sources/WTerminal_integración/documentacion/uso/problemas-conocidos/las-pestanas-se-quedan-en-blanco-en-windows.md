# WTerminal · Las pestañas se quedan en blanco en Windows

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Problemas conocidos](README.md)

## 1. Las pestañas se quedan en blanco en Windows

Falta `conpty.dll` o
`WebView2Loader.dll` junto al ejecutable. El ConPTY del sistema falla en algunos
Windows recortados y tarda más de dos minutos en devolver el error. Los cuatro
archivos de la carpeta desempaquetada tienen que ir juntos.

---

[El REPL de Python con `pyreadline3` en Windows, y por qué va con el ancho visible →](el-repl-de-python-con-pyreadline3-en-windows.md)
