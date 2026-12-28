# WTerminal · Sin el menú del navegador

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Pestañas y vista dividida](README.md)

## 9. Sin el menú del navegador

Donde la app no pone un menú suyo (la barra de pestañas vacía, la cabecera,
los márgenes de los paneles), el clic derecho no saca el menú del navegador
interno («Atrás», «Actualizar», «Guardar como», «Imprimir»): no sirve en una
aplicación de escritorio y «Atrás» o «Actualizar» podían recargar la
interfaz. Se deja solo donde ayuda: en un campo de texto (cortar, copiar,
pegar) y sobre texto seleccionado (copiar). Lo decide
`src/lib/browser-context-menu.ts` (`keepsBrowserContextMenu`), que `main.ts`
instala al arrancar; los menús propios (terminal, pestañas, explorador) deciden
antes y no pasan por ahí.

---

[← El menú contextual de la terminal](el-menu-contextual-de-la-terminal.md)
