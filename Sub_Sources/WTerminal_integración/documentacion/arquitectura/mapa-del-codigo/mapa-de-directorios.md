# WTerminal · Mapa de directorios

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Mapa del código](README.md)

## Mapa de directorios

| Ruta | Contenido y punto de entrada |
|---|---|
| `src/` | Interfaz Svelte 5, xterm.js, estilos y tipos. `main.ts` monta `App.svelte`. |
| `src/components/` | Cada región visual de la ventana. `TerminalPane.svelte` posee la instancia xterm de una pestaña. |
| `src/lib/` | Estado compartido, puente IPC y algoritmos puros de teclado, columnas, tema y render. |
| `src/styles/` | CSS general, paneles y geometría de la terminal. |
| `src-tauri/src/app/` | Estado Rust compartido y funciones Tauri invocables. |
| `src-tauri/src/terminal/` | Pestañas, PTY, shell, protocolos de salida y archivos de sesión. |
| `src-tauri/src/config/` | Preferencias, identidad, rutas, migración, traducción y plugins. |
| `src-tauri/src/environments/` | Detección de shells y sistemas externos. |
| `src-tauri/src/packages/` | Definición, estado y ejecución visible de acciones de instalación. |
| `src-tauri/src/explorer/` | Operaciones y visores de archivos. |
| `src-tauri/src/scripts/` | Escaneo, favoritos y ejecución de scripts. |
| `src-tauri/src/projects/` | Estado de proyectos, repositorios y cliente GitHub. |
| `src-tauri/src/updater/` | Comprobación, autenticación y aplicación de releases. |
| `src-tauri/src/platform/` | Adaptadores Windows/Linux; WebView2, elevación e integración de rutas. |
| `src-tauri/src/infrastructure/` | Ejecución de procesos, PATH y logging. |
| `src-tauri/src/system/` | Información de hardware y virtualización. |
| `src-tauri/locales/` | Un JSON por idioma; mismas claves en todos los catálogos. |
| `windows/`, `linux/` | Construcción y validación nativa o cruzada por sistema. |
| `scripts/` | Utilidades de build, firma, auditoría, contratos y pruebas. |
| `tests/e2e/` | Driver WebView2, escenarios observables y layout. |
| `tests/ui/` | Superficie aislada de la barra de herramientas. |
| `docs/` | Este mapa y auditorías de diseño comparativas. |
| `release/`, `artifacts/` | Salidas de trabajo; no son fuente de verdad del código. |

### Rutas creadas durante la ejecución

Estas rutas salen de `config/paths.rs`; no debe codificarse su valor absoluto
en la UI. El slug cambia entre Windows (`wterminal`) y Linux
(`lterminal`). El E2E usa un directorio de datos aislado solo cuando se
activa `LTERMINAL_E2E_TESTING` con una ruta absoluta.

En ese modo, las pestañas de PowerShell guardan además su historial de
PSReadLine en `e2e-psreadline-history.txt`, dentro de esa carpeta. La orden la
da `session_files::e2e_powershell_history_line` y se aplica dos veces:

- **al arrancar PowerShell**, delante del lector de la primera línea
  (`powershell::prepare_spawn_args`), antes de leer ni teclear nada;
- **al final del inicializador**, para las shells que arrancan con su propio
  `-Command` y no llevan ese lector.

- **Por qué:** con el historial real del usuario, cada prueba lo llenaba de
  órdenes de test. En la build 56 `tab-tools` cayó con la línea muy larga sin
  ejecutar y pasó en cuanto se apartó el historial, así que se le echó la
  culpa. **No era toda la causa:** en la build 58 volvió a caer igual con el
  historial ya aislado (3 líneas). Ver `hidden-enter` y `__wtInputState`.
- **Por qué también al arrancar:** con el desvío solo al final del
  inicializador se colaba la línea `. "init-tab-N.ps1"` que lo carga. Normalmente
  la lee el lector del arranque y no se apunta, pero al cambiar de shell con
  `:shell` a veces la recibía PSReadLine, que la apunta antes de ejecutarla: la
  `focused` de la build 57 dejó una en el historial real.

