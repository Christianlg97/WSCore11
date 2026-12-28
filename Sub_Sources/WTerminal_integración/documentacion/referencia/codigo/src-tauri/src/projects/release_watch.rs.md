# `src-tauri/src/projects/release_watch.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/projects/release_watch.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Versiones nuevas de los proyectos que sigues (21-12). Recorre `Proyectos/_releases` sin red (`watched_releases`) y pregunta a GitHub por la última release de cada uno (`check_releases`, como mucho 20, y se para si se acaba la cuota). Empareja los adjuntos nuevos con lo ya descargado por la forma del nombre sin números (`version_shape`, `matching_assets`). En los clones mira con `git ls-remote` si la rama remota tiene un commit que no está en el disco (`check_clones`), sin fetch ni pull. Solo avisa: la descarga la hace `projects_updates_download` con lo que encontró.

**Lo que dice el propio archivo:**

> Avisos de versiones nuevas de los proyectos de GitHub que el usuario sigue
> (21-12, Romen: «quiero que descargue las releases, ejemplo, que la terminal
> me avisase de actualizaciones de otros proyectos y releases de github» y
> «No quiero que haga las releases, eso lo hago yo»).
>
> Solo lee y avisa; publicar sigue siendo cosa del usuario. Dos fuentes:
>
> - **Releases descargadas** (`Proyectos/_releases/dueño/repo/etiqueta`): se
>   pregunta a GitHub por la última release. Si es otra, se ofrece bajar
>   los mismos adjuntos que ya había, en su versión nueva (el mismo nombre
>   con los números cambiados).
> - **Repositorios clonados**: `git ls-remote` (solo lectura, no toca el
>   repositorio) dice qué commit tiene la rama remota. Si ese commit no está
>   en el disco, hay commits nuevos y se ofrece el `git pull` de siempre.

*Rust · 482 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `ReleaseUpdate` | estructura | Una release descargada con versión nueva publicada. |
| `CloneUpdate` | estructura | Un repositorio clonado con commits nuevos en su rama remota. |
| `ProjectUpdates` | estructura | — |
| `safe_tag_folder` | función | El nombre de carpeta de una etiqueta, igual que al descargarla (`releases_folder_for`): un tag con «/» o espacios no puede ser carpeta. |
| `Watched` | estructura | Lo descargado de un repositorio: sus carpetas de etiqueta y, de la más reciente, los archivos (sin la carpeta `extraido`). |
| `watched_releases` | función | Recorre `Proyectos/_releases`. No consulta la red. |
| `version_shape` | función | La forma de un nombre de adjunto sin sus números: `tool-1.2.3-x64.zip` y `tool-1.3.0-x64.zip` comparten forma (`tool-#-x#.zip`). |
| `matching_assets` | función | Los adjuntos de `release` que corresponden a lo descargado: por cada archivo, el único adjunto con su misma forma. |
| `is_newer` | función | ¿La release publicada es otra que las del disco? Las prereleases no cuentan: `releases/latest` ya las excluye, pero se comprueba igual. |
| `check_releases` | función | Pregunta a GitHub por cada release vigilada. Se para en el primer error de cuota: el resto de la app necesita sus consultas. |
| `split_upstream` | función | `origin/main` → (`origin`, `main`). |
| `ls_remote_sha` | función | El commit de la primera línea de `git ls-remote`. |
| `check_clones` | función | Los clones con commits nuevos, de seis en seis para no lanzar treinta procesos de git a la vez. |
| `summarize` | función | Junta las dos fuentes en lo que recibe la interfaz. |

## Relaciones

**Usa:** [`src-tauri/src/config/install_dir.rs`](../config/install_dir.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md)

## Lo que garantizan sus pruebas

6 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La forma quita los numeros y conserva lo demas
- Se emparejan los mismos adjuntos en su version nueva
- Solo es nueva si su etiqueta no esta en el disco
- Se leen las carpetas de releases sin red
- Git se lee sin tocar el repositorio
- La firma junta releases y clones
