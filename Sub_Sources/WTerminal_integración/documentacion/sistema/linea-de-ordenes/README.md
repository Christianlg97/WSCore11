# WTerminal · Línea de órdenes

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › Línea de órdenes

> Los argumentos de `wterminal.exe` para el sistema, las IA, el instalador y las pruebas.

## Argumentos de la línea de órdenes


`wterminal.exe` (y `lterminal` en Linux) se abre sin argumentos. Los que
acepta sirven para integrarse con el sistema, con el instalador y con las IA.
Ninguno ejecuta un archivo en silencio. Están en `src-tauri/src/lib.rs`
(`run` y `apply_runtime_argument_overrides`) y en el módulo de cada uno.

## Contenido

| Página | De qué trata |
|---|---|
| [Para usarlos a mano o desde el sistema](para-usarlos-a-mano-o-desde-el-sistema.md) |  |
| [Para las IA que lanza WTerminal](para-las-ia-que-lanza-wterminal.md) | El protocolo de `--ctl`, por una tubería que solo puede abrir el propio usuario. |
| [Para el instalador](para-el-instalador.md) |  |
| [Para las pruebas](para-las-pruebas.md) | El smoke de la build arranca el `.exe` con `ShellExecute`, que pide UAC y no conserva las variables de entorno del proceso que lo lanza. |
