# WTerminal · Qué lleva cada línea

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Datos y registros](README.md)

## 2. Qué lleva cada línea

Los registros llevan hora UTC con milisegundos, identificador de sesión y
metadatos JSON. Se anotan la migración, el arranque, cada PTY, duración de
procesos y cierre. Para investigar una sesión concreta se puede usar
`LTERMINAL_LOG_LEVEL=debug` en las dos plataformas; en Windows vale también la
antigua `WINSLIM_LOG_LEVEL` (`logger.rs`). En ese nivel `settings_save` anota
también cada fase del guardado.

---

[← Dónde están los registros](donde-estan-los-registros.md) · [Diagnóstico desde la página: `__wtPendingIpc`, `__wtTerminalState` y `__wtInputState` →](diagnostico-desde-la-pagina-wtpendingipc-wtterminalstate.md)
