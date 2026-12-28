# `src-tauri/src/terminal/aliases.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/aliases.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Alias de shell configurados y de scripts. En Windows, `ls`/`ll` entienden opciones de Unix: en cmd con `wt-ls.cmd` (`CMD_LS_SCRIPT`, `CMD_LS_HELPER`), en PowerShell con la función `POWERSHELL_LS_BODY`, tras quitar el alias integrado `ls` (`POWERSHELL_FREE_LS_ALIAS`), que si no ganaba a la función.

**Lo que dice el propio archivo:**

> Inicialización de cada shell: alias "canónicos" heredados del `.hta`
> original traducidos a la sintaxis nativa de cada familia, más los
> dinámicos: NSudo (si está presente en esta máquina) y uno por cada script
> detectado en la carpeta de scripts.
>
> Port de `electron/main/aliasProfiles.js`.
>
> En todas las shells reales se mantiene el mismo vocabulario (edit, ip, ll,
> ls, pwd, clear). La sintaxis y el ejecutable subyacente se traducen por
> familia; así `help`, los comandos de paquetes y los alias canónicos no
> dependen del sistema que haya detrás.
>
> Todo esto NO se teclea en la shell: se escribe en un archivo temporal que la
> shell carga con una sola línea corta (`call` / dot-source / `source`). Así
> no se ve la parrafada de alias al abrir la pestaña, no queda un comando
> gigante en el historial (flecha arriba), y no hay límite práctico de
> longitud, con lo que todos los scripts detectados llegan a tener alias.

