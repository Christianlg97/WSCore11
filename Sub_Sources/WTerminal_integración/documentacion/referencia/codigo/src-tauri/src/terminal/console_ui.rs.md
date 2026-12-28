# `src-tauri/src/terminal/console_ui.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/console_ui.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Texto, cabeceras y avisos de acciones imprimibles en terminal. En cmd cada acción es una sola línea (`cmd_framed`/`cmd_one_line`): la cabecera y el cierre se escriben en `ui-N-ini.cmd`/`ui-N-fin.cmd` de la carpeta de sesión (`CMD_FRAME_DIR_VAR` = `WSTERM_UI`, que `terminal/pty.rs` pone en cada pestaña) y se llaman con `call` alrededor de la orden real. **Código de salida:** el cierre lo guarda en `WSTERM_RC` antes que nada, decide bien o mal con «distinto de 0» (con `if errorlevel 1` los códigos negativos de winget pasaban por buenos), escribe la marca `D` con ese código (el prompt de cmd no puede) y lo deja en `ERRORLEVEL` con `exit /b`. En PowerShell y en bash, zsh, sh y fish la acción va entera en `ui-N.ps1`, `ui-N.sh` o `ui-N.fish` (`ps_framed`, `sh_framed`) y solo se teclea su carga, con la ruta traducida para WSL o Git Bash (`path_in_shell`); en Docker, ADB o Wine va encadenada (`uses_session_files`). En PowerShell el marco lo deja en `$global:wtActionCode`, que el prompt con marcas lee una vez; en bash, zsh y sh termina con `(exit $__wsterm_rc)`. Así una acción que falla se pinta en rojo y despierta al consejero.

**Lo que dice el propio archivo:**

> Cómo se ve en la terminal lo que la aplicación ejecuta por ti.
>
> Módulo nuevo: la versión Electron no tenía equivalente. Allí, pulsar un
> botón de un panel escribía el comando pelado en la terminal y ya. Entre la
> salida del comando anterior, el prompt y la salida del nuevo no había nada
> que dijera qué se estaba ejecutando ni si había ido bien: el usuario tenía
> que deducirlo de la salida cruda de winget, apt o git.
>
> Aquí cada comando que escribe la app va envuelto en una cabecera y un cierre:
>
> ```text
>   ┌─ INSTALAR ────────────────────────────────
>   │ Node.js LTS
>   │ winget install --id OpenJS.NodeJS.LTS -e
>   └────────────────────────────────────────────
>
>   …salida real del comando…
>
>   ✔ Node.js LTS · instalación completada
>     Pulsa Enter para volver a la terminal
> ```
>
> Todo se emite con los medios de CADA shell, no con los de la app: la
> decoración forma parte del buffer de la terminal igual que el resto de la
> salida, así que sobrevive al scroll, a los repintados de ConPTY y a un
> `clear` posterior. El banner del sistema también forma parte del mismo
> buffer, aunque se emite una sola vez durante el arranque de la sesión.
>
> ## Colores en cmd.exe
>
> `echo` de cmd no interpreta secuencias de escape y no se le puede colar un
> ESC literal en la línea: el editor de línea de la consola lo trata como
> "borrar la línea" y se comería el comando entero. La vía que sí funciona es
> capturar el ESC una vez con `prompt $E` y guardarlo en una variable, que es
> lo que hace el script de inicialización de cada pestaña (ver
> `alias_profiles::escape_capture_line`). Aquí solo se usa esa variable.

*Rust · 1606 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `CMD_ESC_VAR` | constante | Nombre de la variable de entorno donde las pestañas de cmd guardan el carácter ESC. La define el script de inicialización. |
| `CMD_FRAME_DIR_VAR` | constante | Variable de entorno de cada pestaña con la carpeta de sesión, donde se escriben la cabecera y el cierre de las acciones de cmd. |
| `PS_ACTION_CODE_VAR` | constante | La variable global de PowerShell con el código de la última acción enmarcada. El prompt con marcas la lee una vez y la vacía. |
| `Notice` | estructura | Longitud máxima de una orden de decoración que se entrega a `cmd.exe`. Además del texto visible, la línea contiene dos variables ANSI y el prompt de la shell; mantenerla corta evita que el propio eco de cmd parta la cabecera antes de que xterm pueda pintarla. El cierre lleva además `if errorlevel 1`/`if not errorlevel 1`; necesita dejar espacio para ese prefijo y para el prompt que cmd pinta delante. |
| `Notice::new` | función | — |
| `Notice::note` | función | — |
| `Notice::done` | función | — |
| `decorate` | función | Envuelve el comando con su cabecera y su cierre, en la sintaxis de esta shell. `pause` es el mensaje de "pulsa Enter"; sin él el comando termina y devuelve el prompt directamente. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`keepActionCommandLine`

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/terminal/session_files.rs`](session_files.rs.md), [`src-tauri/src/terminal/shell_paths.rs`](shell_paths.rs.md)

**Lo usan:** [`src-tauri/src/app/external_open.rs`](../app/external_open.rs.md), [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/packages/ltools.rs`](../packages/ltools.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/terminal/aliases.rs`](aliases.rs.md), [`src-tauri/src/terminal/pty.rs`](pty.rs.md)

## Lo que garantizan sus pruebas

30 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La cabecera dice el verbo el asunto y el comando que se va a ejecutar
- El comando real se escribe intacto entre la cabecera y el cierre
- Un repl no recibe decoracion porque no entenderia nada de ella
- El cierre depende del codigo de salida real y no da por bueno lo que fallo
- Cmd pregunta por errorlevel en vez de expandirlo al analizar la linea
- Cmd separa los bloques para no recortar lineas largas
- Cmd usa un marco compacto que no se desborda
- Cmd conserva cada cabecera completa en una orden
- Cmd escapa parentesis de los textos que comparte con el bloque if
- Cmd pinta con el escape que dejo el script de inicializacion
- Las shells unix usan printf porque echo menos e no es portable
- Un texto con comilla simple no rompe el entrecomillado de ninguna shell
- Cmd neutraliza los metacaracteres que partirian la linea encadenada
- Cmd conserva comillas y rutas largas en la cabecera
- Un comando larguisimo se recorta en la cabecera pero se ejecuta entero
- Los saltos de linea de un script no parten la cabecera en varias lineas
- La pausa solo aparece cuando se pide
- El aviso de la accion sale en la cabecera cuando lo hay
- La caja cierra a la misma anchura por arriba y por abajo
- Powershell mira el codigo de salida ademas del exito del cmdlet
- Cmd teclea una sola linea con la orden real entre cabecera y cierre
- Powershell teclea solo la carga de un archivo con toda la accion
- Powershell ejecuta el archivo en la sesion con el codigo real
- Cmd ejecuta la linea y el cierre sigue el codigo de salida real
- Tras una accion la shell ve lo que se anadio al path
- El texto del cierre se traduce
- Bash zsh y fish teclean solo la carga de un archivo con toda la accion
- Powershell dentro de wsl carga el archivo con la ruta de linux
- Bash ejecuta el archivo en la sesion con el codigo real
- Solo las shells que ven la carpeta de sesion usan archivo

## Textos traducidos

Usa 3 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`console.done` · `console.failed` · `console.pause`

</details>
