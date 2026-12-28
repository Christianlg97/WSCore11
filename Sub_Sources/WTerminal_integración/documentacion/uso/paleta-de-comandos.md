# WTerminal · Paleta de comandos

[WTerminal](../../README.md) › [Documentación](../README.md) › [Guía de uso](README.md)

## Paleta de comandos

### 1. Qué es

`Ctrl+Shift+P` (se cambia en `Ajustes › Personalización › Atajos de teclado`,
«Abrir la paleta de comandos») abre un buscador con todo lo que la aplicación
ya sabe hacer. No es un lenguaje nuevo ni guarda configuración propia: cada
entrada ejecuta exactamente lo mismo que su atajo, botón, selector o comando
`:`, y el mismo atajo (o `Esc`) la cierra.

| Grupo | Qué contiene |
|---|---|
| Paneles | Ajustes, Biblioteca, Proyectos, Entorno y dependencias, mostrar u ocultar el explorador, seguir la carpeta de la terminal, llevar la terminal a la carpeta del explorador, abrir la carpeta actual en el explorador del sistema y cerrar los paneles. Un panel oculto en Ajustes aparece deshabilitado con el motivo. |
| Terminal | Buscar en el historial, guardar la salida, copiar la salida de la última orden, ir a la orden anterior o siguiente, limpiar (`clear`) y alternar el modo de terminal limpia. |
| Pestañas y división | Nueva pestaña, renombrar la pestaña, dividir (añadir una terminal), ver 1, 2, 3 o 4 terminales (`:panes`), pestaña siguiente y anterior. |
| Shells y entornos | Cambiar la pestaña activa a cualquier entorno del selector (shells, WSL, Docker, Android, REPL, asistentes de IA), abrir un REPL en una pestaña nueva (`:repl`) y volver a detectar entornos (`:reload`). El entorno actual y los no disponibles se ven deshabilitados con su motivo. |
| Apariencia e idioma | Cada tema (también los propios), cada tema instalable, fuente de terminal e idioma, con el vigente marcado (`:theme`, `:skin`, `:font`, `:language`). |
| Comandos internos (`:`) | `:help`, `:help internos`, `:alias`, `:shell list`, `:shell current`, `:theme list`, `:skin list`, `:font list`, `:language list`, `:terminal list`, `:banner list` y `:banner preset compact\|full`: los que responden dentro de la terminal. |
| Acciones fijadas de LTools | Las que se han elegido en la Biblioteca, solo si LTools está activado y encontrado; las que modifican el sistema piden confirmación igual que allí. |

### 2. Buscar

Se escribe para filtrar: no distingue mayúsculas ni tildes («pestana» encuentra
«Nueva pestaña»), busca también por el comando `:` equivalente (`:config`
encuentra «Abrir Ajustes»), por el nombre del grupo y por identificadores
(`pwsh`, `wsl`, `python`), y si ninguna palabra coincide admite las iniciales
en orden («nvpst»). Cada fila enseña su atajo vigente y su comando `:` cuando
lo tiene. Si lo escrito es una línea `:` que no está en la lista (por ejemplo
`:terminal font-size 14`), la primera fila ofrece ejecutarla tal cual; antes de
teclearla, el parser de comandos internos confirma que lo es, así que una
línea que la shell ejecutaría nunca se envía.

### 3. Con el teclado

Con el teclado: `↑`/`↓` (dan la vuelta), `RePág`/`AvPág`, `Intro` ejecuta y
`Esc` cierra y devuelve el foco a donde estaba. Tab no sale del diálogo. Es un
`combobox` que controla un `listbox` con `aria-activedescendant`, de modo que
el lector de pantalla anuncia la opción activa sin que el foco salga del
buscador.

### 4. Lo que va a la terminal

Los comandos `:` y «Limpiar» se teclean en la pestaña activa por la misma ruta
que el teclado (`term.input`): el interceptor de `:` y la shell los reciben como
una orden escrita a mano y el eco y el prompt los sigue pintando ConPTY, así
que xterm y ConPTY no se separan. Por eso solo se ejecutan sobre un prompt
vacío: si la línea tiene texto sin enviar, la shell todavía arranca o hay un
programa a pantalla completa, la paleta lo dice y no escribe nada; en un REPL o
un asistente aparecen deshabilitados. El resto de acciones no tocan la
terminal.

---

[← Atajos de teclado](atajos/README.md) · [Órdenes internas y alias →](ordenes-y-alias/README.md)
