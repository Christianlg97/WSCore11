# `src-tauri/src/terminal/pty.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/pty.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Crea `portable-pty`, reader/waiter, fallback de pipes y tamaño físico. **Orden de la salida y el fin:** el hilo que espera al proceso no avisa del fin hasta que el lector ha entregado todo lo leído y la salida lleva 100 ms callada (como mucho 1,5 s; `OutputActivity::wait_drained`). En ConPTY las últimas líneas llegan después de que el proceso sale: sin esto, «Proceso finalizado» podía salir encima del último mensaje y la pestaña de una IA no veía que pedía su clave (larga 60).

**Lo que dice el propio archivo:**

> El pseudo-terminal de cada pestaña.
>
> Sustituye a `node-pty`: `portable-pty` da la misma abstracción (ConPTY en
> Windows, `forkpty` en Unix) sin módulo nativo que recompilar por versión de
> Node ni DLL que empaquetar aparte.
>
> Este módulo no sabe nada de Tauri ni de pestañas a propósito: recibe dos
> callbacks y los llama desde el hilo lector. Quien los conecta con la ventana
> es `tabs.rs`, y así el troceado de la salida se puede probar sin arrancar
> nada.

*Rust · 1751 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `sideloaded_conpty` | función | En Windows la app no usa el ConPTY del sistema, sino una `conpty.dll` propia que va junto al ejecutable: con el backend del sistema la shell muere al nacer con `STATUS_DLL_INIT_FAILED` en los Windows recortados para los que está pensada esta terminal. El porqué completo está en documentacion/uso/instalacion/conpty-dll.md. |
| `Viewport` | estructura | Tamaño de la ventana, no el 80x24 de manual. La shell escribe su primer prompt en cuanto arranca, antes de que el frontend haya podido medir nada; nacer con el tamaño real evita que ese prompt se reajuste después. El El banner pertenece al PTY y se emite una sola vez durante la inicialización. Los resize posteriores solo ajustan dimensiones y no vuelven a imprimirlo. |
| `SpawnConfig` | estructura | — |
| `PtySession` | estructura | Un pty vivo. Al soltar la sesión se termina el proceso y se cierra el maestro, por lo que también acaba el hilo lector. |
| `ReadControl` | estructura | Cómo entrega `read_loop` lo que lee. Lo comparten la sesión, que lo cambia, y el hilo lector, que lo consulta en cada lectura. |
| `OutputActivity` | estructura | El hilo que espera al proceso y el que lee su salida van por libre. En ConPTY las últimas líneas llegan después de que el proceso sale: Grok escribía «API key required…» y salía en 0,3 s, y el aviso de fin se adelantaba a ese texto (13-11, larga 60: la pestaña no ofreció la clave y «Proceso finalizado» salió encima del error). Con esto el fin espera a la salida: el hilo lector cuenta lo que lee y lo que entrega. |
| `OutputActivity::wait_drained` | función | Vuelve cuando todo lo leído está entregado y no llega nada desde hace `quiet`, o a los `max` como mucho. |
| `ReadControl::new` | función | — |
| `PtySession::process_id` | función | — |
| `PtySession::write` | función | — |
| `PtySession::resize` | función | — |
| `PtySession::set_coalesce` | función | Agrupa la salida mientras la pestaña usa el ancho exacto (una IA, Python en Windows, vim). Un programa que dibuja con la API de consola llega muy troceado: con pyreadline3, cada tecla del REPL de Python son 63-127 lecturas en 13-26 ms, y cada una era un evento con su escritura y su repintado en el frontend (~250 ms por letra). Fuera de ese modo no se agrupa: la reserva horizontal de las shells mide la salida trozo a trozo, y agruparla para todas rompió la suite `horizontal` (10-11). |
| `PtySession::hold_echo` | función | Una acción (instalar, actualizar…) va a escribir una orden entera y el usuario la quiere ver de una vez (`actionCommandsAtOnce`). La shell recibe las teclas de golpe, pero Clink, PSReadLine o ble.sh repintan la línea a cada una y la orden se veía escribir letra a letra. Si la shell empieza a repintar antes de `max`, se retiene la salida hasta ver `newlines` saltos de línea (los Intro escritos) mientras siga llegando eco ([`ECHO_HOLD_GAP`], [`ECHO_HOLD_TOTAL`]), y se entrega junta. Si algo sale antes de tiempo, se entrega igual: nunca se pierde nada, como mucho se ve como antes. |
| `PtySession::wait_output_quiet` | función | Vuelve cuando todo lo leído está entregado a la pestaña y la shell lleva `quiet` sin escribir, o a los `max` como mucho. Para escribir una orden en cola cuando una shell recién abierta ya ha pintado su prompt. |
| `PtySession::kill_whole_tree_on_close` | función | Ver `kill_tree`. |
| `PtySession::kill` | función | — |
| `spawn` | función | Arranca la shell y deja dos hilos en marcha: uno leyendo la salida y otro esperando a que el proceso termine. |
| `adopt` | función | Una consola traspasada (`terminal/handoff.rs`) como sesión de pestaña: la salida se lee igual que la de ConPTY; la pestaña termina cuando termina el proceso cliente o, si no se dijo cuál es, cuando la consola cierra su salida. |

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md), [`src-tauri/src/terminal/console_ui.rs`](console_ui.rs.md), [`src-tauri/src/terminal/handoff.rs`](handoff.rs.md), [`src-tauri/src/terminal/stream.rs`](stream.rs.md)

**Lo usan:** [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/terminal/handoff.rs`](handoff.rs.md), [`src-tauri/src/terminal/tabs.rs`](tabs.rs.md)

## Lo que garantizan sus pruebas

23 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El eco de una accion de una vez sale entero hasta el intro
- El eco retenido se suelta si la shell deja de repintar sin perder nada
- El eco de una shell lenta en empezar tambien sale entero
- Sin la opcion el eco de una accion llega como siempre
- Una retencion vencida no retiene nada
- Lo leido antes de pedir la retencion no se la lleva
- A pantalla completa los trozos seguidos llegan juntos
- Una shell recibe cada lectura por separado como siempre
- A pantalla completa un eco suelto no espera al siguiente
- Un caracter partido entre dos lecturas se recompone
- El viewport por defecto es 80x24
- Medir velocidad de conpty
- Una shell que imprime y sale entrega su salida y su codigo
- El aviso de fin espera a que se entregue lo leido
- El aviso de fin espera a que la salida se calle y tiene tope
- El fin llega despues de toda la salida
- La sesion pipe reenvia entrada y stdout stderr
- La sesion pipe windows reenvia entrada stdout y stderr
- Un ejecutable inexistente devuelve error en vez de colgarse
- Al soltar una sesion pipe el proceso termina sin bloquear el waiter
- El runtime de msys2 se reconoce por su dll
- Git bash no pierde la primera tecla tras cambiar de tamano
- Se puede redimensionar una sesion viva
