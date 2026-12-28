# `src-tauri/src/packages/command_not_found.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/packages/command_not_found.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Sugiere herramienta al fallar un comando.

**Lo que dice el propio archivo:**

> Detecta, a partir de lo que la shell activa escribe en la terminal, cuándo
> el usuario tecleó un comando de una herramienta conocida que no está
> instalada, para poder sugerir instalarla ahí mismo (reutilizando el catálogo
> de acciones de instalación) en vez de solo mostrar el error nativo de
> "comando no encontrado" de cada shell.
>
> Port de `electron/main/commandNotFound.js`.

*Rust · 403 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `detect_missing_command` | función | El nombre de la herramienta que falta, o `None` si el fragmento de salida no contiene ninguno de los patrones conocidos de "no encontrado". |
| `ToolSuggestion` | estructura | — |
| `SuggestionContext` | estructura | Contexto de la pestaña donde falló el comando: decide si la instalación tiene que ocurrir en el host o dentro de una distro WSL. |
| `resolve_tool_suggestion` | función | Resuelve el nombre de herramienta detectado a una sugerencia concreta para el SO actual, o `None` si no es una herramienta reconocida. Lo que no está en [`KNOWN_TOOLS`] se busca en el catálogo de instalación. |

## Relaciones

**Usa:** [`src-tauri/src/packages/actions.rs`](actions.rs.md), [`src-tauri/src/scripts/runners.rs`](../scripts/runners.rs.md)

**Lo usan:** [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/scripts/runners/tests.rs`](../scripts/runners/tests.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)

## Lo que garantizan sus pruebas

14 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Lo que ejecuta archivos se instala igual en las dos tablas
- Se reconoce el error de cmd en los dos idiomas
- Cmd entrecomilla con dobles y tambien se reconoce
- Se reconoce el error de powershell
- Se reconocen los errores de las shells unix
- Una salida normal no dispara nada
- Se queda con la primera palabra y sin extension
- Una herramienta desconocida no da sugerencia
- Cada plataforma propone su propia accion
- Una herramienta sin instalacion se reconoce pero no propone nada
- Lo que no esta en la lista sale del catalogo
- Dentro de wsl la instalacion va a la distro
- En wsl lo que no instala la distro cae al host
- El nombre de la distro se reduce a un id seguro
