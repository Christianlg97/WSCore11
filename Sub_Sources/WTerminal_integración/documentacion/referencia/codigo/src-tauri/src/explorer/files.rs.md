# `src-tauri/src/explorer/files.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/explorer/files.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Listado y operaciones de archivo con validación.

**Lo que dice el propio archivo:**

> Listado y manipulación de archivos/carpetas para el explorador lateral.
>
> Port de `electron/main/fileExplorer.js`.
>
> Reglas que este módulo garantiza, y de las que depende quien lo llama:
>   - un nombre nuevo es SOLO un nombre: sin separadores, sin `..`, sin
>     unidades ni caracteres de control, y el resultado debe quedar dentro de
>     la carpeta mostrada (se comprueba resolviendo la ruta, no confiando en
>     la cadena),
>   - nunca se sobrescribe algo existente,
>   - el listado no sigue enlaces simbólicos al decidir qué es carpeta, para
>     que un enlace no lleve el árbol fuera de donde el usuario cree estar.

*Rust · 1038 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `is_windows_style_path` | función | — |
| `is_safe_entry_name` | función | — |
| `resolve_child_path` | función | Une carpeta + nombre comprobando que el resultado sigue siendo un hijo DIRECTO de la carpeta. Devuelve `None` si no lo es. |
| `parent_directory` | función | — |
| `EntryKind` | enumeración | — |
| `Entry` | estructura | — |
| `Listing` | estructura | — |
| `list_directory` | función | Lista una carpeta: primero directorios, después archivos, y ambos por nombre. No falla si la carpeta desaparece o no es legible: devuelve el error para que la interfaz lo muestre en su sitio. |
| `FsResult` | estructura | — |
| `create_entry` | función | — |
| `rename_entry` | función | Renombra dentro de la MISMA carpeta: origen y destino se resuelven como hijos directos de `directory`, así que un nombre nuevo no puede mover nada a otro sitio ni salirse por `..`. |
| `available_copy_name` | función | Nombre libre dentro de `directory` a partir de uno que ya está ocupado: `notas.md` -> `notas (copia).md` -> `notas (copia 2).md`. Se para a las 100 pruebas para no quedarse dando vueltas si algo va mal en el sistema. |
| `is_inside` | función | Copiar una carpeta dentro de sí misma (o de una descendiente) es un bucle infinito garantizado; mover a esos mismos sitios deja el árbol huérfano. |
| `paste_entry` | función | Pega en `directory` lo que hay en `source_path`. `move_it` decide si es cortar (renombrar) o copiar; al copiar sobre un nombre ocupado se busca uno libre en vez de sobrescribir, que nunca es lo que se espera de un pegado. |
| `FolderSize` | estructura | Lo que ocupa una carpeta y cuántos archivos tiene. |
| `folder_size` | función | Suma lo que ocupa una carpeta. No sigue enlaces ni uniones: apuntan a otra parte del disco, se contarían dos veces y una unión puede formar un ciclo. Lo que no se puede leer se salta en silencio, como hace el Explorador. |

## Relaciones

**Lo usan:** [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md)

## Lo que garantizan sus pruebas

36 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El tamano suma los archivos de todas las subcarpetas
- El tamano se corta al agotar el tiempo
- El tamano no sigue enlaces
- Un nombre no puede ser una ruta
- Se rechazan los caracteres que windows no admite
- Los nombres reservados de windows se rechazan en todas partes
- Un nombre con caracteres de control se rechaza
- Un nombre vacio o demasiado largo se rechaza
- Un hijo se resuelve dentro de su carpeta
- Un nombre con salto de carpeta no resuelve
- La carpeta padre se calcula segun el estilo de ruta
- La raiz no tiene padre
- Un listado fallido conserva la carpeta padre
- Un listado fallido en la raiz no inventa padre
- Se detecta cuando una carpeta esta dentro de otra
- Se listan primero las carpetas y luego los archivos
- Una carpeta que no existe devuelve el error en vez de fallar
- Un archivo no es una carpeta
- Los archivos ocultos se marcan pero se listan
- El tamano y la fecha llegan al frontend
- Se crea un archivo y una carpeta
- Crear nunca pisa lo que ya esta
- Crear con un nombre invalido no toca el disco
- Se renombra dentro de la misma carpeta
- No se puede renombrar algo de otra carpeta
- Renombrar no pisa otro archivo
- Cambiar solo las mayusculas es un renombrado valido
- Se copia un archivo a otra carpeta
- Se mueve un archivo y desaparece del origen
- Copiar sobre un nombre ocupado busca uno libre
- Mover sobre un nombre ocupado se rechaza
- No se pega una carpeta dentro de si misma
- Se copia una carpeta entera
- Pegar algo que ya no existe lo dice
- El nombre de copia conserva la extension
- Un archivo oculto no pierde su nombre al copiarse