| Ruta lógica | Contenido | Productor / consumidor |
|---|---|---|
| `USER_DATA_DIR = appData/<slug>` | Raíz persistente de la instalación del usuario | `paths.rs`, todos los módulos de configuración |
| `USER_DATA_DIR/settings.json` | Preferencias y ajustes guardados | `config/preferences.rs`, `settings_get/save/reset` |
| `USER_DATA_DIR/scripts/` | Biblioteca de scripts por defecto | `scripts/scan.rs`, `ScriptsPanel` |
| `USER_DATA_DIR/logs/main.log` | Arranque, PTY, errores y métricas | `infrastructure/logger.rs`, E2E |
| `USER_DATA_DIR/install-actions-cache.json` | Estado conocido por ID de acción | `packages/commands.rs` |
| `USER_DATA_DIR/install-actions-snapshot.json` | Catálogo entero (órdenes incluidas) con esquema, idioma y sello de la build que lo escribió | `packages/commands.rs`; se descarta si cambia el esquema, el idioma o la build (22-11) |
| `LEGACY_USER_DATA_DIR` | Datos antiguos bajo el nombre visible | `config/migration.rs` los migra al slug estable |
| `documents/<nombre de proyectos>` | Carpeta inicial de repositorios descargados | `projects/commands.rs`, ajustable por usuario |
| `temp/<slug>/<pid>/` | Archivos de inicialización, banner y ayuda de esta sesión | `terminal/session_files.rs`; cada proceso usa su PID |
| `release/` | Solo lo que se sube a GitHub: instalador, ZIP desempaquetado, informe y `SHA256SUMS.txt` con sus firmas `.sig`/`.sshsig`; con validaciones pendientes, también `NO-PUBLICAR.txt` | `windows/build.ps1`; la build completa aparta lo demás a `src-tauri/target/dist/release-anterior/` |
| `src-tauri/target/dist/` | Carpeta desempaquetada (`WTerminal-<versión>`), salidas de las builds rápidas (`dev/`, `-dev`) y release anterior apartada | `windows/build.ps1`; ignorada por git |
| Directorio `E2E_CAPTURE_DIR` | Capturas, vídeo, segmentos nativos y frames de checkpoints | `tests/e2e/smoke.mjs` |
| `tests/e2e/fake-ai-tui.mjs` | Simulador de una IA de terminal (como `gh.cmd` para GitHub): caja del ancho que anuncia la PTY, spinner redibujado unas 20 veces por segundo con salida sincronizada, modo en línea o `--alt`, eco de lo escrito y respuesta; anota en `FAKE_AI_REPORT` las columnas y filas que vio. Lo usa el escenario `E2E_AI_TUI_ONLY`. |

La caché de detección acelera la primera pintura, pero `install_refresh`
ejecuta sondas reales y actualiza el estado. Un valor cacheado debe etiquetarse
como tal; que una acción figure en `install-actions-snapshot.json` no demuestra
que el programa siga instalado ni que la tarjeta haya sido vista en vídeo.
`install_refresh` solo se une a una precarga que siga en vuelo; si ya terminó,
detecta de nuevo. Tampoco se queda con la de una precarga que empezó con otra
carpeta propia: la precarga apunta con qué variables y carpetas `bin` de la
carpeta propia empezó (`detection_environment`) y, si al guardar Ajustes
cambiaron, `install_refresh` espera a que termine y vuelve a detectar
(`prefetch_environment_still_valid`). 28-11, VM nueva: la instalación real del
catálogo cambia la carpeta propia nada más arrancar, y «Repetir detección» le
devolvía la precarga hecha con la de fábrica; `pip list` sin el
`PYTHONUSERBASE` nuevo no veía nada y volvía a instalar unos 150 paquetes ya
instalados.

