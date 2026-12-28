# WTerminal · Métricas de rendimiento

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Datos y registros](README.md)

## 4. Métricas de rendimiento

También se registran métricas segmentadas del WebView: `sinceStartMs` es el
tiempo desde que cargó el frontend y `durationMs` la operación concreta.
Incluyen `app.initial-load`, `app.ui-shell-visible`, disponibilidad para
escribir, `fastfetch.banner-visible`, montaje y resize de cada terminal,
impresión explícita del banner, `ui.panel.visible` para cada menú/panel e `ipc.*` para
cada llamada relevante al backend. Las entradas de teclado, parseo de cada
tecla y cada píxel de resize se agrupan para no inundar el archivo.

---

[← Diagnóstico desde la página: `__wtPendingIpc`, `__wtTerminalState` y `__wtInputState`](diagnostico-desde-la-pagina-wtpendingipc-wtterminalstate.md) · [El informe del smoke →](el-informe-del-smoke.md)
