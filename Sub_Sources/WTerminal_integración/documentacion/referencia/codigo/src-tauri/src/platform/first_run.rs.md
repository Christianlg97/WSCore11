# `src-tauri/src/platform/first_run.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/first_run.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Une el instalador modular con la app: aplica una vez por usuario lo elegido en la página de componentes (`first-run.json`: integración, ajustes y programas); en una copia sin instalar, lo que se contesta en la guía (`windows_choices_apply`), y hasta entonces nada se apunta en Windows (`decided`). También escribe para el desinstalador el informe `--wterminal-uninstall-report` (INI en UTF-16 con lo que ocupan los datos, cada apartado de la carpeta propia, si esta es de WTerminal y los programas que se pueden quitar). También desinstala uno (`--wterminal-uninstall-program`).

**Lo que dice el propio archivo:**

> Lo que conecta el instalador modular con la app (diseño del 23-10, punto 7).
>
> - **Primer arranque** ([`pending`]): la página de componentes del instalador
>   deja `first-run.json` junto al ejecutable (`hooks.nsh`) con lo elegido:
>   WTerminal en el PATH, el menú del Explorador con el protocolo
>   `wterminal://`, la terminal predeterminada, los ajustes de partida y los
>   programas que instalar. Cada usuario lo aplica una vez, en su primer
>   arranque; lo aplicado se apunta en sus datos (la carpeta del programa es
>   de solo lectura para él). Sin el archivo (instalación silenciosa o copia sin
>   instalar) lo pregunta la guía del primer arranque ([`choices`]) y hasta que
>   se contesta no se apunta nada en Windows ([`decided`]).
>   Desinstalar borra el archivo (`hooks.nsh`) y lo apuntado
>   ([`forget_applied`]).
> - **Desinstalar** ([`uninstall_report`]): el desinstalador pregunta cuánto
>   ocupan los datos de la app y cada apartado de la carpeta propia, si esta
>   es de WTerminal (la de fábrica o una con su marca y nada más) y qué
>   programas hay en ella, para ofrecer quitar cada cosa con su tamaño. Nunca
>   la raíz entera: solo las subcarpetas de lo que se recupera solo o desde
>   WTerminal ([`store_plan`]).

