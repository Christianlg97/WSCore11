# `src-tauri/src/terminal/powershell.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/powershell.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Adaptación de comandos a PowerShell.

**Lo que dice el propio archivo:**

> Preparación del host PowerShell para una shell interactiva.
>
> PSReadLine consulta la posición del cursor al arrancar. Si el backend ya
> escribió el inicializador por el PTY antes de que esa consulta termine, la
> línea puede ser consumida por PSReadLine en vez de ejecutarse. El comando
> de arranque lee primero una única línea por stdin y la evalúa antes de que
> PowerShell entre en su prompt interactivo.

*Rust · 140 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `prepare_spawn_args` | función | Añade un lector de una línea antes de activar el prompt de PowerShell. |

## Relaciones

**Usa:** [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/terminal/session_files.rs`](session_files.rs.md)

**Lo usan:** [`src-tauri/src/terminal/tabs.rs`](tabs.rs.md)

## Lo que garantizan sus pruebas

4 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Powershell lee el inicializador antes de abrir el prompt
- Conserva noexit y no envuelve comandos o scripts explicitos
- En e2e el historial se desvia antes de leer la primera linea
- No altera los argumentos de otros tipos de shell
