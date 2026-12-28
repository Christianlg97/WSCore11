# WTerminal · Carpeta propia: cachés, descargas, modelos, herramientas e historial

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 5. Carpeta propia: cachés, descargas, modelos, herramientas e historial

Lo que descargan y crean desde WTerminal los gestores de paquetes, las
herramientas y los REPL se guarda en `%LOCALAPPDATA%\WTerminal\entornos` (en
Linux, bajo `~/.local/share/LTerminal/entornos`), por categorías:

| Categoría | Subcarpeta | Variables | De fábrica |
|---|---|---|---|
| Cachés | `cache\` | `npm_config_cache`, `YARN_CACHE_FOLDER`, `BUN_INSTALL_CACHE_DIR`, `DENO_DIR`, `PIP_CACHE_DIR`, `UV_CACHE_DIR`, `GOMODCACHE`, `GOCACHE`, `NUGET_PACKAGES`, `COURSIER_CACHE`, `COMPOSER_CACHE_DIR`, `PUB_CACHE` | activa (con el interruptor general) |
| Descargas del panel | `descargas\panel` | `WTERMINAL_DOWNLOADS` (lo usan las acciones que descargan antes de instalar, como ADB) | activa |
| Modelos de IA | `ia\` | `HF_HOME`; `OLLAMA_MODELS` solo si aún no hay modelos en la carpeta de siempre de Ollama | activa |
| Herramientas y lenguajes nuevos | `herramientas\` | `npm_config_prefix`, `CARGO_INSTALL_ROOT`, `GOBIN`, `PYTHONUSERBASE`, y su carpeta de programas delante en el PATH de WTerminal y, con la integración con el PATH, también en el del usuario | activa |
| Historial de los REPL | `historial\` | `NODE_REPL_HISTORY`, `PYTHON_HISTORY` (3.13+), `SQLITE_HISTORY`, `PSQL_HISTORY` | activa |
| Toolchains completas | `toolchains\` | `RUSTUP_HOME`, `CARGO_HOME` (con su `bin`), `GOPATH` (con su `bin`), `GRADLE_USER_HOME`, `DOTNET_CLI_HOME`, `ANDROID_USER_HOME`, `CABAL_DIR`, `STACK_ROOT`, `ELAN_HOME`, `MIX_HOME`; cada una solo si no existe ya su carpeta de siempre (`~\.rustup`, `~\.cargo`, `~\go`…) o si la trajiste con «Traer lo ya instalado» | activa |
| Configuración de los REPL | `configuracion\` | `IPYTHONDIR`, `JUPYTER_CONFIG_DIR`; como las toolchains, solo si aún no existía la de siempre o si la trajiste | activa |
| Plugins de las shells | `plugins\` | `STARSHIP_CACHE`, y el perfil de Clink que WTerminal pasa a cmd con `--profile` (`plugins\clink`; no se usa `CLINK_PROFILE`, que lo anularía) | activa |
| Proyectos de GitHub | `proyectos\<propietario>\<repositorio>` | Carpeta de Proyectos de fábrica (`projects::github::projects_folder`) si no elegiste otra en Ajustes; los que ya tenías en Documentos no se mueven | apagada |
| Programas (WinGet y Chocolatey) | `programas\<id>` | `WTERMINAL_PROGRAMS`: las acciones «Instalar» de WinGet añaden `--location`; Chocolatey va a `programas\chocolatey` (sus paquetes, en su `lib\`) y sus herramientas sueltas a `programas\chocolatey-tools` | activa |

WTerminal exporta esas variables estándar solo a los procesos que lanza
(pestañas y sondas de detección): no toca las variables del sistema, respeta
las que el usuario ya tenga definidas y **nunca mueve nada ya instalado**. De
fábrica se centralizan todas menos «Proyectos de GitHub», que siguen en
Documentos:

- **Herramientas y lenguajes nuevos** cambia dónde se instala lo nuevo. Lo que
  ya tenías sigue donde estaba y se sigue detectando. Las carpetas `bin`
  nuevas van delante en el PATH de WTerminal (`process::set_extra_path`), en
  este orden: primero las de las herramientas (npm, cargo, pip…) y detrás las
  de las cachés que tienen programas (`<pub>\bin` de `dart pub global
  activate`), y,
  mientras «Invocar WTerminal desde el PATH» esté activa (lo está de fábrica),
  también al **final** del PATH del usuario (`path_integration::sync_tool_bins`,
  solo `HKCU`): así lo instalado desde WTerminal se ve en cualquier terminal
  sin tapar lo que ya tenías. WTerminal apunta en
  `HKCU\Software\WTerminal\PathIntegration` (`ToolBinDirs`) cuáles añadió él y
  solo quita esas al apagar la categoría o la integración; una carpeta que ya
  estaba en tu PATH no se toca nunca (`path_with_tool_bins`). Se sincroniza al
  arrancar, al guardar Ajustes y al activar o desactivar la integración; en
  Linux, por ahora, solo dentro de WTerminal. Actualizar con la categoría
  activa una herramienta instalada antes deja una segunda copia en la carpeta
  propia, que es la que se usa dentro de WTerminal.
- **Historial de los REPL** separa el historial de los intérpretes abiertos
  desde WTerminal del que tengas fuera.
- **Toolchains completas** instala rustup, cargo, Go, Gradle, .NET o el perfil
  de Android en la carpeta propia, pero solo los que aún no tenías en su sitio
  de siempre (`toolchain_preinstalled`): con la variable apuntando a una
  carpeta vacía, lo ya instalado dejaría de verse. Con la integración con el PATH, las
  carpetas `bin` de cargo y Go se publican en el PATH del usuario junto a
  `CARGO_HOME` y `RUSTUP_HOME` (`BIN_REQUIRES`), así que Rust y Go también
  funcionan fuera de WTerminal.
- **Programas (WinGet y Chocolatey)**, activa de fábrica, lleva también los
  programas a la carpeta propia: cada acción «Instalar» del catálogo pasa por
  `centralized_install`, que añade `--location <carpeta>\programas\<id>` a
  WinGet (Git, Node, Python, los editores…). Chocolatey se instala en
  `programas\chocolatey` (`ChocolateyInstall`), donde quedan sus paquetes
  portables, y sus herramientas sueltas en `programas\chocolatey-tools`
  (`ChocolateyToolsLocation`), salvo que ya tengas esas variables. A sus
  paquetes no se les pasa `--install-directory`: es una opción de las
  ediciones de pago y la libre rechaza la orden entera (comprobado en la VM);
  si uno trae un instalador que va a Program Files, se ofrece moverlo como con
  WinGet. Si el equipo fija por directiva (GPO) la ejecución de scripts de
  Windows PowerShell, el `Set-ExecutionPolicy -Scope Process` del arranque de
  Chocolatey y de GHCup lanza `ExecutionPolicyOverride` aunque los scripts ya
  puedan ejecutarse; va en un `try` para que la acción siga (28-11, VM nueva).
  Instalar, actualizar y desinstalar con Chocolatey se hace como
  administrador (`needs_admin`, que `install_run` lanza con gsudo o el sudo de
  Windows): sus paquetes escriben variables y PATH de máquina o lanzan
  instaladores que piden elevación, y sin ella fallaban Maven, Gradle, Ant,
  Elixir (por Erlang) y Nim (por MinGW). El plan B por Chocolatey de algunas
  acciones de WinGet no eleva la instalación entera. Si Chocolatey ya estaba
  instalado, `ChocolateyInstall` se deduce de dónde está `choco.exe` (el paso
  de Elixir hacía `Join-Path` sobre una ruta nula).
  Muchos instaladores lo respetan; los que no (en la VM con todo el catálogo:
  Octave, el SDK de .NET, Julia, Swift, MySQL, mongosh o la caché de paquetes
  de LM Studio) acaban en Program Files o en `%LOCALAPPDATA%\Programs`. La
  acción compara esas carpetas antes y después, dice dónde quedó y pregunta si
  moverlo a la carpeta propia: con «s» lo mueve con `robocopy /MOVE` en una
  PowerShell elevada (un aviso de UAC) y deja una **unión** en su sitio, así
  que las rutas, los accesos directos, los servicios y «Aplicaciones
  instaladas» siguen funcionando; si algo está en uso, lo devuelve a su sitio
  en vez de dejarlo partido. Lo ya instalado no se mueve, y la detección
  encuentra estos programas por WinGet y por la carpeta que registran en
  «Aplicaciones instaladas». Sin la categoría, la orden es la de siempre.
- **Instaladores que rechazan la carpeta propia** (21-11, VirtualBox): el de
  VirtualBox se niega a instalarse en una carpeta donde un usuario normal puede
  escribir («Invalid installation directory specified!», error 1603 en el
  Visor de eventos), y su protección solo carga sus controladores desde una
  carpeta segura, así que moverlo tampoco vale. Los paquetes así
  (`WINGET_SYSTEM_LOCATION`) van directos a su carpeta de siempre, sin
  `--location` y sin ofrecer moverlos. Para los que no se conocen: si WinGet
  dice que el instalador falló (`0x8A150006`) con la carpeta propia, la acción
  lo avisa y repite la instalación **una vez** sin ella.
- **La cabecera enseña solo la orden que instala**
  (`winget install --id … -e --source winget …`), no el guion entero de la
  carpeta propia, que en cmd ocupaba decenas de líneas (`command_preview`).
- **Cuando una instalación falla, se dice por qué** (22-11): el marco ya
  avisaba «terminó con error», pero con VirtualBox la salida solo decía
  «código de salida: 1». Ahora, si la orden falla, la acción busca lo que
  Windows Installer apuntó desde que empezó (Visor de eventos, `MsiInstaller`)
  y lo enseña debajo («Windows Installer explica el fallo: …»); si no hay
  nada y WinGet dice que falló el instalador, dice dónde está su registro.
- **El catálogo guardado lleva el sello de la build** (22-11): la app guarda el
  catálogo entero en `install-actions-snapshot.json`, órdenes incluidas, para
  pintarlo al momento al abrir. Antes valía para cualquier build, así que una
  build nueva seguía ejecutando las órdenes de la anterior: la 82 instaló
  VirtualBox con la orden vieja (con la carpeta propia) aunque llevaba el
  arreglo. Ahora el archivo lleva el tamaño y la fecha del programa que lo
  escribió y otra build lo tira y lo rehace (`install_snapshot_build`).

---

[← Linux](linux.md) · [Gestionar la carpeta propia →](gestionar-la-carpeta-propia.md)
