# WTerminal · El REPL de Elm no contesta y se queda al 100 % de CPU

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Problemas conocidos](README.md)

## 9. El REPL de Elm no contesta y se queda al 100 % de CPU

### 9.1 Qué se ve

Escribes una expresión en el REPL de Elm (`lang:elm`), pulsas Intro y no sale
nada: ni el resultado ni un prompt nuevo. `elm.exe` gasta un núcleo entero sin
parar y nunca lanza `node` para evaluar.

### 9.2 Por qué pasa

Elm guarda el borrador de su REPL en
`%APPDATA%\elm\<versión>\repl\tmp\elm-stuff` y no lo escribe de forma atómica.
Si el REPL se cierra justo mientras lo escribe (por ejemplo, al cambiar de
entorno en la pestaña), `d.dat` queda con 0 bytes y, desde entonces, Elm se
atasca al leerlo. Es un fallo de Elm, no de la terminal: el 13-11 le pasó igual
al binario de la 58, que el día antes había pasado la prueba.

### 9.3 Cómo se arregla

Borra esa carpeta `elm-stuff` (solo el borrador del REPL; tus paquetes y tus
proyectos no están ahí). Elm la rehace en menos de un segundo. Las pruebas E2E
lo hacen solas antes de abrir Elm si encuentran `d.dat` vacío, y lo apuntan en
el informe (`elm-repl-cache-repaired`).

---

[← Wine puede ejecutar el frontend y aun así mostrar una ventana negra](wine-puede-ejecutar-el-frontend-y-aun-asi-mostrar-una.md) · [Un agente del chat no contesta, tarda o contesta vacío →](un-agente-del-chat-no-contesta-tarda-o-contesta-vacio.md)
