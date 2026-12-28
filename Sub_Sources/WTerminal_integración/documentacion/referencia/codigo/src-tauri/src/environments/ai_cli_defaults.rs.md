# `src-tauri/src/environments/ai_cli_defaults.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/environments/ai_cli_defaults.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): (Llegan también a lo que lanza el chat: `hidden_command` añade el entorno base desde el 13-11.) Valores por defecto de sistema para Gemini CLI y Qwen Code (`GEMINI_CLI_SYSTEM_DEFAULTS_PATH`, `QWEN_CODE_SYSTEM_DEFAULTS_PATH`, `general.enableAutoUpdate: false`): sin ellos, al arrancar lanzaban `npm install -g` en una consola aparte que Windows abría en otra ventana o pestaña de Windows Terminal. Siguen avisando de la versión nueva; los ajustes del usuario y sus variables mandan (`process::set_base_environment`).

**Lo que dice el propio archivo:**

> Valores por defecto para las IA de terminal que se lanzan desde WTerminal.
>
> Gemini CLI y Qwen Code buscan actualizaciones al arrancar y, si hay una,
> lanzan `npm install -g …` con `detached: true`. En Windows eso crea una
> consola nueva, que la terminal predeterminada (Windows Terminal) abre en
> otra ventana o pestaña, fuera de WTerminal. Las dos aceptan un archivo de
> valores por defecto de sistema por variable de entorno, con la prioridad
> más baja: aquí se desactiva solo la actualización automática (siguen
> avisando de que hay versión nueva, y Dependencias ofrece actualizar). Si el
> usuario fija `general.enableAutoUpdate` en sus ajustes, manda el suyo; y si
> ya define estas variables, no se pisan (`process::child_environment`).

*Rust · 71 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `DEFAULTS_VARIABLES` | constante | Variables de cada CLI que apuntan a su archivo de valores por defecto. |
| `DEFAULTS_JSON` | constante | El contenido: el mismo esquema (`general.enableAutoUpdate`) en las dos. |
| `prepare_in` | función | Escribe el archivo en `dir` (si cambió) y devuelve las variables que lo señalan. Sin archivo no se publica nada: mejor la actualización de siempre que una ruta rota. |
| `install` | función | Al arrancar: en la carpeta de datos de la app. |

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md)

## Lo que garantizan sus pruebas

1 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Gemini y qwen no abren una consola aparte para actualizarse