*Rust · 1395 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `windows_choices_apply` | `path: bool, explorer: bool, default_terminal: bool` | `windowsChoicesApply` | [`src/components/FirstSteps.svelte`](../../../src/components/FirstSteps.svelte.md) | Lo que se marcó en la guía del primer arranque. |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `UNINSTALL_REPORT_ARG` | constante | Argumento con el que el desinstalador pide el informe (`installer.nsi`). |
| `UNINSTALL_PROGRAM_ARG` | constante | Con el id de una acción de desinstalar detrás: la hace y sale (`hooks.nsh`). |
| `FIRST_RUN_FILE` | constante | Nombre del archivo que deja la página de componentes. |
| `FirstRun` | estructura | — |
| `has_installer_choice` | función | Si la página de componentes del instalador ya decidió lo de esta copia. |
| `decided` | función | Ya se dijo qué hacer con Windows: en el instalador o en la guía del primer arranque. Hasta entonces no se toca el PATH, los menús, la terminal predeterminada ni la configuración de otros programas. |
| `WindowsChoices` | estructura | Lo que ofrece marcado la guía de una copia sin instalar. |
| `choices` | función | `None` si ya está dicho. |
| `parse_first_run` | función | — |
| `FirstRunPlan` | estructura | Qué hay que cambiar de lo elegido: `Some(valor)` se aplica y `None` se deja como está. |
| `plan` | función | La primera vez (`reapply = false`) basta con lo que no es de fábrica: quitar del PATH o los menús del Explorador (los dos se activan solos si no se dice lo contrario; los menús, desde el 04-12). Si ya se había aplicado otro `first-run.json` (reinstalación con otras casillas), se aplica en los dos sentidos: marcar el PATH tiene que volver a añadirlo aunque la vez anterior se guardara «desactivado», y desmarcar el Explorador tiene que quitar los menús. |
| `forget_applied` | función | Desinstalar olvida lo aplicado (`platform::uninstall_cleanup`): la limpieza quita el PATH y los menús, y una reinstalación con las mismas casillas escribe un `first-run.json` idéntico, que con la marca vieja ya no se aplicaba. |
| `Pending` | estructura | Lo elegido en el instalador que este usuario todavía no tiene aplicado. |
| `pending` | función | Lee `first-run.json`. Nada si no está o si ya se aplicó. |
| `Pending::apply_settings` | función | Los ajustes, antes de que nadie los lea, y los programas, que la ventana instala uno a uno y a la vista (`commands::profile_pending`). |
| `Pending::apply_path` | función | El PATH, antes de la primera pestaña (y de lo de fábrica, para que «sin PATH» se respete). |
| `Pending::apply_integration` | función | Los menús y la terminal predeterminada. Queda apuntado como aplicado. |
| `STORE_SUBDIRS` | constante | La subcarpeta de cada categoría dentro de la raíz: la de `Category::dir` en `toolchain_store` (la prueba lo comprueba). El desinstalador solo borra estas, una a una y con los mismos nombres fijos en `hooks.nsh` (`WT_STORE_DIRS`), nunca la raíz entera: lo demás se queda. |
| `Measured` | estructura | Una carpeta de la página del desinstalador, con lo que ocupa. |
| `StorePlan` | estructura | Lo que el desinstalador puede hacer con lo que hay en la raíz. |
| `store_plan` | función | Decide qué subcarpetas se pueden borrar. `adopted`: categorías con algo traído con «Traer lo ya instalado». `protected`: carpetas que no se pueden llevar por delante aunque caigan dentro de una subcarpeta que se borra (la de cada categoría que se conserva, que puede ser otra, y la de Proyectos de Ajustes). Las carpetas propias de cada categoría fuera de la raíz (`toolchainStoreCategoryDirs`) nunca se borran: las eligió el usuario, no llevan marca y pueden ser una carpeta de siempre (`~\.cache`). |
| `data_keep` | función | La subcarpeta de `%LOCALAPPDATA%\WTerminal` (`local`) que «Borrar los datos» tiene que respetar porque es la carpeta propia o la contiene: su primer componente bajo `local`. `*` si la carpeta propia es la propia `local` (entonces no se toca nada de ella) y vacío si está fuera. |
| `StoreReport` | estructura | Lo que el informe dice de la carpeta propia. |
| `report_text` | función | El contenido del INI: - `[data]`: lo que ocupan ajustes, registros y datos locales sin la carpeta propia, y en `keep` la subcarpeta de `%LOCALAPPDATA%\WTerminal` que «Borrar los datos» respeta ([`data_keep`]). - `[store]`: la carpeta propia y lo que se queda siempre (`kept`). `deletable=1` solo si es de WTerminal ([`store_is_ours`]). - `[delete]`: `<subcarpeta>=1` si se puede borrar, `=empty` si no tiene nada y `=0` si se queda; el desinstalador lo lee en la sección Uninstall. - `[items]`: el texto de la casilla de cada una que se puede borrar. |
| `profiles_report` | función | `[profiles]`: dónde están los perfiles portables y cuántos hay (`commands::profiles_dir`). El desinstalador lo dice debajo de las casillas: se conservan siempre, porque viven en la configuración de la carpeta propia, y con ellos se recupera todo al reinstalar (17-11). |
| `store_deletions` | función | Lo que el desinstalador se lleva de la carpeta propia: las subcarpetas marcadas en su página (`chosen`, separadas por comas) que se pueden borrar y las que no tienen nada. Con ellas decide la limpieza previa qué herramientas quitar del entorno del usuario; lo demás se queda. |
| `uninstall_program` | función | Desinstala un programa con su acción del catálogo, antes de borrar WTerminal. Devuelve el código de su orden; 2 si el id no es de una acción de desinstalar. |
| `uninstall_report` | función | Escribe el informe en `path` en UTF-16 con BOM (lo que lee bien `ReadINIStr` con rutas que no son ASCII) y devuelve el código de salida. |
| `argument` | función | Lo que sigue a `name` en la línea de órdenes. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`toolchainStoreDir`

## Relaciones

**Usa:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/config/programs.rs`](../config/programs.rs.md), [`src-tauri/src/config/settings.rs`](../config/settings.rs.md), [`src-tauri/src/config/store_adopt.rs`](../config/store_adopt.rs.md), [`src-tauri/src/config/toolchain_store.rs`](../config/toolchain_store.rs.md), [`src-tauri/src/packages/actions.rs`](../packages/actions.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/app/startup.rs`](../app/startup.rs.md), [`src-tauri/src/config/programs.rs`](../config/programs.rs.md), [`src-tauri/src/platform/windows_shell_extras.rs`](windows_shell_extras.rs.md)

## Lo que garantizan sus pruebas

14 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El informe dice donde se quedan los perfiles
- El archivo del instalador se lee y dice que cambiar
- Lo elegido se aplica una vez y otra si cambia
- Con otra huella anterior se aplica en los dos sentidos
- La terminal predeterminada es la de la casilla del instalador
- Lo que ofrece el instalador existe y sale como de fabrica
- De los ajustes del instalador solo se guarda lo que cambia
- El desinstalador ofrece los programas de la carpeta propia que sabe quitar
- La huella cambia si cambian las elecciones
- Las subcarpetas son las de cada categoria
- El informe solo ofrece borrar una carpeta propia de wterminal
- Solo se borra lo que se recupera y nunca lo que hay que conservar
- La marca no basta en una carpeta con otras cosas ni en una raiz
- Borrar los datos respeta la carpeta propia que cuelga de ellos
