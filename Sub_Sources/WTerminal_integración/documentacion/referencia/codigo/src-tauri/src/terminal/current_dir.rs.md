# `src-tauri/src/terminal/current_dir.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/current_dir.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Extrae cwd de OSC 7 y prompts de respaldo.

**Lo que dice el propio archivo:**

> Extrae el directorio actual a partir del último prompt visible.
>
> Port de `electron/main/currentDir.js`.
>
> No existe una API portable para consultar el cwd de un proceso hijo (en
> especial con ConPTY), así que se reconocen los prompts por defecto de las
> shells que la aplicación crea. Si el usuario personaliza el prompt se
> conserva el último cwd válido y la UI ofrece acciones sobre la ruta detectada.

*Rust · 680 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `is_windows_host_path` | función | — |
| `join_host_path` | función | Une dos tramos respetando la convención de la raíz: barras invertidas si es una ruta de Windows, normales en cualquier otro caso. |
| `strip_ansi` | función | — |
| `wsl_path_to_windows` | función | `/mnt/c/proyecto` -> `C:\proyecto`. |
| `msys_path_to_windows` | función | `/c/proyecto` (Git Bash) -> `C:\proyecto`. |
| `wine_path_to_posix` | función | Wine monta la raíz del sistema anfitrión en `Z:` y su propio prefijo (con el registro y el `C:\windows` falsos) en `C:`. Solo `Z:` corresponde a rutas reales del host: cualquier otra unidad no existe fuera de Wine y no sirve como cwd. |
| `map_remote_path` | función | Traduce la ruta que imprime el prompt a una ruta del sistema anfitrión. |
| `detect_current_directory` | función | El directorio actual, o `fallback` si el prompt no se reconoce. |

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md)

**Lo usan:** [`src-tauri/src/environments/agent_chat.rs`](../environments/agent_chat.rs.md), [`src-tauri/src/platform/system_info.rs`](../platform/system_info.rs.md), [`src-tauri/src/terminal/tabs.rs`](tabs.rs.md)

## Lo que garantizan sus pruebas

26 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Se reconoce el prompt de cmd
- Se reconoce el prompt de cmd elevado con gsudo
- Se reconoce el prompt de powershell
- Manda el ultimo prompt no el primero
- Los colores del prompt no estorban
- Un prompt irreconocible conserva el ultimo valido
- Git bash traduce su ruta a windows
- Reconoce el prompt con corchetes de fish o starship
- Osc 7 detecta el cwd aunque el prompt no contenga la ruta
- Osc 7 usa la notificacion mas reciente y acepta el terminador st
- Reconoce el prompt de starship en dos lineas y omite la rama
- Reconoce starship sin metadatos de git
- Starship conserva los espacios de la ruta y descarta la rama
- Starship windows conserva los espacios bajo wine
- Starship windows conserva los espacios en windows nativo
- El prompt linux resuelve la virgulilla sin metadatos extra
- Wsl traduce mnt a una unidad de windows
- Wsl usa el recurso de red para sus rutas internas
- Sin distro una ruta interna de wsl no se traduce
- La virgulilla se resuelve con el home del host
- Docker traduce solo lo que cuelga de la carpeta montada
- En wine solo la unidad z es una ruta real
- Un prompt de wine fuera de z conserva el anterior
- Las rutas con puntos se normalizan
- Una salida larga con multibyte no entra en panico
- La raiz de una unidad se reconoce
