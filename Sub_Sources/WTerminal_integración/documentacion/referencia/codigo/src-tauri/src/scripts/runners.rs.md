# `src-tauri/src/scripts/runners.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/scripts/runners.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): La tabla de los tipos de archivo que sabe ejecutar WTerminal (`FILE_RUNNERS`): extensión, lenguaje, grupo, programas y cómo se ejecuta o se compila. De ella salen las extensiones del Explorador, sus grupos en Ajustes, los tipos de la Biblioteca y qué programa se ofrece instalar.

**Lo que dice el propio archivo:**

> Con qué se ejecuta cada tipo de archivo: una sola tabla.
>
> De aquí salen `wterminal run`, los menús del Explorador, «Abrir con», el
> doble clic, la lista de Ajustes › Integración con Windows y los tipos de
> archivo de la Biblioteca y la Ruta actual (`types.rs`). Cada fila es una
> extensión de lo que WTerminal instala o abre (shells, lenguajes y sus REPL,
> bases de datos, herramientas, WSL, contenedores y máquinas virtuales) con la
> orden que la ejecuta. Añadir un tipo es añadir su fila y, en las pruebas, su
> ejemplo: `cada_fila_tiene_su_ejemplo` falla si falta.
>
> La orden siempre se escribe en la pestaña, a la vista, como todo lo que
> lanza WTerminal. `scriptRunCommands` manda sobre esta tabla.

*Rust · 589 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Group` | enumeración | Dónde se agrupa cada extensión en Ajustes y en la Biblioteca. |
| `Group::id` | función | Su nombre se traduce con `settings.assocGroup.<id>`. |
| `Group::label` | función | Su nombre en español. |
| `Group::is_source` | función | En la carpeta de un proyecto, lo suyo es casi siempre código fuente y no algo que lanzar. |
| `How` | enumeración | Cómo se ejecuta un archivo. |
| `FileRunner` | estructura | Una fila de la tabla. |
| `FileRunner::is_ready` | función | Si se puede ejecutar en este equipo: el lanzador siempre tiene con qué o lo ofrece; lo demás, si hay alguno de sus programas. |
| `FILE_RUNNERS` | estática | Lo que se propone de fábrica para el doble clic son los scripts: un `.c`, un `.db` o un `.php` se abren casi siempre para editarlos o con su programa. |
| `runner_for` | función | La fila de una extensión (con o sin punto, en mayúsculas o minúsculas). |
| `runner_for_path` | función | La fila del tipo de un archivo. |
| `build_dir` | función | La carpeta de los compilados, en la temporal del sistema. |
| `clean_old_builds` | función | Borra los compilados de hace más de una semana. Los que se están usando no se dejan borrar y se quedan para la próxima. |
| `command_line_here` | función | La orden de la fila que ejecuta `path`, con los programas de este equipo. |
| `missing_program` | función | El programa que le falta a este equipo para ejecutar `path`: el que se ofrece instalar. |
| `command_line` | función | La orden que ejecuta `path` en la shell `kind`, o `None` si esa extensión la ejecuta el lanzador o no se puede desde ahí. `args` va detrás tal cual (ya citado para la shell) e `installed` dice cómo se llama a un programa que está en el PATH. |

## Relaciones

**Usa:** [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/terminal/shell_paths.rs`](../terminal/shell_paths.rs.md)

**Lo usan:** [`src-tauri/src/app/external_open.rs`](../app/external_open.rs.md), [`src-tauri/src/app/run_rule.rs`](../app/run_rule.rs.md), [`src-tauri/src/app/startup.rs`](../app/startup.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/packages/command_not_found.rs`](../packages/command_not_found.rs.md), [`src-tauri/src/platform/script_associations.rs`](../platform/script_associations.rs.md), [`src-tauri/src/platform/shell_probe/tests.rs`](../platform/shell_probe/tests.rs.md), [`src-tauri/src/platform/windows_shell_extras.rs`](../platform/windows_shell_extras.rs.md)
