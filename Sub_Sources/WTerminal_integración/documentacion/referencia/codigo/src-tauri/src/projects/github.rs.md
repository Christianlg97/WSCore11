# `src-tauri/src/projects/github.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/projects/github.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Cliente HTTP, catálogos y metadatos GitHub.

**Lo que dice el propio archivo:**

> Integración pública con GitHub para el panel «Proyectos».
>
> Port de `electron/main/githubProjects.js`.
>
> No guarda tokens ni ejecuta descargas ocultas: valida perfiles/URLs, reduce
> la respuesta de la API a campos explícitos y construye un comando
> `git clone`/`git pull` que se escribe en una terminal visible.

*Rust · 2273 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `GITHUB_ORIGIN` | constante | — |
| `e2e_api_origin` | función | Origen de la API para el E2E: solo con `LTERMINAL_E2E_TESTING=1` y solo un servidor local (`http://127.0.0.1:<puerto>`), para probar Proyectos sin red. Cualquier otro valor se ignora y se usa api.github.com. |
| `Profile` | estructura | — |
| `sanitize_profile` | función | — |
| `Repository` | estructura | — |
| `sanitize_repository` | función | — |
| `repository_from_full_name` | función | Un repositorio del catálogo, del que solo se conoce el nombre hasta que la API responda. |
| `is_allowed_asset_url` | función | — |
| `archive_kind_for` | función | Extensiones que sabemos desempaquetar. El resto (un `.exe`, un `.AppImage`, un binario suelto) se descarga y se deja donde está: no hay nada que extraer. |
| `Asset` | estructura | — |
| `sanitize_asset` | función | — |
| `Release` | estructura | — |
| `sanitize_release` | función | — |
| `Catalog` | estructura | — |
| `normalize_catalog` | función | — |
| `default_catalog` | función | El catálogo de fábrica de ESTA plataforma. |
| `load_catalog` | función | `platform` decide qué bloque de `platformOverrides` se aplica. Se pasa explícitamente en vez de leer el sistema aquí para que las pruebas puedan comprobar las dos identidades sin simular el sistema operativo. |
| `merge_pins` | función | Junta el catálogo de fábrica con lo que el usuario haya anclado. |
| `LocalState` | estructura | — |
| `local_repository_state` | función | — |
| `projects_folder` | función | Dónde se clonan los proyectos: la carpeta que haya elegido el usuario; si no eligió ninguna, `<carpeta propia>\proyectos` con «Proyectos de GitHub» activa en Entornos y descargas, y si no, la de fábrica en Documentos. |
| `LocalRepository` | estructura | Un repositorio que YA está clonado en el disco. |
| `list_local_repositories` | función | Los repositorios clonados bajo la carpeta de proyectos, ordenados por lo más recientemente tocado. |
| `count_local_repositories` | función | — |
| `ImportedRepository` | estructura | — |
| `find_git_root` | función | La carpeta raíz del repositorio que contiene `start`: la primera que tenga `.git` (carpeta, o archivo en un worktree o submódulo). |
| `github_full_name_from_remote` | función | `owner/repo` de una URL de remoto de GitHub (https, ssh o `git@`). |
| `imported_repositories` | función | — |
| `imported_path` | función | La ruta importada de un repositorio, si existe todavía en el disco. |
| `ImportError` | enumeración | — |
| `import_repository` | función | Importa la carpeta (o su `.git`) como repositorio. Devuelve lo guardado. |
| `forget_imported_repository` | función | Quita un repositorio importado de la lista. No toca el disco. |
| `list_imported_repositories` | función | Los importados como `LocalRepository`, para mezclarlos con los clonados. |
| `detect_unknown_repository` | función | Repositorio git desconocido en la carpeta de una pestaña: ni clonado en la carpeta de proyectos, ni importado, ni descartado antes. Es lo que activa la sugerencia de importarlo. |
| `dismiss_repository_suggestion` | función | «Descartar»: la sugerencia no vuelve a salir para esa carpeta. |
| `GitPlan` | estructura | — |
| `build_git_command` | función | — |
| `build_git_sync_command` | función | Subir, traer o publicar en una copia local ya clonada: `git -C <copia>` y argumentos fijos, citados para la shell, para escribirlo en una pestaña visible (pueden pedir credenciales). `None` si esa shell no ve la carpeta de proyectos o el repositorio no está clonado. |
| `ExtractPlan` | estructura | Comando para desempaquetar lo descargado. Se escribe en la terminal visible como cualquier otra acción: el usuario ve qué se ejecuta sobre su disco. |
| `build_extract_command` | función | — |
| `RateLimit` | estructura | — |
| `parse_gh_api_include` | función | Parte la salida de `gh api --include`: línea de estado, cabeceras, línea en blanco y cuerpo JSON. |
| `ApiError` | estructura | — |
| `Lookup` | estructura | — |
| `GithubClient` | estructura | — |
| `off_async_runtime` | función | Un solo pool HTTP por proceso. `reqwest::Client` reutiliza conexiones y su resolvedor; recrearlo en Proyectos y Actualizador duplicaba sockets y DNS. `reqwest::blocking` no puede usarse desde un hilo del runtime asíncrono, y las órdenes de Tauri corren ahí: en debug entra en pánico («Cannot start a runtime from within a runtime»), la tarea muere sin responder y la interfaz se quedaba esperando (Release en Proyectos); en release no falla, pero tiene ese hilo ocupado mientras espera a la red. Dentro del runtime, el trabajo HTTP va a un hilo propio; fuera, se hace en el actual. |
| `shared_client` | función | — |
| `GithubClient::new` | función | — |
| `GithubClient::lookup` | función | — |
| `GithubClient::latest_release` | función | Última release publicada de un repositorio. GitHub responde 404 cuando el proyecto no ha publicado ninguna, que es lo normal en la mayoría: eso no es un error que haya que enseñar como tal. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`githubSessionMode`, `language`

