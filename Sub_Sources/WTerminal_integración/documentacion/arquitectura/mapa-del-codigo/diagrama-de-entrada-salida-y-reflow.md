# WTerminal · Diagrama de entrada, salida y reflow

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Mapa del código](README.md)

## Diagrama de entrada, salida y reflow

```mermaid
flowchart TD
    K[Tecla o pegado] --> X[xterm.onData]
    X --> INT{"¿orden «:» con Intro?"}
    INT -->|sí| RUN[runInternal: la contesta WTerminal]
    INT -->|no| P[TerminalPane: espejo y reserva de columnas]
    P --> RDY{"¿la pestaña ya está lista?"}
    RDY -->|no| QI[releaseInput: espera en cola]
    QI --> A
    RDY -->|sí| A[api.sendInput: cola y época por tabId]
    A --> C[commands::pty_input]
    C --> T[TabManager::write / note_user_input]
    T --> S[Shell por portable-pty]
    S --> R[pty.rs: reader]
    R --> D[stream.rs: UTF-8 y clear]
    D --> Z[semantic_zones.rs: marcas OSC 133]
    Z --> E[TabManager::on_pty_event]
    E --> Q[Evento Tauri pty-data/clear/exit]
    Q --> O[App.svelte: outputQueues y outputEpochs]
    O --> GEN{"¿generación y época actuales?"}
    GEN -->|"no: salida de la shell anterior"| DROP[Se descarta]
    GEN -->|sí| W[xterm.write con callback]
    W --> M[TerminalPane: medir filas y scroll]
    M --> RS{"¿cambió el tamaño de la casilla?"}
    RS -->|sí| F[fitAndReport: columnas/filas]
    F --> V[api.resize → commands::pty_resize]
    V --> T
    RS -->|no| H[Host: scroll horizontal único]
    F --> H
    H --> UP{"¿el usuario está leyendo arriba?"}
    UP -->|sí| KEEP[La vista no baja sola]
    UP -->|no| END[Sigue al final]
```

Para una entrada larga, `reserveCurrentInputColumns` y
`queueInputPtyResize` preparan la matriz antes de entregar bytes a la shell.
Para salida larga, `onTerminalOutputBusy` y `onTerminalOutputIdle` delimitan
la ráfaga y `fitAndReport` compara contenido visible, viewport y reserva.
`pty_resize` comunica el mismo tamaño a la PTY; xterm y ConPTY deben coincidir.
ConPTY coloca el eco con coordenadas absolutas (`ESC[fila;colH`), así que
cualquier diferencia de filas o columnas hace aparecer la orden debajo de su
prompt. Por eso:

- La rejilla de xterm nunca baja de `CONPTY_MIN_COLS` (= `MIN_INTERACTIVE_COLS`
  del backend, 1024). Lo que la vista pide se publica aparte como
  `data-display-cols` y es lo que miden las comprobaciones de anchura.
- Las filas siempre se envían a ConPTY, aunque una reserva de entrada proteja
  las columnas; un resize aplazado por salida se reenvía al quedar inactiva.
- Si xterm pasa por un tamaño transitorio (p. ej. 1 fila al dividir), esa
  reducción se reproduce en ConPTY antes de la geometría final.
- Una pestaña nueva no arranca la shell hasta su primer `pty_resize` medido.

- El resize de ConPTY lleva 250 ms de debounce, pero xterm cambia sus filas al
  instante: la entrada adelanta ese resize pendiente (`flushPendingPtyResize`)
  y, en una casilla que vuelve a ser visible, espera su primera medida
  (`activationGeometryReady`, máx. 250 ms) antes de enviar teclas.
- Una casilla oculta (`display: none`) pausa el renderer de xterm. Si se
  reajusta antes de que su IntersectionObserver la vuelva a ver, xterm aplaza
  el resize hasta que la página queda inactiva y, mientras tanto, su área de
  scroll tiene rango 0: la vista caía a la cima del historial y no seguía la
  salida. Al volver de oculta, el reajuste espera esa visibilidad
  (`openVisibilityGate`, máx. 200 ms); además la posición guardada al ocultarse
  se reaplica en los renders durante 4 s (`restoreScrollAfterRender`, como
  mucho cada 80 ms; la rueda o la barra de scroll la cancelan).
  `data-scroll-restore-*` y `data-scroll-guard-applied` lo registran.
- La reserva de columnas del primer eco (`localInputGridPinned`) solo dura
  mientras hay entrada en cola; mantenerla bloqueaba el ajuste de filas en los
  resize siguientes. `data-fit-skip` publica por qué se aplazó un ajuste.
