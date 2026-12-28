# WTerminal · Diagnóstico desde la página: `__wtPendingIpc`, `__wtTerminalState` y `__wtInputState`

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Datos y registros](README.md)

## 3. Diagnóstico desde la página: `__wtPendingIpc`, `__wtTerminalState` y `__wtInputState`

Una llamada IPC que no vuelve no deja rastro en el log, porque su métrica se
escribe al terminar. `window.__wtPendingIpc()` (desde las herramientas de
desarrollo del WebView) devuelve las llamadas en vuelo con su antigüedad
(`api::pendingIpcCalls`); el E2E la vuelca cuando un guardado de Ajustes no
termina. Así se encontró que nueve `toolchain_store_external_sizes`
esperando a la misma medición dejaban sin hilos el runtime asíncrono.
`window.__wtTerminalState(tabId)` devuelve, solo para leerlo, el estado de un
xterm: filas, desplazamiento (`viewportY`/`baseY`), si su renderer está en
pausa y las dimensiones del área de scroll de su Viewport. Con él se vio que,
al volver a una pestaña oculta, el reajuste llegaba con el renderer aún en
pausa si el aviso de visibilidad de xterm tardaba más que el plazo de reserva
de 200 ms: el Viewport recortaba el scroll con el alto viejo y la vista dejaba
de seguir la salida. `fitAndReport` reanuda antes el renderer si la casilla ya
tiene tamaño (`resumeRendererIfVisible`).
`window.__wtInputState(tabId)` devuelve el estado de la cola de entrada de una
pestaña: la barrera en la que espera el lote de teclas que va primero
(`inputBarrier`, `outputInputReady`, `outputGeometryReady`,
`activationGeometryReady`, `resizeQueue` o `sendInput`) y desde cuándo, cuántos
lotes con Intro se encolaron y cuántos se enviaron, y si la ventana se ve y
tiene el foco. Lo usan `tab-tools` (al fallar la línea larga) y `hidden-enter`
para separar un Intro que no llegó a la terminal, uno retenido en la app y una
shell que no lo procesa.

---

[← Qué lleva cada línea](que-lleva-cada-linea.md) · [Métricas de rendimiento →](metricas-de-rendimiento.md)