WinGet falla al instante (sin salida) cuando se le lanzan varias consultas a la
vez, así que todas las de la app pasan por `process::winget_probe` /
`winget_run_env`, que las serializan y reintentan una vez ese fallo. El
inventario consulta primero `winget list` y solo si falla los orígenes
`winget`/`msstore`; lo que encuentra cada lista se suma, y la segunda no borra
lo que marcó la primera. Las comprobaciones de familia (`install_check`) reutilizan
durante 60 s las listas de WinGet y los inventarios de ecosistemas (pip, npm,
gem…) de la última pasada; instalar desde el panel o repetir la detección los
invalida. En la pasada completa, un inventario de ecosistema que agota su plazo
se repite una vez. El log registra `Inventario de WinGet`, `Inventario de
ecosistemas`, las acciones sin confirmar por origen (`Catalogo de acciones
preparado`, `Catálogo de Dependencias entregado`) y las familias lentas.

Las sondas `powershell:` del catálogo (AutoHotkey, MSYS2, GHCup, Clink,
PSReadLine, QEMU, VirtualBox, Hyper-V, Virtual Machine Platform y Windows
Sandbox) se resuelven en la pasada completa con **un único**
`powershell.exe` (`batch_powershell_probes`): cada sonda corre en su propio
bloque, su `exit 0`/`exit 1` se convierte en `return` y el proceso escribe
`__wterminal_probe_<n>=<código>`; un error dentro de una sonda cuenta como
`1`, igual que con la sonda suelta. Antes era un proceso por sonda y el mayor
gasto de CPU de la detección al arrancar. Solo se agrupan las sondas cuyo
`exit` es de primer nivel (`powershell_batchable`; un test exige que todas las
del catálogo lo cumplan); si el proceso único falla o agota sus 20 s, cada
sonda vuelve a su proceso individual. La prueba que compara el lote con las
sondas sueltas usa su propio plazo de 120 s, porque compara resultados, no
tiempos. Las sondas van con prioridad baja, y entre las 1100 pruebas en
paralelo de la build, en una VM con virtualización anidada, los 20 s se
agotaban (build 90, 29-11). Las comprobaciones de familia, que traen
pocas acciones, siguen usando la sonda suelta. El log registra `Sondas de
PowerShell agrupadas` con el número de sondas, las resueltas y los ms.

AutoHotkey, Clink, QEMU, VirtualBox y MSYS2 se pueden instalar en cualquier
carpeta (`winget --location`, o la que se elija en su instalador) y entonces
no están en `Program Files` ni en el PATH. Sus sondas, sus órdenes de versión
y las acciones de MSYS2 (pacman, GCC, OCaml) buscan también la carpeta que el
instalador registró en «Aplicaciones instaladas»: las claves `Uninstall` de
HKLM, de su vista de 32 bits y de HKCU, con `InstallLocation` o, si falta, la
carpeta de `DisplayIcon` (macro `registered_install_dirs!` en
`packages/actions.rs`; las claves se leen una vez por proceso y en el proceso
único de sondas las comparten todas). Las pestañas de cmd aplican la misma
regla para encontrar `clink.bat` (`shell_assist::registered_install_dirs`).

MSYS2 mira además su carpeta en la carpeta propia
(`<WTERMINAL_PROGRAMS>\MSYS2.MSYS2`, macro `msys2_roots!`). Sus acciones de
instalar vacían esa caché del registro (`$global:wtUninstallEntries = $null`)
antes de volver a buscar la raíz tras WinGet; si no, seguían viendo la lista de
antes de instalar. 28-11, VM nueva: MSYS2 respetó la carpeta propia y la acción
decía «se instaló, pero no se encontró su raíz». El primer `pacman -Syu` de un
MSYS2 recién instalado actualiza el núcleo y cierra todos sus procesos (también
su bash), así que va en una pasada aparte (`MSYS2_CORE_UPDATE`) y la segunda
termina la instalación.
Se comprobó en la VM con todo el catálogo instalado en `E:\`: sin esto, las
cinco herramientas salían como no instaladas.

---

[← Fronteras y fuentes de verdad](fronteras-y-fuentes-de-verdad.md) · [Inventario del frontend →](inventario-del-frontend.md)
