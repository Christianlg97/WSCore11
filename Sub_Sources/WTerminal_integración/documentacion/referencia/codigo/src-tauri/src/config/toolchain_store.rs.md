# `src-tauri/src/config/toolchain_store.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/toolchain_store.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Carpeta propia (`%LOCALAPPDATA%\WTerminal\entornos`) por categorías (`Category`: cachés, descargas del panel, modelos de IA, herramientas nuevas, historial de los REPL; `Categories::from_preferences`): variables estándar inyectadas solo en procesos de WTerminal (`overrides_for`), carpetas `bin` de las herramientas nuevas delante del PATH de WTerminal (`extra_path_dirs` → `process::set_extra_path`, que aplican `child_environment`, `hidden_command` y `path_env::which`), `OLLAMA_MODELS` solo si no había modelos, tamaños y vaciado (solo la categoría de cachés); las ubicaciones de siempre de las categorías apagadas se miden con `cached_system_size` y se reutilizan 10 min, las propias se miden siempre. Además mide y explica cada ubicación: `app_locations` (ajustes, scripts, plugins, registros, caché de detección, datos del WebView, temporales de sesión, proyectos, runtime del portable, perfil de Clink) y `external_locations` (Cargo, rustup, Go, Bun, Ollama, cachés de npm/pip/pnpm/Yarn/uv/Deno, WinGet, Docker, Chocolatey, Scoop y el disco de cada distro WSL leído de `HKCU\…\Lxss`). Cada una lleva `LocationInfo` (para qué sirve, si se puede borrar y `Safety`: `safe`/`regenerates`/`caution`/`keep`), que Ajustes enseña en una tarjeta al pasar el ratón.

**Lo que dice el propio archivo:**

> Carpeta propia (`entornos`) para lo que descargan y crean desde WTerminal
> los lenguajes, gestores de paquetes, herramientas y REPL, y vista del
> espacio que ocupan. Va por categorías, cada una con su interruptor:
>
> | Categoría | Subcarpeta | Qué reubica | De fábrica |
> |---|---|---|---|
> | Cachés | `cache/` | npm, Yarn, Bun, Deno, pip, uv, Go, NuGet, Coursier, Composer, pub | activa |
> | Descargas del panel | `descargas/` | Los archivos que bajan las acciones del panel (ADB…) | activa |
> | Modelos de IA | `ia/` | `HF_HOME`; `OLLAMA_MODELS` solo si aún no hay modelos de Ollama | activa |
> | Herramientas nuevas | `herramientas/` | `npm -g`, `cargo install`, `go install`, `pip --user`, con su `bin` en el PATH | activa |
> | Historial de los REPL | `historial/` | Node, Python 3.13+, SQLite y psql | activa |
> | Toolchains completas | `toolchains/` | rustup, cargo, GOPATH, Gradle, .NET, Android; solo si aún no estaban instaladas | activa |
> | Programas | `programas/<id>` | `--location` de WinGet en las acciones «Instalar»; Chocolatey (con sus paquetes) y sus herramientas sueltas también | activa |
> | Proyectos de GitHub | `proyectos/` | La carpeta donde se clonan los proyectos | apagada |
>
> Cada herramienta ya permite elegir su carpeta con una variable de entorno
> estándar. WTerminal la inyecta solo en los procesos que lanza (terminales
> y sondas de detección): no toca las variables del sistema, no pisa las que
> el usuario ya haya definido y nunca mueve nada ya instalado: lo que ya
> estaba sigue donde estaba y se sigue detectando, y una toolchain ya
> instalada no se reubica. Las carpetas `bin` nuevas van en el PATH de
> WTerminal y, con la integración con el PATH, también en el del usuario
> junto a las variables que necesitan (`BIN_REQUIRES`). Los proyectos de
> GitHub siguen de fábrica en Documentos. Los navegadores de Playwright o los
> entornos de Poetry no se reubican nunca.
>
> Ajustes enseña además cada carpeta que usa WTerminal (ajustes, registros,
> datos de la interfaz, temporales…) y las ubicaciones habituales de otras
> herramientas, cada una con una explicación ([`LocationInfo`]): para qué
> sirve, si se puede borrar y qué pasa si se borra.

