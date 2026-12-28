# `src-tauri/src/environments/languages.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/environments/languages.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): REPL y herramientas de lenguajes. Los de WSL (`detect_wsl_language_environments`) se lanzan con `wsl::repl_launch_args` y solo con las herramientas que se pueden ejecutar (`InstalledDistro::runnable_tools`).

**Lo que dice el propio archivo:**

> Entornos de LENGUAJE: además de las shells del sistema, el selector ofrece
> el intérprete interactivo (REPL) de los lenguajes instalados en la máquina.
> Elegir uno abre el REPL real dentro de la pestaña, con su propio pty.
>
> Port de `electron/main/languageEnv.js`.
>
> Estos entornos se marcan con `repl: true` porque NO son shells:
>   - no se les inyectan alias (un `doskey` o un `alias` escrito dentro de un
>     intérprete de Python es un error de sintaxis),
>   - las acciones que escriben comandos (lanzar un script, instalar una
>     dependencia) se enrutan a una shell de verdad.
>
> La detección solo mira si el ejecutable existe; no se instala nada ni se
> ejecuta el lenguaje durante el arranque.

*Rust · 739 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `LANGUAGE_GROUP` | constante | — |
| `Probe` | estructura | Cómo se comprueba y se localiza cada intérprete. Se inyecta para poder probar la detección sin depender de lo que haya instalado en la máquina, y porque quien llama ya conoce los casos especiales (el alias de Python de la Microsoft Store, ver `path_env::is_tool_installed`). |
| `detect_language_environments` | función | — |
| `unix_language_executables` | función | Ejecutables Unix que puede ofrecer una distro WSL. Se deriva del mismo catálogo que usa Linux para no mantener una lista paralela solo para WSL. |
| `detect_wsl_language_environments` | función | Detecta los mismos REPL que Linux, pero lanzándolos a través de `wsl.exe`. `installed` procede de una única sonda de la distro; no se arranca un proceso por cada lenguaje. |

## Relaciones

**Usa:** [`src-tauri/src/config/plugins.rs`](../config/plugins.rs.md), [`src-tauri/src/environments/mod.rs`](mod.rs.md), [`src-tauri/src/environments/wsl.rs`](wsl.rs.md)

**Lo usan:** [`src-tauri/src/environments/ai.rs`](ai.rs.md), [`src-tauri/src/environments/mod.rs`](mod.rs.md), [`src-tauri/src/environments/wsl.rs`](wsl.rs.md)

## Lo que garantizan sus pruebas

17 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Solo aparecen los interpretes instalados
- Windows y unix buscan binarios distintos para python
- Crystal inicia el interprete interactivo en ambas plataformas
- Dart cli no se ofrece como repl interactivo
- Herramientas sin repl estable no aparecen en el selector
- Duckdb evade la espera de color en ambas plataformas
- Scala usa el launcher real de arch y el de windows
- Un repl se marca como tal y no como shell
- Se conservan los argumentos y la nota de cada lenguaje
- Wsl reutiliza el catalogo linux y conserva el comando completo
- Wsl no repite un repl que esta en los dos catalogos
- Si no se resuelve la ruta se usa el nombre a secas
- El catalogo modular es valido y no repite ids
- El catalogo modular respeta ejecutables por plataforma
- Todos los lenguajes declarados tienen candidato nativo para windows
- El catalogo modular no fragmenta el selector por categoria
- Los ids de lenguaje son unicos
