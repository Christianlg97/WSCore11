# `src-tauri/src/scripts/runners/tests.rs`

[Documentación](../../../../../../README.md) › [Referencia del código](../../../../README.md) › `src-tauri/src/scripts/runners/tests.rs`

**Qué es** (del [mapa del código](../../../../../../arquitectura/mapa-del-codigo/README.md)): Un ejemplo por tipo, su orden en cada shell y su ejecución de verdad (`npm run test:runners`).

**Lo que dice el propio archivo:**

> Cada fila de la tabla, con un ejemplo que se ejecuta de verdad.

*Rust · 939 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `git_bash` | función | — |
| `run_all` | función | — |

## Relaciones

**Usa:** [`src-tauri/src/environments/mod.rs`](../../environments/mod.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../../infrastructure/process.rs.md), [`src-tauri/src/packages/command_not_found.rs`](../../packages/command_not_found.rs.md), [`src-tauri/src/packages/program_paths.rs`](../../packages/program_paths.rs.md), [`src-tauri/src/platform/mod.rs`](../../platform/mod.rs.md), [`src-tauri/src/scripts/mod.rs`](../mod.rs.md), [`src-tauri/src/scripts/scan.rs`](../scan.rs.md), [`src-tauri/src/scripts/types.rs`](../types.rs.md)

## Lo que garantizan sus pruebas

18 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Cada extension sale una vez y en minusculas
- Cada grupo tiene nombre y alguna extension
- Cada fila tiene su ejemplo
- Cada fila da una orden en cada shell
- Lo que ejecuta el lanzador lo sabe ejecutar
- Las ordenes son las de cada programa
- La orden de lo que no se ejecuta solo
- Lo que se compila va a la carpeta temporal y se ejecuta si compila
- El nombre de lo compilado es estable y no lleva nada raro
- Lo que falta se ofrece instalar con el catalogo
- Se usa el programa que este instalado
- En git bash un bat lo ejecuta cmd con la orden entera
- En git bash un nombre raro no cuela ordenes en un bat
- En git bash un bat se llama por su nombre completo
- El nombre del archivo no puede colar otra orden
- Lo que solo existe en windows no se lanza desde linux
- El tipo se saca del nombre del archivo
- Cada tipo se ejecuta de verdad
