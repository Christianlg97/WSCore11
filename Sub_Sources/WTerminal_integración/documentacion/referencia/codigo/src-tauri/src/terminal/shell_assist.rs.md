# `src-tauri/src/terminal/shell_assist.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/shell_assist.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Sugerencias del historial y colores en la línea de órdenes con la herramienta de cada shell: inyecta Clink en cmd con un perfil propio (`default_settings` con sugerencias en línea y colores; las pestañas arrancan con `/d` y no pasan por su AutoRun), activa las predicciones de PSReadLine si nadie las configuró y carga ble.sh o los plugins de zsh si existen. `UNIX_PLUGINS` es la única tabla de rutas y marcadores de ble.sh y los plugins de zsh: de ella salen la línea de bash/zsh, la detección del catálogo en Linux (`packages::commands`, por marcador) y el fragmento que imprime el marcador en la sonda de WSL. Preferencias `shellAssist` y, por shell, `shellAssistCmd`/`shellAssistPowershell`/`shellAssistBash`/`shellAssistZsh`. `AssistStyle` traduce el aspecto elegido en Ajustes a cada herramienta (`clink_default_settings`, `psreadline_style_lines`, `blesh_style_commands`, `zsh_highlight_styles`); sin cambios produce exactamente los valores de fábrica. IPC `shell_assist_status` (estado por shell para Ajustes; con `refresh` hace el inventario detallado de WSL). En E2E se desactiva con `LTERMINAL_E2E_DISABLE_SHELL_ASSIST` salvo en `E2E_SHELL_ASSIST_ONLY`, que además elige en Ajustes un color de sugerencia (#ff00ff) y exige verlo en PSReadLine, Clink y ble.sh, y `LTERMINAL_E2E_BLESH_PATH` (solo con `LTERMINAL_E2E_TESTING=1`, ruta absoluta sin caracteres de shell) carga un ble.sh instalado en el `/tmp` de la distro de pruebas. En E2E el perfil de Clink lleva además `clink.autoupdate = off` (`with_e2e_clink_settings`): sin él, Clink pintaba al arrancar «Clink vX is available» y ensuciaba capturas y medidas; al usuario no se le cambia.

**Lo que dice el propio archivo:**

> Sugerencias y colores en la línea de órdenes, al estilo de fish o de los
> plugins de zsh que hacen esto en Konsole.
>
> La terminal no reimplementa la edición de línea: cada shell ya tiene su
> herramienta, que conoce su sintaxis, su historial y su completado, y pintar
> encima de ella desde xterm chocaría con lo que la shell redibuja. Aquí solo
> se añaden a la inicialización de la pestaña las líneas que cargan esa
> herramienta si está instalada:
>
> - **cmd**: Clink (sugerencias del historial en gris, colores de órdenes y
>   argumentos, completado). Las pestañas de cmd arrancan con `/d`, que
>   desactiva el AutoRun con el que Clink se carga solo, así que se inyecta
>   aquí.
> - **PowerShell**: PSReadLine ya colorea; las predicciones del historial se
>   activan si su versión las admite y nadie las ha configurado.
> - **bash**: ble.sh si está en su ruta de instalación habitual.
> - **zsh**: zsh-autosuggestions y zsh-syntax-highlighting desde las rutas
>   de las distribuciones, de Homebrew o de `~/.zsh`.
> - **fish** lo trae de serie.
>
> Los complementos de bash y zsh se describen una sola vez
> ([`UNIX_PLUGINS`]): de esa tabla salen la línea de inicialización, la
> detección del catálogo en Linux y macOS (`packages::commands`) y el
> marcador que imprime la sonda de cada distro WSL (`environments::wsl`). Así
> la ruta que se instala, la que se detecta y la que se carga no pueden
> divergir.
>
> Con la preferencia general desactivada, o la de esa shell, no se añade nada
> y la shell conserva su configuración. En E2E se desactiva por defecto para
> que las pruebas de eco no dependan de lo que haya instalado en la máquina.