*Rust · 3230 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `toolchain_store_clear_caches` | `—` | `clearToolchainCaches` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | Vacía las cachés propias y devuelve los bytes liberados. |
| `toolchain_store_external_sizes` | `refresh: Option<bool>` | `getToolchainExternalSizes` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | Espacio de las ubicaciones conocidas fuera de la carpeta propia. |
| `toolchain_store_status` | `—` | `getToolchainStore` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md), [`src/components/StorePanel.svelte`](../../../src/components/StorePanel.svelte.md) | Estado y espacio de la carpeta propia. |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Safety` | enumeración | Si una carpeta se puede borrar a mano y qué pasa entonces. |
| `LocationInfo` | estructura | La explicación que Ajustes enseña al pasar el ratón por una ubicación. |
| `Category` | enumeración | Las categorías de la carpeta propia, cada una con su interruptor. |
| `Category::id` | función | El identificador que ve el frontend (el mismo que da serde). |
| `Category::from_id` | función | — |
| `Categories` | estructura | Qué categorías están activas (además del interruptor general). |
| `Categories::from_preferences` | función | — |
| `Categories::includes` | función | — |
| `sync_layout` | función | Lee la carpeta de cada categoría y las entradas apagadas de las preferencias, y las traídas del diario de `store_adopt`. Se llama antes de calcular variables, carpetas `bin` o el estado. |
| `parse_category_dirs` | función | `categoría=carpeta`, una por línea (`caches=E:\cachés`). Las líneas con una categoría desconocida o una carpeta relativa se ignoran. |
| `CLINK_PROFILE_ENTRY` | constante | Id del perfil de Clink propio de WTerminal en «Traer lo ya instalado». |
| `clink_profile_in_store` | función | Dónde va el perfil de Clink de WTerminal con la categoría de plugins activa: `<plugins>\clink` si aún no existía el de siempre (`default_dir`) o si se trajo con «Traer lo ya instalado». `None` = el de siempre. |
| `STORE_MARKER` | constante | Archivo que deja WTerminal en la raíz de la carpeta propia: explica qué es y marca la carpeta como suya. El desinstalador solo ofrece borrar una carpeta propia elegida a mano si lo lleva (`platform::first_run`). |
| `adopted` | función | La entrada se trajo a la carpeta propia con «Traer lo ya instalado». |
| `entry_disabled` | función | La entrada está apagada a mano en Ajustes, aunque su categoría siga activa. |
| `category_base` | función | La carpeta de una categoría: la que eligió el usuario para ella o `<raíz>\<subcarpeta>`. |
| `default_root` | función | Raíz por defecto: `%LOCALAPPDATA%\WTerminal\entornos` en Windows (datos locales del usuario; `ProgramData` es compartido entre cuentas y permitiría a otra plantar paquetes en estas cachés). En E2E vive dentro del perfil aislado de la prueba para no escribir en el perfil real. |
| `centralized_projects_dir` | función | `<carpeta propia>\proyectos` si «Proyectos de GitHub» está activa: la carpeta de Proyectos de fábrica cuando el usuario no eligió otra (`projects::github::projects_folder`). `None` si la categoría o su elemento están apagados: los clones vuelven a su sitio de siempre, como dice la vista de la carpeta propia. |
| `effective_root` | función | Raíz efectiva según las preferencias: `None` si está desactivada. |
| `resolved` | función | La ruta con sus enlaces, uniones y nombres cortos (`ADMINI~1`) resueltos, para comparar carpetas que quizá aún no existen: se resuelve la parte que ya existe y se le añade el resto tal cual. Sin el prefijo `\\?\` que pone Windows. Si no existe nada de la ruta, la devuelve igual. |
| `paths_overlap` | función | Una de las dos rutas es la otra o está dentro de ella, con enlaces, uniones y nombres cortos resueltos y, en Windows, sin mayúsculas. `store_adopt` la usa para no borrar un original que es (o contiene) su propia copia. |
| `published_bin_dirs` | función | Carpetas `bin` de las herramientas nuevas con las preferencias guardadas: las mismas que van delante en el PATH de WTerminal. La integración con el PATH las pone también en el del usuario (`path_integration::sync_tool_bins`). |
| `refresh_bin_dirs` | función | Vuelve a calcular solo las carpetas `bin` que van delante del PATH de lo que lanza la app, sin tocar variables ni crear carpetas. 21-12, repetición de la instalación real: `pip --user` crea `Python312\Scripts` con lo primero que instala; si eso pasa con la app ya abierta, la carpeta no entraba en el PATH hasta reiniciarla y cada instalación de pip avisaba «… is installed in '…\Scripts' which is not on PATH». Se llama tras instalar o quitar algo desde el panel. |
| `published_variables` | función | Variables que la integración con el PATH publica junto a esas carpetas `bin`, para que sus programas funcionen también fuera de WTerminal (`BIN_REQUIRES`). Nunca incluye una variable que ya definió el usuario. |
| `AdoptableEntry` | estructura | Lo que «Traer lo ya instalado» (`store_adopt`) puede traer por variable: cada entrada con su ubicación de siempre y su sitio en la carpeta propia. Fuera quedan las descargas (temporales), los programas (van con una unión, aparte), los proyectos (tienen su propia carpeta en Ajustes) y lo que comparte carpeta con otras cosas ([`adoptable`]). |
| `AdoptConflict` | enumeración | Lo que impide traer una entrada: copiar y luego confirmar (que borra el original) perdería datos. |
| `AdoptConflict::reason` | función | El motivo que ve el usuario, como los demás de `store_adopt`. |
| `adoptable_entries` | función | — |
| `entry_category` | función | La categoría de una entrada por su id. |
| `refresh_environment` | función | Recalcula las variables con las preferencias guardadas y las publica para todo lo que lance la app. Se llama al arrancar y cada vez que se guardan los Ajustes: afecta a las terminales que se abran a partir de entonces. |
| `directory_size` | función | Tamaño de una carpeta sin seguir enlaces ni uniones (evita bucles y contar dos veces lo que apunta fuera). |
| `StoreCache` | estructura | — |
| `ExternalLocation` | estructura | — |
| `StoreStatus` | estructura | — |
| `status` | función | Estado y tamaño de las cachés propias. Solo mide carpetas de WTerminal (o las que el usuario haya definido para esas variables): responde en cuanto se abre Ajustes. Las ubicaciones externas van aparte, en [`external_sizes`], porque `~/.rustup` o WinGet tardan decenas de segundos. |
| `external_sizes` | función | Tamaño de las ubicaciones conocidas fuera de la carpeta propia (solo lectura). `refresh` fuerza una medición nueva. |
| `clear_caches` | función | Vacía las cachés propias ([`clearable_caches`]): nunca una carpeta que defina el usuario ni nada fuera de la carpeta de la categoría de cachés. Devuelve los bytes liberados. |
| `clearable_cache_paths` | función | Las carpetas de caché que se pueden vaciar ahora (las de «Vaciar cachés»), para la limpieza de lo regenerable (`regenerable`, 24-11). |
| `clearable_category_dir` | función | La carpeta de una categoría si se puede vaciar sin riesgo: no es la raíz de un disco, no contiene la carpeta personal y no se cruza con la de otra categoría (24-11, para las descargas del panel). |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`toolchainStoreAiModels`, `toolchainStoreCategoryDirs`, `toolchainStoreConfig`, `toolchainStoreDir`, `toolchainStoreDownloads`, `toolchainStoreEnabled`, `toolchainStorePlugins`, `toolchainStorePrograms`, `toolchainStoreProjects`, `toolchainStoreReplHistory`, `toolchainStoreToolchains`, `toolchainStoreTools`

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](i18n.rs.md), [`src-tauri/src/config/identity.rs`](identity.rs.md), [`src-tauri/src/config/paths.rs`](paths.rs.md), [`src-tauri/src/config/preferences.rs`](preferences.rs.md), [`src-tauri/src/config/store_adopt.rs`](store_adopt.rs.md), [`src-tauri/src/environments/ai.rs`](../environments/ai.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/packages/program_paths.rs`](../packages/program_paths.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/config/preferences.rs`](preferences.rs.md), [`src-tauri/src/config/regenerable.rs`](regenerable.rs.md), [`src-tauri/src/config/settings.rs`](settings.rs.md), [`src-tauri/src/config/store_adopt.rs`](store_adopt.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/platform/first_run.rs`](../platform/first_run.rs.md), [`src-tauri/src/platform/path_integration.rs`](../platform/path_integration.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md)