## Relaciones

**Usa:** [`src-tauri/src/config/identity.rs`](../config/identity.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/config/settings.rs`](../config/settings.rs.md), [`src-tauri/src/config/toolchain_store.rs`](../config/toolchain_store.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/projects/gh_cli.rs`](gh_cli.rs.md), [`src-tauri/src/terminal/shell_paths.rs`](../terminal/shell_paths.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/config/install_dir.rs`](../config/install_dir.rs.md), [`src-tauri/src/config/toolchain_store.rs`](../config/toolchain_store.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/packages/ltools.rs`](../packages/ltools.rs.md), [`src-tauri/src/platform/first_run.rs`](../platform/first_run.rs.md), [`src-tauri/src/projects/commands.rs`](commands.rs.md), [`src-tauri/src/projects/gh_admin.rs`](gh_admin.rs.md), [`src-tauri/src/projects/gh_cli.rs`](gh_cli.rs.md), [`src-tauri/src/projects/git_local.rs`](git_local.rs.md), [`src-tauri/src/updater/commands.rs`](../updater/commands.rs.md), [`src-tauri/src/updater/language_sources.rs`](../updater/language_sources.rs.md)

## Lo que garantizan sus pruebas

43 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El http bloqueante no corre en un hilo del runtime
- El remoto de github da owner repo en todos sus formatos
- La raiz git se busca hacia arriba y acepta un archivo git
- La salida de gh api include da estado limite y cuerpo
- Solo el limite agotado pasa a la sesion de gh
- El origen de la api solo cambia en el e2e y hacia un servidor local
- Se listan los repositorios clonados recorriendo el disco
- La carpeta de releases de la propia app no cuenta como repositorio
- Una carpeta de proyectos que no existe no es un error
- Los clonados salen por lo tocado mas recientemente
- El catalogo de fabrica ancla el perfil del proyecto y conserva creditos
- Se aceptan los logins validos de github
- Se reconoce owner barra repo con o sin git
- Se acepta una url web de github
- Se rechaza todo lo que no sea github por https
- Del perfil solo pasan los campos esperados
- Un perfil con login invalido se descarta
- Del repositorio se derivan las urls en vez de confiar en las que llegan
- Solo se aceptan adjuntos de los hosts de github
- Un adjunto con ruta en el nombre se descarta
- Se reconoce el formato de cada adjunto
- Una release sin nombre usa su etiqueta
- Los adjuntos se recortan al tope
- El catalogo descarta lo que no es valido
- Cada plataforma puede anclar lo suyo
- Los anclados del usuario se suman a los de fabrica
- Un catalogo ilegible no deja la app sin marca
- Un repositorio sin clonar propone clone y uno clonado pull
- El comando de git depende de si ya esta clonado
- Subir y traer solo en una copia clonada y con todo citado
- Un contenedor no ve la carpeta de proyectos del host
- Se cuentan solo las carpetas con git dentro
- Cada shell desempaqueta con lo que tiene
- Lo que resuelve el propio sistema nunca pide instalar nada
- El tar zst avisa de que hace falta zstd
- Los formatos que no trae el sistema dicen que falta
- Para el rar se usa la herramienta que haya
- Unrar recibe el destino con separador final
- El zip en unix cae a lo que este instalado
- Un comprimido de un solo archivo no se trata como tar
- Un adjunto que no es un archivo comprimido no se extrae
- Dentro de wsl la ruta de extraccion se traduce
- Fuera del host no se comprueba el path del host
