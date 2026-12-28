# `src-tauri/src/scripts/types.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/scripts/types.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Los tipos de archivo de la Biblioteca y la Ruta actual (`FileTypes`): los de la tabla `runners.rs`, los del usuario y lo que solo se abre (`RESOURCES`), con su grupo, su nombre traducido y si vienen marcados.

**Lo que dice el propio archivo:**

> Qué clases de archivo reconoce el panel y cómo se agrupan.
>
> Lo que se ejecuta sale de la tabla común (`runners.rs`); aquí solo se añade
> lo que no ejecuta ninguna orden: programas, paquetes y lo que se abre con la
> aplicación del sistema. La ventana no tiene lista propia: pinta la que le
> llega de [`FileTypes`].

*Rust · 665 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `ScriptType` | enumeración | Cómo se ejecuta (o se abre) un archivo. No es lo mismo que su extensión: un archivo sin extensión con shebang `#!/bin/bash` es `Shell`. |
| `ScriptType::runnable` | función | Se lanza escribiendo un comando en la terminal. |
| `SCRIPT_TYPES` | estática | Extensión -> tipo, de lo que ejecuta el lanzador (`launch.rs`). El shebang solo manda cuando la extensión no dice nada. |
| `EXT_INTERPRETERS` | estática | Extensión -> intérprete por defecto, cuando el archivo no trae shebang. La primera de cada intérprete es la de los archivos sin extensión que lo piden en su shebang. |
| `script_type_for_ext` | función | — |
| `interpreter_for_ext` | función | — |
| `BINARIES` | constante | Los programas sin extensión, que en Unix se conocen por su permiso. |
| `KnownExt` | estructura | Lo que se sabe de una extensión. |
| `FileType` | estructura | Una casilla de «Tipos de archivo». |
| `FileGroup` | estructura | — |
| `FileTypes` | estructura | Todos los tipos de archivo del panel, con lo que se sabe de cada extensión. |
| `FileTypes::here` | función | Los de este equipo, con las órdenes que haya puesto el usuario. |
| `FileTypes::new` | función | `own` son las órdenes del usuario (`scriptRunCommands`). |
| `FileTypes::known` | función | Lo que se sabe de una extensión, en minúsculas y con punto. |
| `FileTypes::types` | función | — |
| `FileTypes::all_ids` | función | — |
| `FileTypes::default_ids` | función | — |
| `FileTypes::chosen` | función | Las casillas que pide la ventana: sin lista, las de fábrica; con ella, las que existen. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`scriptRunCommands`

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/script_associations.rs`](../platform/script_associations.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md)

**Lo usan:** [`src-tauri/src/scripts/pins.rs`](pins.rs.md), [`src-tauri/src/scripts/runners/tests.rs`](runners/tests.rs.md)

## Lo que garantizan sus pruebas

14 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Cada extension del lanzador tiene su tipo
- Cada fila de la tabla esta en el panel y se ejecuta
- Cada extension conocida sale en una sola casilla
- Cada casilla tiene un id propio y algo dentro
- Las extensiones de un lenguaje van juntas
- Lo que se abre no se ejecuta y lo de una orden hace las dos cosas
- Es codigo fuente lo de los lenguajes y no lo de las shells
- De fabrica se marca lo que ejecuta el propio sistema
- Cada sistema ensena primero lo suyo
- Lo que solo existe en windows no se ofrece fuera
- Las ordenes del usuario anaden sus extensiones
- Una casilla desconocida se descarta sin tirar las demas
- Cada interprete de shebang lleva a una casilla
- Los nombres se traducen con su clave