- El scroll horizontal es solo del host. Al cruzar las 1024 columnas, el
  navegador desplazaba `.xterm-scrollable-element` (con overflow oculto) para
  enseñar el textarea de xterm: el texto se movía sin cambiar el scroll del
  host y el prompt siguiente quedaba fuera de la vista.
  `onInnerHorizontalScroll` (en captura) devuelve a 0 cualquier desplazamiento
  horizontal interior, salvo el del propio textarea, y el E2E `input-follow`
  lo vigila (`innerScroll`). Tras un reajuste, la posición horizontal
  restaurada ya no pisa el eco de una tecla escrita mientras tanto.
  Si el cursor cabe en la primera pantalla, la línea se enseña desde el
  principio (`keepCursorHorizontallyVisible`): un resto de scroll cortaba la
  primera columna.
- Ningún ancho publicado deja texto pintado fuera del alcance de la barra
  (18-11). Una salida más ancha que la rejilla sale primero partida en filas
  y, a los pocos segundos, `fitAndReport` la vuelve a medir y la pone en una
  sola fila. Durante esos segundos, el ancho que se publicaba podía quedarse
  por debajo de la primera fila (6680 px con filas de 7200), y su final no se
  alcanzaba. Ahora `ensureVisibleTextReachable`, llamada desde
  `updateHorizontalScrollState` en cada fotograma pintado, lee en el buffer de
  xterm las filas a la vista (el DOM puede ir un fotograma por detrás tras un
  reajuste), mide la más larga sin los espacios finales (el relleno de
  `PROMPT_SP` de zsh o una fila con fondo de color no son texto) y amplía
  `--terminal-content-width` si no llega. Solo amplía, nunca encoge, y no
  actúa en pantalla completa, que va siempre al ancho de la vista. El E2E
  `horizontal` lo vigila justo después de la salida y 5 s más tarde
  (`widestReachable`).

- La salida del inicializador no llega a xterm: el backend la sustituye por
  `banner_text` tras el marcador. El archivo que la shell imprime con `type`
  (`refresh_banner_files`) debe producir exactamente las mismas filas; sin
  banner (casilla diminuta) queda vacío. Antes conservaba un `\r\n` y ConPTY
  acababa una fila por debajo de xterm: el eco de la primera orden salía
  separado del prompt cuando ningún repintado posterior lo disimulaba. El
  backend compara la fila que deja ConPTY (`startup_cursor_hint`) con la que
  tendrá xterm y registra «Desalineación entre ConPTY y xterm tras el
  arranque»; `assertCurrentLog` falla si aparece. Además lo corrige:
  `startup_alignment` añade al banner sustituto `\r\n` (bajar, con el mismo
  scroll que hizo ConPTY) o `CUU` (subir) y, si ConPTY quedó a mitad de
  línea, `CHA` a su columna. Solo se corrige si la salida de arranque no se
  recortó (`OUTPUT_BUFFER_CHARS`): sin el borrado inicial la fila calculada no
  es fiable. El aviso queda en el registro con `corrected` para el
  diagnóstico.
- Las líneas de sugerencias (`InitOptions.assist_lines`) van antes del
  borrado y el banner iniciales, no justo antes del marcador: ble.sh imprime
  «updating tput cache» la primera vez que se carga con un `TERM` nuevo y
  movía ConPTY una fila por debajo de xterm (E2E `shell-assist` en WSL). Su
  salida no se puede redirigir porque ble.sh guarda los descriptores que
  tenga al cargarse para pintar la línea de órdenes; cargado antes del
  borrado, el aviso desaparece con él.
- La sonda de recuperación del primer prompt (`recoverInitialPrompt`) solo
  envía Enter cuando la casilla ya recibió salida de la shell y el prompt
  sigue sin aparecer 2 s después. Con un inicializador lento, el Enter
  quedaba en cola y duplicaba el prompt; en una casilla de 1-2 filas ese salto
  desplazaba el historial y, al crecer la casilla, ConPTY recuperaba la fila
  oculta mientras xterm (`windowsPty`) no lo hace.
- Una pestaña nace con la geometría guardada de la ventana. Al dividir, el
  panel anterior puede no haber informado aún de su nuevo alto, así que la
  geometría heredada (26 filas) no coincide con la casilla real (4). La
  preparación del banner corre en segundo plano y, si terminaba después del
  primer `pty_resize`, pisaba esa medida: la shell arrancaba con ConPTY a 26
  filas y xterm a 4, y el eco de la primera orden salía despegado al crecer la
  casilla. `effective_startup_viewport` conserva la medida confirmada por el
  frontend. El escenario `new-tab-echo-forced-race`
  (`E2E_NEW_TAB_ECHO_FORCED_RACE`) fuerza ambas condiciones con
  `LTERMINAL_E2E_BIRTH_ROWS` y `LTERMINAL_E2E_BANNER_DELAY_MS`, que solo se
  respetan con `LTERMINAL_E2E_TESTING=1`: falla con el código anterior y pasa
  con la corrección.
