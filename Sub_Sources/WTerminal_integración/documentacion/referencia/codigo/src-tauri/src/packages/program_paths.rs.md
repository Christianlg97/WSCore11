# `src-tauri/src/packages/program_paths.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/packages/program_paths.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Programas que su instalador deja fuera del PATH (MariaDB, PostgreSQL, R, OpenVPN, QEMU, MySQL, Make, Maxima, SWI-Prolog, 7-Zip, SuperCollider, el `sh` de Git): los busca por la carpeta que registró su instalador, por la carpeta propia y por Program Files, y pone sus carpetas detrás del PATH de lo que lanza WTerminal. Se recalcula al arrancar, al guardar Ajustes y tras cada acción del panel.

**Lo que dice el propio archivo:**

> Programas que su instalador deja fuera del PATH.
>
> WinGet instala MariaDB, PostgreSQL, R, OpenVPN, QEMU, MySQL, Make,
> Maxima, SWI-Prolog, 7-Zip, GNU Octave, LLVM o SuperCollider con su
> instalador de siempre, y ninguno añade su carpeta `bin` al PATH. Con la carpeta propia acaban en
> `<carpeta propia>\programas\<id>` y sin ella en Program Files, pero en los
> dos casos `mariadb`, `psql` o `R` no se encontraban: «Ver versión» daba
> «no se reconoce», sus entornos (`lang:mariadb`, `lang:r`…) no salían y la
> sonda de la build los daba por no instalados (06-12, tras la build 110;
> la instalación real del catálogo los había instalado con ✔ el 29-11).
>
> WTerminal añade esas carpetas DETRÁS del PATH de todo lo que lanza
> (`process::set_extra_path_tail`): no tapan nada de lo que el PATH ya
> encuentra y no se escriben en el PATH del sistema, como dejan sus
> instaladores. Cada programa se busca por la carpeta que registró su
> instalador («Aplicaciones instaladas»), por su sitio en la carpeta propia y
> por su carpeta de siempre, y solo entra si su ejecutable está ahí.

*Rust · 526 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `ProgramBin` | estructura | Un programa que su instalador deja fuera del PATH. |
| `PROGRAM_BINS` | constante | — |
| `RegisteredProgram` | estructura | Una entrada de «Aplicaciones instaladas»: nombre, `InstallLocation` y `DisplayIcon` (sin el `,0` del final). |
| `program_bin_dirs_from` | función | Las carpetas que hay que añadir detrás del PATH, en el orden de [`PROGRAM_BINS`] y sin repetir. `store_programs` es la carpeta `programas` de la carpeta propia (si está activa) y `program_files` las de Program Files. `is_file` se pasa para probarlo sin tocar el disco. |
| `refresh` | función | Recalcula las carpetas y las pone detrás del PATH de lo que lanza WTerminal. Se llama al arrancar, al guardar Ajustes y cada vez que una acción del panel instala o quita algo (`invalidate_detection_caches`). |

## Relaciones

**Usa:** [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md)

**Lo usan:** [`src-tauri/src/app/run_rule.rs`](../app/run_rule.rs.md), [`src-tauri/src/config/toolchain_store.rs`](../config/toolchain_store.rs.md), [`src-tauri/src/packages/commands.rs`](commands.rs.md), [`src-tauri/src/scripts/runners/tests.rs`](../scripts/runners/tests.rs.md)

## Lo que garantizan sus pruebas

6 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Octave y llvm entran por su registro o su carpeta propia
- Encuentra cada programa por su registro su carpeta propia o program files
- Git deja su sh y los que empiezan igual no
- Supercollider entra por el icono de su carpeta con version
- El que no registra su carpeta la dice en su clave
- Sin su ejecutable una carpeta no entra
