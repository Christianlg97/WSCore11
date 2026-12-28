# WTerminal · El menú contextual de la terminal

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Pestañas y vista dividida](README.md)

## 8. El menú contextual de la terminal

El menú contextual de la terminal (clic derecho) ofrece copiar, cortar
entrada, borrar entrada, pegar, **buscar**, **guardar la salida**, **copiar la
salida de la última orden** y Ajustes, cada uno con su atajo a la vista
(Ctrl+Shift+C, Ctrl+Shift+X, Supr, Ctrl+Shift+V, el de buscar de Ajustes), para
que nadie tenga que sabérselos. Se cierra con Escape o con un clic fuera:

- **Guardar la salida…** escribe todo el historial de la pestaña en el archivo
  que se elija en el diálogo del sistema, con las líneas partidas unidas. Con
  una IA o un editor a pantalla completa se guarda la terminal normal, no esa
  pantalla.
- **Copiar la salida de la última orden** copia solo lo que escribió, sin el
  prompt ni la orden. Hace falta que la shell marque sus órdenes (ver
  [Marcas de orden](../marcas-de-orden.md#marcas-de-orden)).

- **Buscar «…»**: con texto seleccionado abre la búsqueda de la terminal con
  esa selección ya escrita (la primera línea con texto, hasta 200 caracteres)
  y resalta las coincidencias; sin selección abre la búsqueda vacía.
- **Cortar / borrar entrada** actúan sobre cualquier parte de lo que se está
  escribiendo, no solo sobre lo que toca el cursor: en `echo "Hola, soy Romen"`
  se puede seleccionar `Hola, soy Romen` y cortarlo. La app reconoce dónde
  acaba el prompt (cmd, PowerShell, bash/zsh, starship…; si no, desde donde
  empezó a teclearse), lleva el cursor de la shell al final de la selección
  con flechas y manda un retroceso por carácter (`src/lib/input-selection.ts`,
  `inputSelectionEdit`): cuenta caracteres, no celdas, para que un emoji o un
  carácter CJK no descoloquen la edición. El cursor de la shell queda donde
  estaba la selección, así que lo que se escriba después entra ahí. Con una
  selección así, **Retroceso** y **Supr** también la borran, como en un
  editor. En programas sin prompt reconocible (nano, un REPL) basta con que la
  selección toque el cursor. La salida histórica no se puede reescribir, solo
  copiar o buscar.

### 8.1 Elegir qué sale en el menú

Desde el 20-12 el menú es **modular** (Romen: «hacer el menú contextual
modular, elegir qué aparece»). En **Ajustes › Personalización › Clic derecho › Opciones del menú del
clic derecho** cada opción tiene su casilla y se quita o se pone al momento:

| Opción | De fábrica |
|---|---|
| Copiar, Cortar entrada, Borrar entrada, Pegar | Sí |
| **Seleccionar todo** (nueva) | No |
| Buscar en la terminal | Sí |
| **Limpiar la terminal** (nueva; manda `clear` a la shell, no sale en los REPL) | No |
| Guardar la salida…, Copiar la salida de la última orden | Sí |
| Ajustes, Abrir en el explorador del sistema | Sí |

Las dos nuevas vienen ocultas para que el menú de siempre no cambie sin
pedirlo. El orden, los grupos, los textos y los iconos los pone el
[tema](../configuracion/temas-instalables.md#hacer-uno-con-el-editor), en «Menús del
clic derecho». El ajuste guarda las que **no** salen (`terminalMenuHidden`, de
fábrica `selectAll,clear`), así que una opción que llegue en una versión
futura saldrá sola. Si se quitan todas, el clic derecho no abre nada. La lista
vive en `src/lib/terminal-menu.ts` y en `config/preferences.rs`, y una prueba
comprueba que coinciden.

### 8.2 Qué hace el clic derecho

**Ajustes › Personalización › Clic derecho en la terminal** (`terminalRightClick`):

| Valor | Qué hace |
|---|---|
| Abrir el menú (`menu`, de fábrica) | Lo de arriba. |
| Pegar (`paste`) | Pega el portapapeles, como las consolas de Windows. |
| Copiar o pegar (`copyPaste`) | Con texto seleccionado lo copia; sin selección, pega. Como Windows Terminal. |

Con **Mayús** pulsada, el clic derecho abre siempre el menú, sea cual sea el
valor.

### 8.3 Copiar al seleccionar

Con **Ajustes › Terminal › Copiar al seleccionar** (`copyOnSelect`,
encendido de fábrica), al soltar el botón izquierdo tras seleccionar texto lo
seleccionado va al portapapeles y la selección sigue marcada. Es la decisión
del 22-11 (Romen: «al seleccionar un texto, este se copia solo»), y desde el
20-12 es una casilla, así que se puede apagar. También se cambia con
`:terminal copy-on-select off`.

---

[← Desplazarse: vertical y horizontal](desplazarse-vertical-y-horizontal.md) · [Sin el menú del navegador →](sin-el-menu-del-navegador.md)
