# `src-tauri/src/app/profile_parts.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/app/profile_parts.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Las partes de un perfil portable (schemaVersion 2): ajustes (subconjunto y parche), programas, proyectos (`merge_projects`), Biblioteca (`collect_library`/`restore_library`, sin pisar nada), `parts_in` y `summarize`. Con pruebas.

**Lo que dice el propio archivo:**

> Perfiles portables por partes (20-12, Romen: «modularizar los perfiles…
> que guardara un perfil, y que el usuario elija qué guardará: ajustes
> (global o de forma más concreta), programas (ofreciendo autoinstalar todos
> los programas que ya tenías instalados), proyectos (GitHub), biblioteca
> (scripts)»).
>
> Un perfil de la versión 2 dice qué partes lleva (`parts`) y solo trae
> esas. Al importarlo se elige cuáles restaurar. Los de la versión 1 (solo
> ajustes y plugins) se siguen leyendo igual.
>
> Aquí están las piezas sin efectos (qué entra en cada parte y cómo se
> restaura), con sus tests; `commands.rs` las junta con el disco, el
> catálogo y los ajustes.

*Rust · 702 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PROFILE_PARTS` | constante | Las partes de un perfil, en el orden en que se enseñan. |
| `PROFILE_PARTS_DEFAULT` | constante | De fábrica se guardan todas. |
| `SCHEMA_VERSION` | constante | Versión del documento que se escribe ahora; se leen la 1 y la 2. |
| `parts_text` | función | Las partes válidas de un texto «a,b,c», sin repetir y en el orden de [`PROFILE_PARTS`]. Sin ninguna válida, las de fábrica: un perfil vacío no sirve para nada. |
| `parts_list` | función | — |
| `settings_keys_text` | función | Las claves de ajustes elegidas (`profileSettingsKeys`): solo las que son preferencias, sin repetir. Vacío = todas. |
| `parts_in` | función | Las partes que trae un documento. Uno de la versión 1 trae ajustes y, si los tiene, plugins. |
| `part_field` | función | El campo del documento donde va cada parte. |
| `settings_subset` | función | Los ajustes que se guardan: todos, o solo `keys` si se eligieron. |
| `settings_patch` | función | El cambio que se guarda al restaurar los ajustes: solo las claves que trae el perfil (y, si se piden, solo esas), validadas junto a las de ahora. Antes un perfil sustituía todo: una clave que no traía volvía a la de fábrica. |
| `ProgramsPart` | estructura | — |
| `clean_action_ids` | función | Ids de acción válidos (los del catálogo: letras, cifras, `-`, `_`, `.`). |
| `ProjectsPart` | estructura | — |
| `ProjectsRestore` | estructura | — |
| `merge_projects` | función | Los anclados de después: los de ahora más los del perfil (sin quitar ninguno) y, anclados también, los repositorios que estaban descargados y aquí no lo están. `valid_owner` y `valid_repo` validan como Proyectos. |
| `LibraryFile` | estructura | — |
| `LibraryPart` | estructura | — |
| `LIBRARY_FILE_MAX` | constante | — |
| `LIBRARY_TOTAL_MAX` | constante | — |
| `safe_library_path` | función | Una ruta relativa segura dentro de la Biblioteca: sin raíz, sin `..`, sin unidades ni nombres vacíos. |
| `collect_library` | función | Los scripts de la Biblioteca que se pueden guardar en un perfil: texto UTF-8 sin bytes nulos, de hasta 512 KiB cada uno y 8 MiB en total. |
| `LibraryRestore` | estructura | — |
| `restore_library` | función | Escribe los scripts del perfil en la Biblioteca sin pisar ninguno. |
| `ProfileSummary` | estructura | Cuánto trae cada parte, para enseñarlo antes de importar. |
| `summarize` | función | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`themeId`

## Relaciones

**Lo usan:** [`src-tauri/src/app/commands.rs`](commands.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md)

## Lo que garantizan sus pruebas

9 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Las partes se ordenan y sin ninguna valida son todas
- Las claves de ajustes elegidas solo valen si son ajustes
- Un perfil de la version 1 trae ajustes y plugins
- Los ajustes elegidos son solo esos y al restaurar no tocan los demas
- Los ids de programas se limpian
- Los proyectos se suman y lo que no esta aqui queda anclado para clonar
- Una ruta de la biblioteca no sale de su carpeta
- La biblioteca se guarda y se restaura sin pisar nada
- El resumen cuenta cada parte
