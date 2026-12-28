# WTerminal · Datos y registros

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › Datos y registros

> Dónde guarda WTerminal sus datos, qué lleva cada registro y cómo diagnosticar.

## Datos, logs y diagnóstico


| | Windows | Linux |
|---|---|---|
| `userData` | `%APPDATA%\wterminal\` | `~/.config/lterminal/` |
| Configuración | `settings.json` | `settings.json` |
| Biblioteca de scripts | `scripts\` | `scripts/` |
| Logs | `logs\main.log` (rota a `main.log.1` al superar 2 MB) | ídem |
| Variable de depuración | `LTERMINAL_LOG_LEVEL=debug` (también vale la antigua `WINSLIM_LOG_LEVEL`) | `LTERMINAL_LOG_LEVEL=debug` |

## Contenido

| Página | De qué trata |
|---|---|
| [Dónde están los registros](donde-estan-los-registros.md) | La interfaz no muestra un botón **Logs**: |
| [Qué lleva cada línea](que-lleva-cada-linea.md) | Los registros llevan hora UTC con milisegundos, identificador de sesión y metadatos JSON. |
| [Diagnóstico desde la página: `__wtPendingIpc`, `__wtTerminalState` y `__wtInputState`](diagnostico-desde-la-pagina-wtpendingipc-wtterminalstate.md) | Una llamada IPC que no vuelve no deja rastro en el log, porque su métrica se escribe al terminar. |
| [Métricas de rendimiento](metricas-de-rendimiento.md) | También se registran métricas segmentadas del WebView: |
| [El informe del smoke](el-informe-del-smoke.md) | El smoke guarda además un informe JSON en `/tmp/lterminal-smoke-<token>.json` con las métricas agrupadas por operación: |
