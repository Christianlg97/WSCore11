# `src-tauri/src/config/install_dir.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/install_dir.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Determina ubicación instalada y portable.

**Lo que dice el propio archivo:**

> Dónde está instalada ESTA copia de la aplicación.
>
> Módulo nuevo: hasta ahora la app no necesitaba saberlo. Hace falta para su
> propia actualización — una release del repositorio de la app no es un
> proyecto que descargar a Documentos, es la versión nueva de lo que está
> corriendo, y tiene que aterrizar donde ya está instalada.
>
> La respuesta sale de `current_exe()` y no de una ruta escrita en el código.
> Escribir `C:\WSCore\Components\Terminal` daría lo correcto solo mientras la
> app estuviera exactamente ahí: una copia arrancada desde Descargas para
> probarla se actualizaría encima de la instalada, que es justo la duplicidad
> que se quiere evitar. Preguntando al sistema, cada copia se actualiza sobre
> sí misma, esté donde esté.

*Rust · 127 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `STAGING_DIR` | constante | Subcarpeta donde se prepara una actualización antes de aplicarla. El punto inicial la deja fuera de la vista en el explorador de archivos y de los listados normales. |
| `current` | función | La carpeta donde vive el ejecutable que está corriendo. |
| `appimage_path` | función | La ruta del `.AppImage` que está corriendo, si la app se distribuyó así. |
| `is_development_build` | función | `true` si esto es una compilación de desarrollo, no una copia instalada. |
| `staging` | función | Dónde dejar la actualización descargada, o `None` si esta copia no se puede actualizar sola. |
| `is_self_repository` | función | Si un repositorio es el de esta misma aplicación. Se compara sin distinguir mayúsculas porque GitHub tampoco las distingue. |

## Relaciones

**Usa:** [`src-tauri/src/projects/github.rs`](../projects/github.rs.md)

**Lo usan:** [`src-tauri/src/platform/path_integration.rs`](../platform/path_integration.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/projects/release_watch.rs`](../projects/release_watch.rs.md), [`src-tauri/src/updater/commands.rs`](../updater/commands.rs.md), [`src-tauri/src/updater/self_update.rs`](../updater/self_update.rs.md)

## Lo que garantizan sus pruebas

4 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Una build de cargo se reconoce y no se actualiza sobre si misma
- El catalogo declara el repositorio para actualizaciones
- El repositorio propio se reconoce sin distinguir mayusculas
- La carpeta de la app es la del ejecutable que esta corriendo
