# WTerminal · Órdenes escritas (buscar en lo tecleado)

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Pestañas y vista dividida](README.md)

## 4. Órdenes escritas (buscar en lo tecleado)

**Órdenes escritas** (`Ctrl+Shift+R`, se cambia en Ajustes, o la paleta): un
buscador con lo que se ha escrito en todas las pestañas, la última primero, que
acepta varias palabras en cualquier orden. Intro deja la orden escrita en el
prompt de la pestaña activa **sin ejecutarla**; solo lo hace si la línea está
vacía, como la paleta. Solo se guarda lo tecleado sobre un prompt que la shell
marca con OSC 133 (cmd, PowerShell y bash, con «Marcar dónde empieza y acaba
cada orden» activado): lo que se escribe mientras corre una orden, como la
contraseña de `sudo` o un `Read-Host`, no llega con prompt y nunca entra. Vive
en memoria y se pierde al cerrar WTerminal; cada shell sigue guardando su
propio historial. Recuerda las últimas 10.000 órdenes distintas, tantas como
líneas guarda cada pestaña (`commandHistoryMax`, de 0 a 100.000, en Ajustes ›
Terminal).

---

[← El menú de la pestaña](el-menu-de-la-pestana.md) · [Cambiar de entorno →](cambiar-de-entorno.md)