## Lo que garantizan sus pruebas

23 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Las ubicaciones de siempre se miden una vez y las propias siempre
- Cada casilla de la carpeta propia es la de su categoria
- Las toolchains solo se reubican si no estaban ya instaladas
- De fabrica se centraliza todo y las herramientas llevan su bin
- Los modelos de ollama que ya tienes no se dejan de ver
- Las herramientas nuevas van a su carpeta y su bin al path
- La integracion publica pythonuserbase solo si su bin existe
- Lean encuentra sus versiones fuera de wterminal
- La variable publicada por wterminal no cuenta como del usuario
- Sin centralizar se mide la ubicacion de siempre de cada herramienta
- Vaciar caches solo cuenta la categoria de caches
- Cada categoria sale una sola vez y seguida
- El elemento de proyectos se apaga por su id
- Cargo install y pip user en linux no se traen y ningun origen se repite
- No se trae lo que pisa su destino la carpeta propia u otro origen
- Las rutas se comparan por carpetas completas y sin mayusculas en windows
- La marca solo va en una raiz que crea wterminal o en la de fabrica
- Vaciar caches usa la carpeta de la categoria y no pisa otras
- La carpeta de cada categoria solo acepta categorias conocidas y rutas absolutas
- Desactivado no inyecta nada
- Cada ubicacion explica para que sirve y si se puede borrar
- Las rutas se ensenan como las escribiria el usuario
- El tamano de unos archivos concretos no cuenta el resto de la carpeta

