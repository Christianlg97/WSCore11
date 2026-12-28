# WTerminal · Flujo de salida PTY

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Flujos de ejecución y diagnóstico](README.md)

## 2. Flujo de salida PTY

La salida de una pestaña sigue este recorrido, en este orden:

```text
shell / proceso hijo
  → portable-pty (hilo pty-read-raw, lecturas de hasta 64 KiB)
  → a pantalla completa, agrupación de lo que llega seguido (huecos < 3 ms, como mucho 16 ms)
  → Utf8Decoder + ClearSplitter
  → Outbound::{Data, Clear, Exit}
  → outbound_lock de TabManager
  → evento Tauri: pty-data / pty-clear / pty-exit
  → listener único de App.svelte
  → outputQueues[tabId]
  → xterm.write(data, callback)
  → scroll, idle, fit y repintado
```

En una shell, cada lectura es un evento: la lógica de la reserva horizontal
mide la salida trozo a trozo (`estimateOutputChunkColumns`, la reserva
temprana), y agruparla para todas las pestañas rompió la suite `horizontal`
(10-11: «El extremo horizontal perdió números»). Con el ancho exacto (una IA,
Python en Windows, vim) no hay reserva que proteger, y ahí sí se agrupa
(`PtySession::set_coalesce`, que `tabs.rs` enciende con `pty_resize` exacto y al
crear una sesión que lo hereda). Un hilo `pty-read-raw` solo lee y pasa los
trozos por un canal acotado (64 trozos: si la pestaña va lenta, la PTY espera).
El lector de la pestaña entrega cada trozo por separado o, en ese modo, junta lo
que sigue llegando con huecos de menos de 3 ms, hasta 16 ms o 256 KiB. Con
pyreadline3 cada tecla son 63-127 lecturas en 13-26 ms. Ver «El REPL de Python
con `pyreadline3`» en [Problemas conocidos](../../uso/problemas-conocidos/README.md#problemas-conocidos).

`Utf8Decoder` es incremental: una secuencia UTF-8 partida entre dos lecturas
no se convierte en caracteres corruptos. `ClearSplitter` reconoce el marcador
de limpieza sin destruir el orden de los datos que lo rodean. El backend
serializa la emisión con `outbound_lock`; el frontend serializa las escrituras
con una cola por pestaña; xterm mantiene su propio parser y renderizador. Estas
tres fronteras son necesarias porque `AppHandle::emit` no proporciona un orden
total entre hilos y una impresión del banner puede competir con el lector de la
PTY.

**Lo que espera turno se escribe junto (26-11).** Romen vio que la salida de
`ping` salía letra a letra. `ping` escribe su salida carácter a carácter y
ConPTY la entrega igual, un trozo por letra; un bucle de `echo` llega en unos
tres trozos por línea. La cola escribía cada trozo esperando a que xterm
terminara el anterior, a unos 80 trozos por segundo: cmd sacaba 20 líneas por
segundo (2000 líneas en 100 s) y cada línea de `ping` se veía teclear. Ahora,
lo que llega mientras se pinta un trozo se junta (`outputBatches`, hasta
256 KB) y va en la siguiente escritura, en el mismo orden. Un borrado o el fin
del proceso cierran el grupo, para que nada posterior se cuele delante de
ellos. Con eso cmd pasa a unas 75 líneas por segundo y PowerShell a 125-165.
La prueba `output-speed` (focused) lo mide: 2000 líneas en cmd y PowerShell
y un `ping`, con su tiempo, sus trozos y lo que cuesta atenderlos.

Queda un freno aparte: la consola de Windows sola (`cargo test
medir_velocidad_de_conpty -- --ignored --nocapture`) saca esas 2000 líneas en
unos 5 s, a 120 o a 1024 columnas, y dentro de WTerminal tarda 25-33 s. No es
la interfaz (atender los 6000 trozos le cuesta 0,4 s), ni el ancho, ni el paso
de mensajes al backend (juntar ahí lo acumulado no cambió nada). Está en
investigación.

**El idle llega antes del repintado (build 109).** `winslim:terminal-output-idle`
sale en cuanto xterm termina de parsear lo escrito, y xterm no repinta
`.xterm-rows` hasta el siguiente frame. Al decidir si libera la reserva
horizontal, `TerminalPane` medía esas filas del DOM: si la salida y el prompt
llegaban en una sola escritura (un `type` de 64 líneas tras una ayuda de 182
columnas, que ahora se juntan por lo anterior), veía aún la ayuda, no liberaba
la reserva y el indicador de desbordamiento y el scroll horizontal seguían sin
nada ancho a la vista hasta la orden siguiente. Ahora lee las filas visibles del
buffer de xterm (`viewportRowTexts`), que ya está al día en ese momento.

Un `pty-clear` no es “borrar un poco de texto”: es una transición de sesión. El
frontend invalida la cola pendiente, limpia la pantalla y el scrollback de
xterm con las secuencias apropiadas, y solo después deja pasar la salida nueva.
`outputEpochs[tabId]` descarta una escritura que se hubiera quedado esperando en
una promesa de una época anterior. Por eso no basta con emitir `\x1b[2J` desde
un sitio cualquiera: limpiar sin invalidar la cola permite que el bloque viejo
aparezca después del nuevo.

Los campos mínimos para seguir una salida son `tabId`, `generation`, entorno,
columnas/filas y marca temporal. La generación vive en el backend; la época es
la barrera local del frontend. La primera descarta callbacks de una PTY
reemplazada y la segunda descarta promesas de renderizado ya obsoletas.

---

[← Flujo global: de la ventana al prompt](flujo-global-de-la-ventana-al-prompt.md) · [Flujo de entrada, cursor y teclado →](flujo-de-entrada-cursor-y-teclado.md)
