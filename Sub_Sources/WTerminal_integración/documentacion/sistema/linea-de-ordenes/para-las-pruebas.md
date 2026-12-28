# WTerminal · Para las pruebas

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Línea de órdenes](README.md)

## 4. Para las pruebas

El smoke de la build arranca el `.exe` con `ShellExecute`, que pide UAC y no
conserva las variables de entorno del proceso que lo lanza. Estos argumentos
son esas variables, y se aplican antes de leer ninguna ruta ni ajuste:

| Argumento | Variable que pone |
|---|---|
| `--wterminal-smoke-token <valor>` | `LTERMINAL_SMOKE_TOKEN` |
| `--wterminal-log-file <ruta>` | `LTERMINAL_LOG_FILE` |
| `--wterminal-e2e-app-data-dir <ruta>` | `LTERMINAL_E2E_APP_DATA_DIR` |
| `--wterminal-e2e-pipe <nombre>` | `WTERMINAL_PIPE` |
| `--wterminal-smoke-auto-exit` | `LTERMINAL_SMOKE_AUTO_EXIT=1` |
| `--wterminal-e2e-testing` | `LTERMINAL_E2E_TESTING=1` |
| `--wterminal-e2e-disable-admin` | `LTERMINAL_E2E_DISABLE_ADMIN=1` |
| `--wterminal-e2e-disable-path-auto` | `LTERMINAL_E2E_DISABLE_PATH_AUTO=1` |

Los que llevan valor aceptan `--arg valor` y `--arg=valor`.

---

[← Para el instalador](para-el-instalador.md)
