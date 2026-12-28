# `src-tauri/src/scripts/scan.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/scripts/scan.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Descubrimiento de scripts desde carpetas permitidas.

**Lo que dice el propio archivo:**

> Búsqueda de scripts en una carpeta.
>
> Port de la parte de `electron/main/scriptLauncher.js` que recorre el disco:
> `readShebang`, `walkScripts`, `listScripts` y `listAllScripts`.
>
> Dos ámbitos con reglas distintas:
>   - **Biblioteca**: una carpeta que el usuario eligió a propósito. Se
>     recorre entera hasta la profundidad pedida y no se descarta nada.
>   - **Aquí**: el directorio de trabajo de la pestaña, que puede ser
>     cualquier proyecto. Ahí se esquivan los árboles de dependencias, se
>     exige que un script de runtime parezca ejecutable de verdad, y el
>     recorrido tiene topes de tiempo, de carpetas y de resultados.

*Rust · 1020 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MAX_HERE_SCRIPTS` | constante | — |
| `DEFAULT_HERE_DEPTH` | constante | — |
| `MIN_HERE_DEPTH` | constante | — |
| `MAX_HERE_DEPTH` | constante | — |
| `nsudo_available` | función | — |
| `normalize_here_depth` | función | — |
| `ScriptEntry` | estructura | — |
| `StopReason` | enumeración | — |
| `ScanInfo` | estructura | — |
| `ScanResult` | estructura | — |
| `Scope` | enumeración | — |
| `ScanOptions` | estructura | — |
| `list_scripts` | función | Lista los scripts reconocibles de una carpeta. |
| `describe_path` | función | Describe UN archivo suelto, sin escanear su carpeta. |
| `list_all_scripts` | función | Enumera exclusivamente la carpeta de Biblioteca elegida por el usuario. Las utilidades no se importan ni se etiquetan como contenido de fábrica: cada persona construye su biblioteca desde una carpeta que haya elegido. |

## Relaciones

**Usa:** [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md)

**Lo usan:** [`src-tauri/src/scripts/runners/tests.rs`](runners/tests.rs.md)

## Lo que garantizan sus pruebas

24 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Se reconocen los scripts por extension
- Un archivo sin extension depende de su shebang
- El shebang manda sobre el interprete por defecto de la extension
- Una palabra del shebang no coincide a medias
- El shebang de python admite su numero de version
- Se baja por las subcarpetas hasta la profundidad pedida
- Los recursos solo salen si se piden
- Aqui esquiva los arboles de dependencias
- En aqui un js suelto no se ofrece pero uno de scripts si
- En aqui un js con shebang si se ofrece
- En aqui manda lo declarado en package json
- En aqui las fuentes de un proyecto no se ofrecen y sus herramientas si
- En aqui las otras shells las maquinas y las del usuario salen siempre
- Solo sale lo de las casillas marcadas
- Un archivo sin extension es de la casilla de su interprete
- Un archivo suelto se describe como en el escaneo
- La biblioteca no aplica las exclusiones de aqui
- La biblioteca total solo enumera la carpeta elegida
- La profundidad de aqui se recorta al rango valido
- Una carpeta que no existe no da error
- El escaneo informa de lo que ha recorrido
- Una peticion antigua se cancela antes de devolver resultados
- Un script sensible conocido llega con su aviso
- Los archivos ocultos no se toman por extension
