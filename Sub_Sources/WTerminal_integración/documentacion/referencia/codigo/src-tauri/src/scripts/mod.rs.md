# `src-tauri/src/scripts/mod.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/scripts/mod.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): API interna de Biblioteca.

**Lo que dice el propio archivo:**

> Lanzador de scripts: qué archivos reconoce, cómo los busca y con qué
> comando los lanza en cada shell.
>
> Port de `electron/main/scriptLauncher.js`, repartido en tres piezas porque
> son tres responsabilidades distintas: el catálogo de tipos, el recorrido del
> disco y la construcción del comando.

*Rust · 23 líneas*

## Relaciones

**Lo usan:** [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/app/run_rule.rs`](../app/run_rule.rs.md), [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/scripts/runners/tests.rs`](runners/tests.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)
