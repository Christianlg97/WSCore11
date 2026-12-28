# `src-tauri/src/config/programs_more.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/programs_more.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Más programas de esa pestaña: Git Bash (`.bashrc`/`.inputrc`), npm, pip, WinGet (`settings.json` con copia), Python y Node (variables de usuario), Claude Code y Gemini CLI (`settings.json`), Codex (`config.toml`), WSL, Gradle y AWS (`clave=valor`) y gh (`gh config`), cada uno solo con sus claves. Un archivo que no es UTF-8 no se toca.

**Lo que dice el propio archivo:**

> Más programas para la pestaña Programas (22-11, Romen: «todas las
> posibles… git, sesiones de las IA, herramientas, tools»): Git Bash, npm,
> pip, WinGet, Python, Node, Claude Code y Codex. Igual que en
> `programs.rs`, cada valor se guarda donde lo lee el propio programa.
>
> WTools/LTools no tienen un archivo de ajustes propio: su integración está
> en Ajustes › Integración y sus acciones fijadas en la Biblioteca.

*Rust · 1165 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `option` | función | — |
| `setting` | función | — |
| `toggle` | función | — |
| `section` | función | — |
| `sections_template` | función | Las secciones nuevas, sin valores. |
| `number_range` | función | Rango de los ajustes numéricos de estas secciones. |
| `ini_get` | función | Valor de una clave de un archivo `clave=valor`, dentro de `[section]` o, sin sección, antes de la primera (`gradle.properties`, `.npmrc`). |
| `ini_set` | función | Pone o quita esa clave en su sección; lo demás, comentarios incluidos, queda igual. |
| `text_to_edit` | función | El texto de un archivo que se va a reescribir. Sin archivo, vacío; uno que no se puede leer entero es un error: tomarlo por vacío lo borraría. |
| `BLOCK_START` | constante | — |
| `BLOCK_END` | constante | — |
| `block_values` | función | Valores guardados en un bloque marcado: `# wt:<id>=<valor>`. |
| `with_block` | función | El texto con el bloque puesto al día; lo de fuera no se toca y, sin valores, el bloque desaparece. `render` da la línea de cada ajuste. |
| `gitbash_line` | función | — |
| `json_get` | función | Lee `a.b.c` de un JSON (cadena, número o booleano, como texto). |
| `json_set` | función | Pone o quita `a.b.c`, sin tocar el resto. `typed` decide el tipo JSON. |
| `strip_line_comments` | función | Quita los comentarios de línea `//` fuera de cadenas (el settings.json de WinGet los lleva) para poder leerlo como JSON. |
| `toml_get` | función | Valor de una clave de primer nivel (antes de la primera tabla `[x]`). |
| `toml_set` | función | Pone o quita una clave de primer nivel, sin tocar tablas ni comentarios. |
| `available` | función | — |
| `read_all` | función | Todo lo guardado de un programa con una sola orden: `pip config get` y `gh config get` arrancan un proceso por ajuste. |
| `read` | función | — |
| `write` | función | — |
| `is_env_id` | función | ¿Es una variable de usuario? Lo son los ajustes con el id en mayúsculas. |
| `env_shown` | función | Lo leído de una variable de usuario, como lo enseña Ajustes. |
| `env_stored` | función | Lo que se guarda en la variable; vacío la quita. El valor de fábrica es quitarla: muchos programas solo miran si existe (`DENO_NO_PROMPT`). |
| `user_env_get` | función | — |
| `user_env_write` | función | — |

## Relaciones

**Usa:** [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/platform/path_integration.rs`](../platform/path_integration.rs.md)

## Lo que garantizan sus pruebas

8 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Un archivo ini cambia solo su clave
- Un archivo que no es utf8 no se pisa
- Las variables se guardan como las lee cada programa
- Las lineas nuevas de git bash van a su archivo
- El bloque de git bash no toca lo demas
- El json cambia solo su clave
- El settings de winget se lee con sus comentarios
- El toml de codex cambia solo su clave