*Rust · 3327 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `WINDOWS_ALIASES` | constante | "clear" y "cls" no están en la tabla de traducción: no son vocabulario sino un comando con tratamiento especial, y no deben recibir los argumentos del usuario (`$*` / `@args`). |
| `CMD_LS_HELPER` | constante | Archivo de la carpeta de sesión con el `ls` de cmd (ver [`CMD_LS_SCRIPT`]). |
| `CMD_LS_SCRIPT` | constante | `ls` para cmd. Un `doskey ls=dir $*` pasaba las opciones Unix a `dir`, que tomaba `-l` por un archivo: `ls -l .cargo` decía «No se encuentra el archivo» antes de listar. Este script traduce las opciones habituales (`-a` → `/a`, `-R` → `/s`, `-t`/`-S` → `/o:-d`/`/o:-s`, `-r` invierte el orden, `-1` → `/b`; `-l` y `-h` no cambian nada porque `dir` ya da el formato largo), deja pasar los modificadores de `dir` (`/w`, `/o:n`…) y cambia `/` por `\` en las rutas. `findstr` distingue mayúsculas (`-r` no es `-R`). Se escribe con CRLF: con LF, cmd puede perder las etiquetas. |
| `cmd_ls_script` | función | Contenido de [`CMD_LS_HELPER`], listo para escribir (CRLF). |
| `POWERSHELL_LS_BODY` | constante | `ls` de PowerShell en Windows. Sin opciones Unix es `Get-ChildItem @args` tal cual (sus parámetros, `-Force`, `-Name`…, siguen funcionando). Con grupos como `-la`, `-ltr` o `-R`: `a` → `-Force`, `R` → `-Recurse`, `1` → `-Name`, `t`/`S` ordenan por fecha/tamaño (`r` invierte), y `l`, `h` y `d` no cambian nada. Antes `-l` era ambiguo y daba error. |
| `POWERSHELL_FREE_LS_ALIAS` | constante | Quita el alias integrado `ls` (AllScope en Windows PowerShell, de ahí `-Force`) para que se use la función `ls` de WTerminal. |
| `CANONICAL_ALIAS_NAMES` | constante | Vocabulario estable que debe existir en todas las shells que aceptan la inicialización de la aplicación. El comando que hay detrás cambia cuando corresponde (por ejemplo `dir` frente a `ls`), pero el nombre y la intención no cambian entre Windows, Linux, Bash, Fish o PowerShell. |
| `unix_aliases` | función | — |
| `clear_command` | función | Comando de limpieza completo por familia de shell: 1. marcador: la app vacía pantalla e historial ANTES del repintado, 2. borrado nativo (deja limpio también el buffer interno de ConPTY, lo que evita que un repintado posterior resucite lo borrado), 3. opcionalmente, imprime un archivo proporcionado por el llamador. |
| `DOSKEY_REST` | constante | Final de una macro de doskey cuya orden no lleva argumentos. Sin `$*`, doskey tira lo que se escriba detrás: `cls & dir` solo limpiaba (27-12). `break` no hace nada y pasa por alto sus argumentos, así que `cls algo` tampoco da error. |
| `HelpOptions` | estructura | — |
| `HelpTopic` | enumeración | Secciones de la ayuda que se pueden pedir desde `ayuda <seccion>`, `help <seccion>` o `:help <seccion>`. Los nombres cortos son deliberados: deben poder escribirse igual desde cualquier shell y no dependen del idioma visible de la interfaz. |
| `HelpTopic::file_key` | función | — |
| `HelpTopic::english_label` | función | El nombre de la sección en inglés, para la cabecera en los demás idiomas: es también lo que acepta `from_argument`. |
| `HelpTopic::label` | función | — |
| `HelpTopic::from_argument` | función | Acepta español e inglés, con y sin tilde, pero no interpreta palabras arbitrarias. Así un error se puede explicar al usuario en vez de imprimir una sección que no pidió. |
| `help_topic_path` | función | — |
| `build_cmd_help_dispatcher` | función | — |
| `help_runner_path` | función | — |
| `build_help_runner` | función | — |
| `build_help_text` | función | — |
| `build_help_topic_text` | función | — |
| `ScriptAlias` | estructura | Un alias por script detectado. El comando de lanzamiento ya viene construido por el lanzador de scripts, que es quien sabe cómo se ejecuta cada extensión. |
| `InitOptions` | estructura | — |
| `InitScript` | estructura | — |
| `CMD_MACRO_EXT` | constante | Extensión del archivo de macros de cmd que acompaña a `init-<tab>.cmd`. |
| `split_cmd_macros` | función | Saca los `doskey nombre=valor` de un init de cmd a un archivo de macros y los sustituye por un único `doskey /macrofile=`. Cada `doskey` era un proceso: unos 20 por pestaña, que en un equipo con la CPU ocupada (la precarga de Dependencias en un portátil de 2 núcleos) retrasaban el primer prompt hasta 20 s. |
| `build_init_script` | función | El archivo de inicialización de una pestaña, o `None` si la shell no es de ninguna familia conocida. |
| `build_init_invocation` | función | La única línea que se teclea de verdad en la shell: cargar el archivo anterior en la sesión actual (no en un proceso hijo, o los alias no existirían al volver). |

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/packages/aliases.rs`](../packages/aliases.rs.md), [`src-tauri/src/terminal/console_ui.rs`](console_ui.rs.md), [`src-tauri/src/terminal/shell_paths.rs`](shell_paths.rs.md), [`src-tauri/src/terminal/stream.rs`](stream.rs.md)

**Lo usan:** [`src-tauri/src/environments/agent_guide.rs`](../environments/agent_guide.rs.md), [`src-tauri/src/packages/aliases.rs`](../packages/aliases.rs.md), [`src-tauri/src/terminal/session_files.rs`](session_files.rs.md), [`src-tauri/src/terminal/tabs.rs`](tabs.rs.md)

## Lo que garantizan sus pruebas

