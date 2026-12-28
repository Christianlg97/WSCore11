# WTerminal · Renombrar una pestaña

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Pestañas y vista dividida](README.md)

## 2. Renombrar una pestaña

Para **renombrar una pestaña**: doble clic sobre ella, `F2` con la pestaña
enfocada o la paleta de comandos. Intro guarda, `Esc` cancela y un nombre vacío
devuelve el del entorno. El nombre sigue ahí al cambiar de shell, pero solo dura
mientras la pestaña está abierta.

El campo sale con el nombre seleccionado, y se vuelve a seleccionar un fotograma
después, porque el clic devuelve el foco a la terminal. Esa segunda selección
no se hace si ya se ha tecleado: con el equipo cargado, seleccionaba a mitad de
escribir y la letra siguiente borraba lo escrito (`focusRenameInput`, build 91).
La prueba `tab-tools` espera a ver el nombre seleccionado antes de teclear.

---

[← Pestañas nuevas y división](pestanas-nuevas-y-division.md) · [El menú de la pestaña →](el-menu-de-la-pestana.md)