## Textos traducidos

Usa 97 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`store.category.aiModels.deletion` · `store.category.aiModels.purpose` · `store.category.config.deletion` · `store.category.config.purpose` · `store.category.downloads.deletion` · `store.category.downloads.purpose` · `store.category.ollama.deletion` · `store.category.ollama.purpose` · `store.category.ownCache.deletion` · `store.category.ownCache.purpose` · `store.category.plugins.deletion` · `store.category.plugins.purpose` · `store.category.programs.deletion` · `store.category.programs.purpose` · `store.category.projects.deletion` · `store.category.projects.purpose` · `store.category.replHistory.deletion` · `store.category.replHistory.purpose` · `store.category.toolchains.deletion` · `store.category.toolchains.purpose` · `store.category.tools.deletion` · `store.category.tools.purpose` · `store.category.userCache.deletion` · `store.category.userCache.purpose` · `store.entry.android-user` · `store.entry.downloads` · `store.entry.ipython` · `store.entry.jupyter` · `store.entry.npm-global` · `store.entry.ollama` · `store.entry.projects` · `store.entry.pub` · `store.entry.starship-cache` · `store.entry.winget-programs` · `store.ext.goBuildWhat` · `store.ext.nugetWhat` · `store.ext.regenerates.deletion` · `store.ext.regenerates.purpose` · `store.loc.app-agent-chats.deletion` · `store.loc.app-agent-chats.name` · `store.loc.app-agent-chats.purpose` · `store.loc.app-clink.deletion` · `store.loc.app-clink.name` · `store.loc.app-clink.purpose` · `store.loc.app-detection-cache.deletion` · `store.loc.app-detection-cache.name` · `store.loc.app-detection-cache.purpose` · `store.loc.app-logs.deletion` · `store.loc.app-logs.name` · `store.loc.app-logs.purpose` · `store.loc.app-plugins.deletion` · `store.loc.app-plugins.purpose` · `store.loc.app-projects.deletion` · `store.loc.app-projects.name` · `store.loc.app-projects.purpose` · `store.loc.app-runtime.deletion` · `store.loc.app-runtime.name` · `store.loc.app-runtime.purpose` · `store.loc.app-scripts.deletion` · `store.loc.app-scripts.name` · `store.loc.app-scripts.purpose` · `store.loc.app-session.deletion` · `store.loc.app-session.name` · `store.loc.app-session.purpose` · `store.loc.app-settings.deletion` · `store.loc.app-settings.name` · `store.loc.app-settings.purpose` · `store.loc.app-webview.deletion` · `store.loc.app-webview.name` · `store.loc.app-webview.purpose` · `store.loc.bun.deletion` · `store.loc.bun.purpose` · `store.loc.cargo.deletion` · `store.loc.cargo.purpose` · `store.loc.chocolatey.deletion` · `store.loc.chocolatey.purpose` · `store.loc.docker.deletion` · `store.loc.docker.purpose` · `store.loc.go.deletion` · `store.loc.go.purpose` · `store.loc.gradle.deletion` · `store.loc.gradle.purpose` · `store.loc.maven.deletion` · `store.loc.maven.purpose` · `store.loc.npm-global.deletion` · `store.loc.npm-global.purpose` · `store.loc.ollama.deletion` · `store.loc.ollama.name` · `store.loc.ollama.purpose` · `store.loc.rustup.deletion` · `store.loc.rustup.purpose` · `store.loc.scoop.deletion` · `store.loc.scoop.purpose` · `store.loc.winget.deletion` · `store.loc.winget.purpose` · `store.loc.wsl.deletion` · `store.loc.wsl.purpose`

</details>
