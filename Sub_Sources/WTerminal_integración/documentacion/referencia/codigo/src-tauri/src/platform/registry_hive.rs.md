# `src-tauri/src/platform/registry_hive.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/registry_hive.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Leer y escribir el registro del usuario (y el del equipo): verbos, clases y de qué copia de WTerminal es una orden. `TestHive` da a cada prueba una rama propia que se borra al terminar.

**Lo que dice el propio archivo:**

> El registro que lee y escribe la integración con Windows, y cómo se leen las
> órdenes que hay en él.
>
> Se escribe en el del usuario; el del equipo solo se lee, salvo en la terminal
> predeterminada de las consolas de administrador ([`Hive::machine`]). Las
> pruebas trabajan en una rama aparte de HKCU con la misma forma, así que
> ejercitan el código de verdad sin tocar el registro de quien las lanza.

*Rust · 543 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `command_exe` | función | El ejecutable al que llama una orden del registro (`"C:\x\a.exe" run "%1"` o `C:\x\a.exe /x`), sin comillas. |
| `command_points_to` | función | Si una orden (o el valor de App Paths) lanza `exe`: su primer argumento, con o sin comillas, es esa ruta (sin distinguir mayúsculas ni barras). Al desinstalar una copia sirve para quitar solo lo que escribió ella. |
| `is_wterminal_exe` | función | Si un ejecutable se llama como los de WTerminal (el instalado y los portables, `WTerminal-1.0.0-Portable.exe`). |
| `points_to_missing_wterminal` | función | Una orden de WTerminal cuyo ejecutable ya no existe: se movió, se borró el portable o lo apartó un antivirus. Solo cuenta si el ejecutable parece de WTerminal: lo de otros programas nunca se toca. |
| `ours_or_gone` | función | Lo único que cambia o quita una copia de WTerminal: lo suyo y lo de las que ya no existen. Lo de otra copia que sigue existiendo se queda. |
| `system` | función | El registro de verdad. |
| `machine` | función | El del equipo como si fuera el del usuario, para lo que un administrador registra para todos. |
| `user_value` | función | Un texto del registro del usuario. |
| `user_number` | función | Un número del registro del usuario. |
| `user_exists` | función | — |
| `machine_class_value` | función | Un texto de las clases del equipo (lo que ponen Windows y los instaladores para todos los usuarios). |
| `class_value` | función | Un texto de las clases como lo ve Windows (`HKEY_CLASSES_ROOT`): lo del usuario manda sobre lo del equipo. |
| `class_exists` | función | — |
| `put` | función | Escribe un texto si no estaba ya. Devuelve si cambió algo. |
| `put_number` | función | — |
| `replace_text` | función | Cambia un texto que ya estaba sin cambiar su tipo (con variables sin expandir o normal). |
| `put_verb` | función | Un verbo del menú del Explorador: su texto, su icono (el del ejecutable), el escudo si pide administrador y su orden. Devuelve si cambió algo. |
| `verb_command` | función | La orden de un verbo del usuario. |
| `delete_value` | función | Borra un valor. Devuelve si estaba. |
| `delete_tree` | función | Borra una clave con todo lo que cuelga de ella. Devuelve si estaba. |
| `value_names` | función | — |
| `subkeys` | función | — |
| `prune` | función | Borra una clave del usuario si quedó vacía (sin valores ni subclaves), y después las de encima mientras también lo estén. Nunca llega a `base`. |
| `prune_class` | función | [`Hive::prune`] en las clases del usuario. |
| `new` | función | — |
| `machine` | función | El equipo de esta prueba, para escribir en él como administrador. |
| `put_expandable` | función | Un texto con variables sin expandir. |
| `is_expandable` | función | Si un valor guarda sus variables sin expandir. |
| `put_machine_class` | función | Lo que pondría Windows o un instalador para todos los usuarios. |
| `user_texts` | función | Los textos del registro del usuario: su clave, su nombre y su dato. |
| `user_dump` | función | Todo lo que hay en el registro del usuario, para comparar antes y después. |

## Relaciones

**Lo usan:** [`src-tauri/src/platform/default_terminal.rs`](default_terminal.rs.md), [`src-tauri/src/platform/explorer_menus.rs`](explorer_menus.rs.md), [`src-tauri/src/platform/script_associations.rs`](script_associations.rs.md), [`src-tauri/src/platform/shell_probe/keys.rs`](shell_probe/keys.rs.md), [`src-tauri/src/platform/shell_probe/tests.rs`](shell_probe/tests.rs.md), [`src-tauri/src/platform/shell_startup_legacy.rs`](shell_startup_legacy.rs.md), [`src-tauri/src/platform/windows_shell_extras.rs`](windows_shell_extras.rs.md), [`src-tauri/src/platform/windows_shell_legacy.rs`](windows_shell_legacy.rs.md)

## Lo que garantizan sus pruebas

6 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El ejecutable de una orden del registro se lee con y sin comillas
- Lo de una copia de wterminal que ya no existe se reconoce
- Al desinstalar se reconoce lo que apunta a esta copia
- Lo del usuario manda y lo del equipo solo se lee
- Un texto se cambia sin cambiar su tipo
- Solo se podan las claves vacias