*Rust · 1364 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `shell_assist_status` | `refresh: Option<bool>` | `getShellAssistStatus` | [`src/App.svelte`](../../../src/App.svelte.md), [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | El estado de cada shell. Con `refresh`, en Windows se hace el inventario detallado de WSL (segundos); sin él solo se usa lo que ya esté en caché, sin arrancar ninguna distro. |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `UnixPlugin` | estructura | Un complemento de bash o zsh que WTerminal carga si está instalado. |
| `BLESH` | constante | ble.sh no está en los repositorios de las distribuciones: el catálogo lo instala para el usuario, sin sudo, en esta ruta (`--install ~/.local/share`). |
| `ZSH_AUTOSUGGESTIONS` | constante | — |
| `ZSH_SYNTAX_HIGHLIGHTING` | constante | — |
| `UNIX_PLUGINS` | constante | El resaltado va el último: su documentación pide cargarlo después de cualquier otro complemento que toque la línea. |
| `plugin_by_marker` | función | — |
| `plugin_installed_locally` | función | Si el complemento está instalado en ESTE sistema (Linux, macOS o la carpeta personal de Windows para Git Bash/MSYS2). |
| `plugin_probe_script` | función | Fragmento POSIX para la sonda detallada de WSL: imprime el marcador de cada complemento presente en la distro. Sin comillas dobles ni dependencias: lo ejecuta `sh` (dash, ash o bash). |
| `Rgb` | estructura | Un color `#rrggbb` ya validado por las preferencias. |
| `AssistStyle` | estructura | Aspecto de las sugerencias y del coloreado, igual para todas las shells. Cada campo vacío deja el valor de fábrica de la herramienta de esa shell; [`lines_for_styled`] y [`clink_default_settings`] lo traducen a Clink, PSReadLine, ble.sh y los plugins de zsh. |
| `AssistStyle::tool_defaults` | función | Lo que hace cada herramienta sin que WTerminal toque nada. |
| `AssistStyle::from_preferences` | función | — |
| `init_lines` | función | Las líneas que cargan el asistente de la línea de órdenes de esta shell. |
| `CLINK_DEFAULT_SETTINGS` | constante | Valores de fábrica de Clink en las pestañas de cmd de WTerminal: las sugerencias del historial en gris tras el cursor (Clink las trae en una lista con F2 de serie) y los colores de órdenes y argumentos que recomienda el propio Clink. Lo que se configure con `clink set` en este perfil manda. La pista alineada a la derecha se apaga: con la rejilla de 1024 columnas de ConPTY quedaría fuera de la vista y ensancharía el scroll horizontal. |
| `clink_default_settings` | función | Los valores de fábrica de Clink con el aspecto elegido en Ajustes. Sin cambios en Ajustes da exactamente [`CLINK_DEFAULT_SETTINGS`]. |
| `clink_profile_dir` | función | Perfil de Clink propio de WTerminal: `%LOCALAPPDATA%\WTerminal\clink` (en E2E, dentro del perfil aislado). Así sus valores de fábrica no cambian el Clink que se use fuera de WTerminal. Si el usuario fija `CLINK_PROFILE`, Clink usa ese y este se ignora. |
| `clink_default_profile_dir` | función | El perfil de siempre, fuera de la carpeta propia. «Traer lo ya instalado» lo copia desde aquí (`store_adopt`). |
| `ensure_clink_profile` | función | Deja el perfil listo con su `default_settings` y lo devuelve; `None` si no se pudo escribir (Clink usará entonces su perfil de siempre). |
| `ensure_clink_profile_with` | función | Igual, con unos valores de fábrica concretos (los de Ajustes). |
| `clink_script` | función | `clink.bat` si Clink está instalado: en el PATH o en sus carpetas de instalación habituales (el instalador no siempre lo añade al PATH). |
| `registered_install_dirs` | función | Carpetas de instalación registradas en las claves `Uninstall` (HKLM, su vista de 32 bits y HKCU) de los programas cuyo `DisplayName` empieza por `prefix`: `InstallLocation` o, si falta, la carpeta de `DisplayIcon`. La misma regla que `registered_install_dirs!` en las sondas del catálogo. |
| `registered_install_dirs` | función | — |
| `ShellAssistStatus` | estructura | Lo que Ajustes enseña bajo cada interruptor: qué herramienta usa esa shell y si está instalada, aquí o en cada distro WSL. |
| `ShellAssistShell` | estructura | — |
| `ShellAssistComponent` | estructura | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`shellAssist`, `shellAssistArgumentColor`, `shellAssistBash`, `shellAssistCmd`, `shellAssistCommandColor`, `shellAssistErrorColor`, `shellAssistListView`, `shellAssistPowershell`, `shellAssistSuggestionColor`, `shellAssistSuggestionItalic`, `shellAssistSyntax`, `shellAssistZsh`

## Relaciones

**Usa:** [`src-tauri/src/config/identity.rs`](../config/identity.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/config/toolchain_store.rs`](../config/toolchain_store.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md)

**Lo usan:** [`src-tauri/src/config/store_adopt.rs`](../config/store_adopt.rs.md), [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md), [`src-tauri/src/packages/actions.rs`](../packages/actions.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/terminal/session_files.rs`](session_files.rs.md)

## Lo que garantizan sus pruebas

17 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Cmd inyecta clink con call solo si esta instalado
- Powershell solo activa las predicciones si nadie las configuro
- Bash y zsh comprueban en la propia shell que el plugin exista
- La ruta de ble sh de e2e sustituye a la de usuario solo si es inofensiva
- Cada ajuste del aspecto cambia solo lo suyo
- Cada shell se puede desactivar por separado
- La sonda de wsl imprime un marcador por complemento presente
- Un complemento se detecta en la carpeta personal
- Las versiones de psreadline se leen de carpetas y del manifiesto
- Cmd usa el perfil de clink de wterminal con sugerencias en linea
- En e2e clink no avisa de versiones nuevas y fuera no se toca
- Sin cambios en ajustes cada herramienta queda como venia
- El aspecto elegido se traduce a cada herramienta
- Sin coloreado se apaga en cada herramienta
- Clink se busca en sus carpetas de instalacion
- La carpeta registrada sale de install location o del icono
- Leer las claves de desinstalacion no falla