- xterm pinta colores de la paleta, negrita, cursiva, alto de fila y
  parpadeo con hojas `<style>` que crea en tiempo de ejecución. Tauri añade
  nonces a `style-src` y con ellos el navegador ignora `'unsafe-inline'` (la
  `sheet` quedaba en null): la salida ANSI salía gris y sin atributos. Por
  eso `tauri.conf.json` declara
  `dangerousDisableAssetCspModification: ["style-src"]`; `script-src` sigue
  con nonces y sin `'unsafe-inline'` ni `'unsafe-eval'`; solo añade
  `'wasm-unsafe-eval'` para el decodificador Sixel (WebAssembly) del
  complemento de imágenes. `@xterm/addon-unicode11` alinea los anchos de
  emoji y símbolos con los de ConPTY; el E2E `inline-images` comprueba que
  ConPTY deja pasar Sixel e iTerm2, que xterm los pinta y que el eco sigue
  alineado después de una imagen. El E2E `ansi-styles` lo comprueba
  midiendo el estilo calculado. `TerminalPane` repite en CSS estático la
  fuente y el tamaño de `.xterm-rows` (`--wt-xterm-font-*`) como red de
  seguridad: sin las hojas, las filas heredaban 13 px mientras xterm mide con
  su `fontSize` y cursor, textarea y scroll se desfasaban un 8 % por columna.
- Seguimiento horizontal al escribir: `keepCursorHorizontallyVisible` deja
  tres celdas de margen, vuelve al principio si el cursor cabe en el primer
  tercio y amplía el ancho desplazable (`ensureHorizontalRoom`) si el cursor
  no cabe. La reserva de entrada mide prompt + tecleado (`inputStartColumn`).
  Solo un gesto real (puntero pulsado o rueda) bloquea el seguimiento; el
  desplazamiento nativo que provoca el textarea de xterm no, y teclear cierra
  la ventana del gesto. Escenario: `E2E_INPUT_FOLLOW_ONLY` (tecleo a ritmo
  humano, scroll manual, Mayús+rueda, Inicio/Fin/flechas/Retroceso, inserción,
  ventana, más de 1024 columnas e Intro).
- Al recalcular columnas mientras se escribe, la vista se queda donde estaba y
  después manda el cursor (`horizontalScrollAfterResize`, en
  `src/lib/terminal-scroll.ts`). Antes, si la vista estaba justo en el extremo
  derecho (el ancho publicado acababa en el margen del cursor), se llevaba al
  extremo nuevo: al crecer la rejilla saltaba al final del hueco reservado,
  37 celdas por delante del cursor (build 116, 07-12: 1 de 64 muestras de
  «Entrada larga», la primera vez en cualquier build). Solo una barra que el
  usuario dejó al final sigue al final.

El E2E lo vigila con `assertNoDetachedCommandEcho` y los escenarios enfocados
`E2E_NEW_TAB_ECHO_ONLY` (con `E2E_NEW_TAB_ECHO_ROTATE=1 E2E_NEW_TAB_ECHO_SWITCH=1`),
`E2E_QUEUED_INPUT_RESIZE_ONLY` (entrada escrita antes del prompt y resize) y
`E2E_RESIZE_TYPE_ONLY` (escribir justo tras cambiar la altura, también al
volver a una pestaña que estaba oculta; `E2E_RESIZE_TYPE_ATTEMPTS` repite la
parte oculta) y `E2E_TINY_GROW_ONLY` (casilla de 1-2 filas
cuyo historial se desplaza y que después crece, al volver a un panel o al
agrandar la ventana).
El buffer de xterm conserva el historial. El tamaño de la barra horizontal por
sí solo no prueba que el final esté pintado: el E2E debe inspeccionar tanto
buffer/DOM como píxeles del extremo y los frames intermedios. Cambiar esta
cadena obliga a revisar el escenario de input largo, scroll, `cls`, resize y
división de paneles.

---

[← Diagrama de arranque y terminal](diagrama-de-arranque-y-terminal.md) · [Diagrama de paneles e IPC →](diagrama-de-paneles-e-ipc.md)
