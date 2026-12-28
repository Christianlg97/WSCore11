# `src-tauri/src/environments/wsl.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/environments/wsl.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Estado de WSL y distribuciones: sonda rápida (`printenv SHELL`, 15 s y un reintento para la VM en frío) y, al abrir Dependencias, inventario detallado con `LISTING_SCRIPT` (sin un `basename` por archivo ni el PATH de Windows en `/mnt/<unidad>`) más los marcadores de `shell_assist::plugin_probe_script`. Todo con `wsl.exe --exec`: con `--` la login shell de la distro expande `$1`/`$HOME` antes que `sh` y el inventario salía con error. Comprueba que cada intérprete ELF se ejecuta (`runnable_probe_script`, marca `wterminal-unrunnable:`; los que dan 126 van a `unrunnable`) y lanza los REPL con `repl_launch_args` (shell de login + `USER_BIN_DIRS`, las mismas carpetas que recorre la sonda). `cached_installed` devuelve la última detección sin arrancar nada.

**Lo que dice el propio archivo:**

> Inventario de WSL compartido por el selector de entornos y por el panel de
> instalación: distros instaladas, catálogo online, shell predeterminada,
> gestor de paquetes y herramientas ya presentes dentro de cada distro.
>
> Port de `electron/main/wslEnv.js`. Allí había dos implementaciones
> paralelas (una síncrona y otra con promesas) porque el proceso principal
> necesitaba las dos; aquí basta una: las sondas de cada distro se lanzan en
> hilos y se esperan juntas, y un único mutex garantiza que dos peticiones
> simultáneas no reconstruyan el inventario a la vez.

*Rust · 1606 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `wsl_virtualization_check` | `distro: String` | `wslVirtualizationCheck` | [`src/App.svelte`](../../../src/App.svelte.md) | Al abrir una pestaña de WSL (si el ajuste `checkWslVirtualization` está encendido): ¿hay algo que impida virtualizar? Con la plataforma de máquina virtual activada y sin virtualización por hardware, el hipervisor de Windows no arranca y WSL2 falla (la VM de pruebas, 21-12). `None` si no hay nada que decir o no se sabe. Fuera de Windows no hay nada que mirar. |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `KNOWN_SHELLS` | constante | — |
| `FIRST_PROBE_TIMEOUT` | constante | Primera orden dentro de una distro: incluye arrancar la VM de WSL en frío. Medido en una VM de 8 hilos: Ubuntu sola en frío tarda ~10 s; con siete distros arrancando a la vez, entre 11 y 46 s. 15 s dejaba todas «sin comprobar» bajo carga. |
| `listing_unanswered` | función | — |
| `decode_wsl_output` | función | `wsl.exe` escribe en UTF-16LE, salvo algunas rutas de error que salen en UTF-8. Se prueba primero UTF-16 y se cae a UTF-8 si el resultado no tiene pinta de texto. Los NUL sobrantes se quitan en los dos casos. |
| `distro_wsl_version` | función | La versión de WSL (1 o 2) de una distro, leída de `wsl --list --verbose` («* Ubuntu Stopped 1»). La cabecera va traducida según el sistema: no se busca, se reconoce la fila por el nombre y la versión por ser la última columna. |
| `WslVirtualizationNotice` | estructura | Lo que se le dice a la pestaña de WSL que se abre (21-12). |
| `parse_installed_distros` | función | — |
| `OnlineDistro` | estructura | — |
| `parse_online_distros` | función | `wsl --list --online` imprime dos columnas separadas por varios espacios, con una cabecera traducida al idioma del sistema. |
| `InstalledDistro` | estructura | — |
| `InstalledDistro::runnable_tools` | función | Las herramientas que sí se pueden lanzar como REPL. |
| `repl_launch_args` | función | Argumentos de `wsl.exe` para abrir un REPL dentro de una distro con el mismo PATH con el que la sonda lo encontró: shell de login y carpetas de usuario. `--exec` pasa los argumentos tal cual (sin otra shell que los interprete) y `exec` deja al intérprete como proceso de la pestaña. |
| `probe_distro` | función | Sondea una distro: una sonda rápida para el selector y, solo al abrir Dependencias, un inventario de ejecutables de todos los directorios relevantes. No basta con listar `/bin` y `/usr/bin`: rustup, npm global, nvm, asdf/mise y las instalaciones de usuario viven normalmente fuera de esas carpetas. |
| `WslContext` | estructura | — |
| `ContextOptions` | estructura | Qué se quiere del inventario. El arranque pide lo mínimo; el panel de dependencias lo pide todo. |
| `ContextOptions::quick` | función | Lo que necesita el selector de entornos al arrancar: nombres y login shell, sin catálogo online ni inventario detallado. |
| `reset_cache` | función | — |
| `reset_cache_unless_fresh` | función | Como `reset_cache`, salvo que la última detección sea detallada y de hace menos de `INSTALLED_CACHE`: entonces se reutiliza. Con siete distros la sonda detallada tarda más de un minuto y arranca todas; abrir Dependencias justo después del inventario de arranque la repetía entera y el panel tardaba más de tres minutos en enseñar nada. Si alguna distro falló (en frío es habitual), solo se vuelven a sondear las que fallaron. |
| `cached_installed` | función | Las distros de la última detección, sin volver a detectar ni arrancar nada, por antigua que sea. Vacío si aún no se ha detectado. |
| `get_wsl_context` | función | — |

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/environments/languages.rs`](languages.rs.md), [`src-tauri/src/packages/actions.rs`](../packages/actions.rs.md), [`src-tauri/src/packages/system_profile.rs`](../packages/system_profile.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md), [`src-tauri/src/system/virtualization.rs`](../system/virtualization.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md), [`src-tauri/src/terminal/shell_paths.rs`](../terminal/shell_paths.rs.md)

**Lo usan:** [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/environments/languages.rs`](languages.rs.md), [`src-tauri/src/environments/mod.rs`](mod.rs.md), [`src-tauri/src/packages/actions.rs`](../packages/actions.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)

## Lo que garantizan sus pruebas

29 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La sonda dice si la distro ve los discos de windows
- Una distro que falla conserva su ultima deteccion buena
- Probe all sondea la primera sola y limita la concurrencia
- Repetir la deteccion solo sondea las distros que fallaron
- Una cache con fallos que se pide repetir no se reutiliza entera
- Probe all resondea de una en una las que fallaron
- Probe all convierte un panico en sonda fallida
- La version de cada distro sale de list verbose
- Se decodifica la salida utf16 de wsl
- Una salida utf8 tambien se entiende
- Los nul sobrantes desaparecen
- El asterisco de la distro por defecto no es parte del nombre
- Las distros internas de docker no se ofrecen
- Una lista vacia no da distros
- Se leen las dos columnas del catalogo online
- La cabecera traducida tampoco cuela como distro
- Una linea de texto libre no se toma por una distro
- Cada familia de distro busca su gestor primero
- Del listado de binarios se sacan shells gestor y herramientas
- Un interprete que el kernel no ejecuta no se ofrece como repl
- La sonda detecta en sh un binario que no se puede ejecutar
- El repl se lanza con el mismo path con el que se detecto
- El lanzador del repl encuentra el interprete de la carpeta de usuario
- El inventario no lanza un proceso por archivo ni recorre el path de windows
- Una distro que no responde se marca pero no desaparece
- Fuera de windows no hay contexto wsl
- El modo rapido no pide ni catalogo ni detalles
- Si el catalogo online no responde se ofrecen las oficiales
- El json conserva los nombres de la version electron