56 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Ls de cmd entiende las opciones unix de verdad
- Ls de powershell entiende las opciones unix y las propias
- Las marcas de orden solo van si estan activadas
- El asistente de la linea de ordenes se carga antes del borrado y el banner
- Ble sh psreadline y los plugins de zsh se cargan antes del banner
- El hueco tras el banner va despues del marcador salvo en cmd
- El marcador va antes del borrado nativo
- El titulo vuelve a su valor limpio tras borrar
- Dentro de una macro doskey el porcentaje se duplica
- Cmd carga todos sus alias con un solo doskey
- Las macros con rutas no ascii se quedan en el init
- Cada limpieza lleva un sufijo distinto
- La comilla del nombre de la app no rompe powershell
- El banner de unix usa la ruta traducida
- El banner de windows usa la ruta tal cual
- Powershell fuerza los alias integrados de clear
- Cls existe tambien en las shells unix
- Zsh limpia aliases de usuario antes de declarar las funciones de la app
- Clear reimprime el banner a traves de un indicador
- Todas las shells reciben el mismo vocabulario canonico
- Powershell core en linux no recibe comandos de windows
- Powershell sobrescribe help integrado
- Fish usa su propia sintaxis de alias
- Nsudo solo aparece si esta en la maquina
- Nsudo se llama por su ruta traducida en unix
- Sin banner sysinfo cae al comando del sistema
- Sysinfo no usa fastfetch ni neofetch
- Sysinfo prefiere el banner que limpia toda la vista
- Un script del usuario no puede pisar un nombre reservado
- Los alias de script se escriben en la sintaxis de cada shell
- Un script con nombre reservado no llega al archivo
- Los alias reservados de windows no se pueden saltar con mayusculas
- Cmd silencia la ejecucion del archivo
- Cada familia tiene su extension y su salto de linea
- Una shell sin familia conocida no recibe inicializacion
- El archivo se carga en la sesion actual no en un hijo
- Fish usa source porque ya no tiene punto
- El archivo limpia la pantalla antes de los aliases y marca al final
- El banner se emite antes de las sondas auxiliares y el marcador cierra
- Todas las shells muestran el banner antes de los aliases de scripts
- Sin ruta de ayuda no se genera el texto
- Con ruta de ayuda el alias imprime el archivo
- La ayuda admite secciones y no mezcla su contenido
- Los creditos directos no mezclan las personas
- Los runners de ayuda aceptan argumentos en cada shell
- El error del runner de ayuda respeta el idioma activo
- La ayuda nombra el gestor concreto cuando se conoce
- La ayuda documenta scripts con nombres concretos
- La ayuda sin scripts dice donde elegirlos
- La ayuda mantiene comando y descripcion en una fila tabular
- Nsudo solo se documenta si esta disponible
- La ayuda lista el vocabulario de esta shell
- Las columnas de la ayuda quedan alineadas
- La ayuda interna conserva filas largas para el scroll horizontal
- La ayuda conserva color y separacion de bloques
- La ayuda sale en el idioma de la interfaz con las ordenes nuevas

## Textos traducidos

Usa 89 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`help.alias.canonical` · `help.alias.edit` · `help.alias.install` · `help.alias.intro` · `help.alias.ip` · `help.alias.ls` · `help.alias.noScripts` · `help.alias.pwd` · `help.alias.reserved` · `help.alias.scripts` · `help.alias.scriptsLabel` · `help.alias.title` · `help.clear` · `help.credits.names` · `help.help` · `help.install` · `help.int.alias` · `help.int.banner` · `help.int.chat` · `help.int.chatPin` · `help.int.config` · `help.int.equivalents` · `help.int.examples` · `help.int.explorerHere` · `help.int.font` · `help.int.help` · `help.int.intro1` · `help.int.intro2` · `help.int.keys` · `help.int.language` · `help.int.ltools` · `help.int.panel` · `help.int.panes` · `help.int.passthrough` · `help.int.quickActions` · `help.int.reload` · `help.int.repl` · `help.int.set` · `help.int.shell` · `help.int.skin` · `help.int.terminal` · `help.int.theme` · `help.int.title` · `help.int.uiScale` · `help.lib.favorites` · `help.lib.none` · `help.lib.quick` · `help.lib.registered` · `help.lib.run` · `help.lib.scan` · `help.menus.deps` · `help.menus.library` · `help.menus.logs` · `help.menus.mode` · `help.menus.palette` · `help.menus.projects` · `help.menus.settings` · `help.menus.title` · `help.nsudo` · `help.packages` · `help.packagesAuto` · `help.packagesManager` · `help.plugins.declarative` · `help.plugins.install` · `help.plugins.lifecycle` · `help.plugins.manifest` · `help.plugins.validate` · `help.search` · `help.sectionLabel` · `help.session` · `help.support.active` · `help.support.installable` · `help.support.managers` · `help.support.platforms` · `help.support.shells` · `help.support.title` · `help.sysinfo` · `help.title` · `help.uninstall` · `help.update` · `help.upgrade` · `help.usage.full` · `help.usage.only` · `help.usage.sections` · `help.usage.title` · `terminal.creditChristian` · `terminal.creditDarkeiser` · `terminal.helpFallback` · `toolbar.scripts`

</details>
