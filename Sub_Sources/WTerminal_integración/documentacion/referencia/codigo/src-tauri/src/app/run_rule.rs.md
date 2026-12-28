# `src-tauri/src/app/run_rule.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/app/run_rule.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Con qué orden se ejecuta un archivo (`RunRule`), igual en el panel, en el Explorador y en `wterminal run`: la del usuario (`scriptRunCommands`), la de su fila de `runners.rs` o la del lanzador de scripts. También qué programa falta.

**Lo que dice el propio archivo:**

> Con qué orden se ejecuta un archivo. Es la misma regla para `wterminal run`,
> los menús del Explorador y los botones de la Biblioteca y la Ruta actual:
>
> 1. La que puso el usuario para esa extensión (`scriptRunCommands`).
> 2. La de su fila de la tabla (`scripts/runners.rs`).
> 3. El lanzador de scripts (`scripts/launch.rs`), según el tipo y el shebang.

*Rust · 406 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `RunRule` | enumeración | — |
| `RunRule::of` | función | `None` si WTerminal no sabe ejecutar ese archivo. |
| `RunRule::shells` | función | Las shells que pide el archivo, por orden de preferencia; vacío si vale la que haya. |
| `RunRule::command` | función | Lo que se escribe en la pestaña, o `None` si no se puede ejecutar desde ese entorno. `args` va detrás tal cual. |
| `RunRule::missing_program` | función | El programa que falta en este equipo para ejecutarlo, si es de los que WTerminal elige. En una distro o un contenedor no se mira: sus programas son otros. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`scriptRunCommands`

## Relaciones

**Usa:** [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/packages/program_paths.rs`](../packages/program_paths.rs.md), [`src-tauri/src/scripts/launch.rs`](../scripts/launch.rs.md), [`src-tauri/src/scripts/mod.rs`](../scripts/mod.rs.md), [`src-tauri/src/scripts/runners.rs`](../scripts/runners.rs.md)

## Lo que garantizan sus pruebas

6 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Manda la orden del usuario luego la tabla y luego el lanzador
- Todo lo que el panel deja ejecutar tiene su orden
- Los argumentos van detras de la orden del usuario
- Como administrador la orden se escribe para la consola elevada
- Como administrador se ejecuta de verdad
- Solo se ofrece instalar lo que elige wterminal
