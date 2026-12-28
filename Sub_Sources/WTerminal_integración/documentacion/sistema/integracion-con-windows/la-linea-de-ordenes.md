# WTerminal · La línea de órdenes

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Integración con Windows](README.md)

## 2. La línea de órdenes

`wterminal.exe` atiende estas órdenes **antes** de abrir ninguna ventana
(`app/open_contract.rs`, `app/external_open.rs`). Si hay una WTerminal
escuchando, la petición va a ella por la tubería de control y este proceso
sale; si no, este mismo abre la ventana con la petición como primera pestaña.
`wterminal help` imprime este resumen.

| Orden | Qué hace |
|---|---|
| `wterminal open [opciones] [-- <orden> [args…]]` | Abre una pestaña. Lo que va tras `--` es una orden ya partida: WTerminal la cita para la shell de la pestaña (`cmd`, PowerShell con `&` o POSIX) |
| `wterminal run <script> [args…]` | «Ejecutar en WTerminal»: el script con la regla del panel de scripts (`.bat`/`.cmd` con cmd, `.ps1` con PowerShell, `.py` con Python, `.sh` con bash…), en su carpeta y con la cabecera «Ejecutar». Las extensiones de `scriptRunCommands` van con su plantilla |
| `wterminal edit <archivo>` | «Abrir con WTerminal»: pestaña en su carpeta y, si hay orden en `associationEditor` (`nvim {file}`, `edit {file}`), el archivo abierto con ella. Nunca lo ejecuta |
| `wterminal ping [--json]` | ¿Hay una WTerminal escuchando? Devuelve su PID, versión, si es administrador, la versión del contrato y sus capacidades |
| `wterminal adopt --input <t> --output <t> [--signal <t>] [--reference <t>] [--client-pid N] [--title T] [--cwd D]` | Traspaso de una consola (punto 5) |
| `wterminal handoff-launch [--title T] [--cwd D] -- <programa> [args…]` | El lado del sistema en pequeño: crea una pseudoconsola, arranca el programa en ella y se la traspasa a la WTerminal abierta; sale con el código del programa |
| `wterminal integration status [--json]` | El estado de toda la integración (lo mismo que ve Ajustes) |
| `wterminal integration set <elemento> on\|off` | `menus`, `any-file`, `admin-menu`, `search`, `default-terminal`, `default-terminal-admin`, `assoc.<ext>.<run\|open\|default>` o `assoc-group.<grupo>.<run\|open\|default>` |
| `wterminal integration ps-profile [--print]` | Escribe el perfil `.ps1` de WTerminal y dice dónde (o lo imprime) |
| `wterminal --open-path <ruta>` | Lo de los menús de antes: igual que `open --cwd <ruta>` |
| `wterminal://open?cwd=…&shell=…&title=…&window=…` | Pestaña desde una URL. **Nunca ejecuta ni eleva**: `command`, `run`, `edit` y `admin` se ignoran (puede venir de una página web) |

Opciones de `open` (también valen en `run` y `edit`, delante del archivo):

| Opción | Qué hace |
|---|---|
| `--cwd <carpeta>`, `-d` | Carpeta de la pestaña; si es un archivo, la suya. Sin ella, la del script o archivo |
| `--shell <id>`, `--profile <id>`, `-p` | El entorno: un id del selector (`cmd`, `powershell`, `pwsh`, `gitbash`, `wsl:Ubuntu`, `wsl:Ubuntu:fish`, `lang:python`, `ai:claude`…) o un alias (`ps5`, `ps7`, `bash`, `wsl`, `ubuntu`, `python`, `claude`, `nushell`…). Un «perfil» de WTerminal es eso, un entorno del selector. Si aún no se ha detectado (WSL, lenguajes, IA), espera al inventario completo hasta 45 s |
| `--command <línea>`, `-c` | Una línea que se escribe en la pestaña, a la vista, como si se tecleara (espera al prompt de la shell nueva) |
| `--run <script>` + `--arg <a>` | Lo mismo que `wterminal run` |
| `--edit <archivo>` | Lo mismo que `wterminal edit` |
| `--title <texto>`, `-t` | El nombre de la pestaña |
| `--admin` | Administrador: **siempre con el UAC de Windows** (punto 4) |
| `--window auto\|tab\|new`, `--tab`, `--new-window` | `auto` sigue a Ajustes (`externalOpenTarget`, de fábrica `tab`); `tab` es la ventana abierta (si no hay ninguna, una nueva); `new`, siempre otra |
| `--no-focus` | No traer la ventana al frente |
| `--json` | La respuesta de la ventana, en una línea JSON por la salida estándar |

Solo una de `--command`, `-- <orden>`, `--run` y `--edit` a la vez. Las
líneas son de una sola línea y como mucho de 8000 caracteres.

Códigos de salida: **0** hecho, **1** fallo, **2** uso incorrecto o petición
mal formada, **3** no hay ninguna WTerminal escuchando (`ping`, `adopt`), **4**
UAC cancelado. Sin `--json`, `open` escribe el id de la pestaña y los errores
van a la salida de error.

Ejemplos:

```powershell
# Pestaña de PowerShell 7 en una carpeta, en la ventana abierta
wterminal open --cwd C:\Proyectos\web --shell pwsh --title Web
# Ejecutar una orden ya partida en cmd
wterminal open --shell cmd -- git log --oneline -n 5
# Un script, como «Ejecutar en WTerminal»
wterminal run C:\scripts\deploy.ps1 -Entorno pruebas
# Administrador (pide el UAC)
wterminal open --admin --cwd C:\Windows\System32
# Desde PowerShell, con el perfil .ps1 de WTerminal
Open-WTerminal C:\Proyectos -Shell wsl -Command "make test"
```


---

[← Qué ofrece la terminal y qué le queda al sistema](que-ofrece-la-terminal-y-que-le-queda-al-sistema.md) · [La tubería de control →](la-tuberia-de-control.md)
