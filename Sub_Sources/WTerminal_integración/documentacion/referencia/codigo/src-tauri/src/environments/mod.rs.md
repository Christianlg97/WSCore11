# `src-tauri/src/environments/mod.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/environments/mod.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Modelo `Environment`/inventario; detección rápida y completa; selección por defecto. **Lanzadores de pip** (`broken_python_launchers`): IPython, Jupyter y cualquier REPL o IA cuyo `.exe` esté en una carpeta `Scripts` (aider, llm, ShellGPT) solo se ofrecen si `--version` arranca; sin `PYTHONUSERBASE` su `.exe` sigue en el PATH pero Python no encuentra el módulo y la pestaña se cerraba al abrirse.

**Lo que dice el propio archivo:**

> Qué shells/entornos hay disponibles en el sistema del usuario, para poblar
> el selector de entorno y decidir cómo traducir los alias.
>
> Port de `electron/main/shellDetect.js`. Las shells nativas se detectan aquí;
> WSL, Docker, ADB y los intérpretes de lenguajes los aportan `wsl_env`,
> `docker_env`, `android_env` y `language_env`, y `detect_environments` los
> junta todos.

*Rust · 1530 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Transport` | enumeración | Cómo se llega hasta la shell. Determina si las rutas del host valen dentro de ella y si se le pueden pasar archivos de inicialización. |
| `Transport::loads_host_files` | función | Docker, ADB y Wine no llegan a los temporales del host: allí el backend entrega el banner como salida PTY y no carga aliases del host. |
| `ShellKind` | enumeración | La familia de sintaxis de la shell, que decide cómo se escriben sus alias. |
| `ShellKind::from_name` | función | — |
| `SYSTEM_SHELLS_GROUP` | constante | — |
| `Environment` | estructura | — |
| `Environment::loads_host_files` | función | Si esta shell puede leer los temporales que genera la app. |
| `Environment::new` | función | — |
| `is_git_bash_path` | función | Windows incluye varios lanzadores llamados `bash.exe` (WSL antiguo, utilidades de terceros, etc.). Solo una ruta que pertenezca a una instalación real de Git for Windows debe usar el transporte MSYS (`/c/...`). Confundir el lanzador de WSL con Git Bash producía rutas inválidas dentro de Ubuntu, donde el mismo archivo vive bajo `/mnt/c/...`. |
| `git_bash_behind_wsl` | función | El bash de Git, si escribir `bash` en cmd o PowerShell abre otro: con WSL instalado, el de `System32`, que no entiende las rutas `/c/…`. |
| `find_git_bash` | función | — |
| `git_for_windows_root` | función | La carpeta de Git for Windows a la que pertenece un `git.exe` (`<raíz>\cmd`, `<raíz>\bin`, `<raíz>\mingw64\bin` o `<raíz>\ucrt64\bin`, que es donde lo deja Git for Windows 2.56), solo si lo es de verdad: tiene `git-bash.exe` o `cmd\git.exe`. El `git.exe` de MSYS2 (`msys64\usr\bin` o `msys64\ucrt64\bin`) no cuenta: su bash no es Git Bash. |
| `git_bash_in_root` | función | El bash de una carpeta de Git for Windows, si está. |
| `detect_windows_shells` | función | — |
| `NsudoLauncher` | enumeración | Las shells nativas del sistema. No habla con ningún servicio externo, así que es lo bastante rápida para el arranque de la primera ventana. Cómo se abre NSudo, que exige un proceso padre con permisos de administrador. |
| `NsudoLauncher::as_str` | función | — |
| `nsudo_launcher` | función | Elige el lanzador: elevado → directo; si no, gsudo (si está instalado) y después el sudo de Windows solo en modo «en línea» (los otros modos abren otra ventana o no aceptan entrada). |
| `offer_gsudo` | función | Si se ofrece instalar gsudo (14-11, Romen): NSudo está instalado y esta copia no puede abrir sus pestañas (no es administrador, ni hay gsudo ni el sudo de Windows en línea). Nunca en las pruebas E2E: un aviso que no esperan movería la terminal. |
| `current_nsudo_launcher` | función | El lanzador de este equipo y este proceso. |
| `detect_system_shells` | función | — |
| `WSL_UNVERIFIED_SUFFIX` | constante | Sufijo de una distro que no respondió durante la detección. |
| `Inventory` | estructura | Lo que se sabe del sistema además de la lista de entornos. La UI lo usa para el panel de dependencias y para decidir si merece la pena ofrecer arrancar el daemon de Docker. |
| `detect_pkg_manager` | función | El gestor de paquetes del sistema. Una distribución puede tener varios instalados (un Fedora con `apt` de algún contenedor): manda el de la familia que declara os-release, y en un sistema de imagen (ostree, MicroOS) el suyo. La tabla y las reglas están en `system_profile`. |
| `detect_environments` | función | Inventario completo. |
| `detect_environments_without_wsl` | función | Inventario completo salvo WSL. Con varias distros en frío, su sonda detallada tarda cerca de un minuto (medido con siete); publicarla junto al resto dejaba el selector sin lenguajes ni IA todo ese tiempo. El arranque publica primero esto y después la pasada con WSL. |
| `default_env_id` | función | Entorno por defecto al arrancar: cmd.exe en Windows (igual que el .hta original), o la shell activa del usuario (`$SHELL`) en Linux/Mac. |

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/environments/android.rs`](android.rs.md), [`src-tauri/src/environments/docker.rs`](docker.rs.md), [`src-tauri/src/environments/languages.rs`](languages.rs.md), [`src-tauri/src/environments/wsl.rs`](wsl.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/packages/actions.rs`](../packages/actions.rs.md), [`src-tauri/src/packages/system_profile.rs`](../packages/system_profile.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md), [`src-tauri/src/scripts/runners.rs`](../scripts/runners.rs.md), [`src-tauri/src/system/virtualization.rs`](../system/virtualization.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/app/external_open.rs`](../app/external_open.rs.md), [`src-tauri/src/app/open_contract.rs`](../app/open_contract.rs.md), [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/app/run_rule.rs`](../app/run_rule.rs.md), [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/environments/ai.rs`](ai.rs.md), [`src-tauri/src/environments/android.rs`](android.rs.md), [`src-tauri/src/environments/docker.rs`](docker.rs.md), [`src-tauri/src/environments/languages.rs`](languages.rs.md), [`src-tauri/src/packages/aliases.rs`](../packages/aliases.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/packages/ltools.rs`](../packages/ltools.rs.md), [`src-tauri/src/platform/handoff_banner.rs`](../platform/handoff_banner.rs.md), [`src-tauri/src/platform/windows_integration.rs`](../platform/windows_integration.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md), [`src-tauri/src/scripts/launch.rs`](../scripts/launch.rs.md), [`src-tauri/src/scripts/runners.rs`](../scripts/runners.rs.md), [`src-tauri/src/scripts/runners/tests.rs`](../scripts/runners/tests.rs.md), [`src-tauri/src/terminal/aliases.rs`](../terminal/aliases.rs.md), [`src-tauri/src/terminal/console_ui.rs`](../terminal/console_ui.rs.md), [`src-tauri/src/terminal/current_dir.rs`](../terminal/current_dir.rs.md), [`src-tauri/src/terminal/handoff.rs`](../terminal/handoff.rs.md), [`src-tauri/src/terminal/powershell.rs`](../terminal/powershell.rs.md), [`src-tauri/src/terminal/pty.rs`](../terminal/pty.rs.md), [`src-tauri/src/terminal/session_files.rs`](../terminal/session_files.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md), [`src-tauri/src/terminal/shell_paths.rs`](../terminal/shell_paths.rs.md), [`src-tauri/src/terminal/spawn_cwd.rs`](../terminal/spawn_cwd.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)

## Lo que garantizan sus pruebas

21 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Un id repetido se quita y se conserva el primero
- Ipython solo se ofrece si su lanzador arranca
- Los lanzadores de pip se reconocen por nombre o por su carpeta scripts
- Solo una ruta de git for windows es git bash
- Las shells que instala el catalogo estan en el selector
- Nushell en windows se abre en modo seguro de repl
- Git bash tambien en la carpeta propia o junto al git del path
- Nsudo se eleva con gsudo o sudo en linea o se ofrece deshabilitado
- Solo se ofrece gsudo si hay nsudo y no hay forma de abrirlo
- Nsudo descarta alias de windowsapps del usuario
- Fsharp requiere una lista de sdks dotnet no vacia
- Los transportes que no ven el host no cargan archivos
- Sin entornos no hay entorno por defecto
- El entorno por defecto cae al primero si no encuentra el suyo
- En unix manda la shell del usuario
- Fish carga la configuracion pero no ejecuta el saludo lento
- En windows manda cmd
- Powershell permita el inicializador solo en su proceso
- Cmd desactiva autorun al abrir la terminal
- El json del entorno usa los nombres de la version electron
- La deteccion real devuelve al menos una shell

## Textos traducidos

Usa 4 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`env.gsudoNote` · `env.nsudoNeedsAdmin` · `env.nsudoNote` · `env.nsudoThroughHelper`

</details>
