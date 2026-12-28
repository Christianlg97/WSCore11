# WTerminal · El informe del smoke

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Datos y registros](README.md)

## 5. El informe del smoke

El smoke guarda además un informe JSON en `/tmp/lterminal-smoke-<token>.json`
con las métricas agrupadas por operación: repeticiones, mínimo, máximo y
media. Así se puede distinguir, por ejemplo, cuánto tardó en aparecer la
ventana, cuánto tardó el banner de una pestaña concreta y cuánto tardó una
descarga o un panel, sin mezclarlo con la duración total de las pruebas.
El informe incluye además `timings`: `phases` desglosa cada fase, `shells`
registra la carga y la sonda de cada shell/REPL, `operations` conserva las
acciones con duración explícita y `timeline` anota todos los eventos con su
tiempo acumulado (`elapsedMs`) y el tiempo desde el punto de control anterior
(`sincePreviousMs`). La salida del smoke muestra el mismo resumen mientras
termina, por lo que una shell lenta o una operación concreta se puede localizar
sin esperar a analizar el JSON.

El smoke espera eventos reales de WebDriver, del compositor y del repintado
del banner, sin repetir comandos de shell después de cada resize. Esto reduce
el tiempo de la batería sin quitar tamaños, paneles ni estados de ventana.
Para investigar específicamente la ruta de teclado de `sysinfo` se puede usar
`E2E_FORCE_SHELL_REFRESH=1 npm run e2e`; también admite `E2E_WM_TIMEOUT_MS`,
`E2E_POLL_INTERVAL_MS`, `E2E_FOCUS_SETTLE_MS` y `E2E_COMMAND_SETTLE_MS` para
diagnosticar máquinas especialmente lentas.

---

[← Métricas de rendimiento](metricas-de-rendimiento.md)
