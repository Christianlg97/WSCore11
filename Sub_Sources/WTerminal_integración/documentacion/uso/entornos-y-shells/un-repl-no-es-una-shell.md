# WTerminal · Un REPL no es una shell

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entornos y shells](README.md)

## 8. Un REPL no es una shell

Un **REPL no es una shell**: no recibe alias, y las acciones que escriben
comandos se enrutan a una pestaña con una shell real, abriéndola si hace falta.
Gforth no muestra un prompt inicial por diseño. La terminal conserva su banner y
añade justo debajo una ayuda visible: escribe `1 2 + . cr` y debe mostrar `3`, o
`bye` para salir; responde `ok` después de procesar cada línea. El E2E comprueba
tanto que esa ayuda aparece antes de escribir como el resultado calculado, no
solo que el proceso haya arrancado.

No salen en el selector los lenguajes que se instalan pero no tienen una consola
que se quede abierta: Swift, Scala CLI, PureScript y Lean, que solo compila
archivos. Sus archivos sí se ejecutan.

Al abrir cualquier programa, ConPTY pregunta antes dónde está el cursor y qué
sabe hacer la terminal, y espera unos 3 segundos la respuesta. En las shells
contesta la app durante el arranque. En los REPL, desde el 24-11, también: la
app quita esas dos preguntas hasta la primera salida del programa y las
contesta ella (`take_startup_probes` en `terminal/tabs.rs`). La ventana se cierra con lo primero que pase: la pregunta de atributos (la última de ConPTY), la primera salida del programa o 1,5 segundos. Si se cerrara solo con la salida, se comería la pregunta del propio Gemini CLI, que la hace antes de dibujar y se quedaba en negro (build 87). Antes las
contestaba la terminal visible. Si la interfaz iba cargada y tardaba más de
esos 3 segundos, la respuesta le llegaba a Node como texto tecleado
(`> 62;4;9;22c`, build 86). Lo que pregunte después el propio programa lo
sigue contestando la terminal visible.

---

[← Imágenes, iconos y emoji](imagenes-iconos-y-emoji.md) · [Permisos de administrador y NSudo →](permisos-de-administrador-y-nsudo/README.md)
