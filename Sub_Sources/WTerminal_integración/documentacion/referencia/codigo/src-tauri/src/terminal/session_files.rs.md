# `src-tauri/src/terminal/session_files.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/session_files.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Archivos temporales de inicialización, ayuda y banner, y el `wt-ls.cmd` de las pestañas de cmd (se reescribe solo si cambió).

**Lo que dice el propio archivo:**

> Archivos temporales de cada pestaña: datos del banner, ayuda e
> inicialización de la shell.
>
> Port de la parte de `electron/main.js` que escribe `banner-<tab>.txt`,
> `bannerclear-<tab>.txt`, el indicador configurable de `clear`,
> `help-<tab>.txt` e `init-<tab>.<ext>`.

*Rust · 657 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SessionFiles` | estructura | Lo que la pestaña necesita saber después de preparar sus archivos. |
| `SessionRequest` | estructura | — |
| `e2e_powershell_history_line` | función | En E2E (`LTERMINAL_E2E_TESTING=1`), la línea que lleva el historial de PSReadLine a la carpeta de datos de la prueba. Fuera de E2E, ninguna: el usuario conserva su historial de siempre. La usan el arranque de PowerShell (`powershell::prepare_spawn_args`, antes de leer nada) y el final del inicializador (para las shells arrancadas con su propio `-Command`, que no llevan ese arranque). |
| `write_session_files` | función | Escribe el banner y el archivo de inicialización de una pestaña. |
| `write_help_files` | función | Escribe la ayuda completa de una pestaña. Se mantiene separado de la creación del script porque el idioma puede cambiar mientras la shell sigue viva: el alias ya apunta al mismo archivo y basta con sustituir su contenido. |
| `refresh_banner_files` | función | Actualiza los archivos que usan `sysinfo` y `clear` después de una nueva sesión o de una solicitud explícita. El indicador separado permite cambiar el comportamiento de `clear` sin tener que redefinir el alias de la shell. |
| `remove_for_tab` | función | Borra los temporales de una pestaña que se cierra. Son archivos de usar y tirar: un fallo aquí (carpeta ya borrada, sin permisos) no importa. |
| `cleanup` | función | Borra la carpeta de sesión entera al cerrar la app. |
| `prune_orphaned_sessions` | función | Borra las carpetas de sesión que dejaron procesos que ya no existen. Cada ejecución usa `<temp>/<slug>/<pid>` y la borra al cerrarse (`cleanup`), pero un cierre forzado, un apagado o un E2E interrumpido la dejaba atrás: en un equipo de desarrollo se habían juntado cientos (más de 100 MB). Se llama al arrancar, en segundo plano. Una carpeta cuyo PID sigue vivo se conserva, aunque sea otro programa que heredó el número: no estorba y se borrará en un arranque posterior. |
| `dir` | función | La carpeta de sesión, creada si aún no existía. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`clearReprintBanner`, `showSystemBanner`, `terminalCommandMarks`

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/terminal/aliases.rs`](aliases.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](shell_assist.rs.md)

**Lo usan:** [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/terminal/console_ui.rs`](console_ui.rs.md), [`src-tauri/src/terminal/powershell.rs`](powershell.rs.md), [`src-tauri/src/terminal/tabs.rs`](tabs.rs.md), [`src-tauri/src/updater/commands.rs`](../updater/commands.rs.md)

## Lo que garantizan sus pruebas

9 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El historial de powershell en e2e va a la carpeta de la prueba
- Solo se borran las sesiones de procesos que ya no existen
- El banner actualizado reemplaza tambien el archivo de sysinfo
- Sin banner el archivo no anade filas que xterm no ve
- El banner preserva unicode incluida la ene
- Solo se borran los temporales de la pestana indicada
- Una distro sin los discos de windows no carga archivos de alli
- Los repl no reciben fastfetch automatico
- Un banner vacio no crea salida inicial
