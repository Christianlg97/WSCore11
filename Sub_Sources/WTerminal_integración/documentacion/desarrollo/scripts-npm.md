# WTerminal · Scripts npm

[WTerminal](../../README.md) › [Documentación](../README.md) › [Desarrollo](README.md)

## Scripts npm

Todos se ejecutan desde la raíz del repositorio.

Los scripts del repositorio en `scripts/` sirven para desarrollo, pruebas y
empaquetado; no se instalan ni se muestran como operaciones integradas de la
aplicación. Las operaciones de sistema reutilizables las publica LTools como
catálogo versionado y LTerminal las descubre y ejecuta de forma segura.

| Script | Qué hace |
|---|---|
| `npm start` | Arranca la aplicación en desarrollo (Vite + `cargo run`). |
| `npm run check` | Ciclo completo: versión, metadatos, recursos, arquitectura, documentación, enlaces, fuentes de instalación, catálogo WinGet cuando se ejecuta en Windows, `svelte-check`, formato, análisis estático y pruebas Rust. **Es lo que hay que pasar antes de compilar.** |
| `npm run check:local` | Validación sin red: contratos, documentación, i18n, lógica frontend, restauración de versión tras fallos y pruebas locales. |
| `npm run ci:github` | Ensaya en el PC lo que hará GitHub al subir el commit, en una copia limpia y, lo de Linux, en una Ubuntu de WSL aparte. Ver [La suite GitHub](pruebas/la-suite-github.md). |
| `npm run test:github-suite` | Comprueba esa suite sin ejecutar sus trabajos: opciones, versiones y huellas fijas, y que un fallo no tape los demás. |
| `npm run check:workspace` | Comprueba que las cachés, salidas y directorio temporal se puedan leer y escribir; detecta un `chown`/`chmod` pendiente antes de una build. |
| `npm run check:install-sources` | Sondea 16 fuentes que usa el catálogo (WinGet, Chocolatey, Flathub y los registros de los principales ecosistemas) y distingue una caída de red de un error del código. |
| `npm run check:i18n` | Comprueba la paridad de los 15 catálogos, textos visibles, marcadores dinámicos y fugas de idioma en búsquedas y comandos internos. |
| `npm run check:docs` | Valida los Markdown publicados (README, SECURITY, CONTRIBUTING): enlaces locales, anclas `#…` con el mismo criterio que GitHub y que ninguno enlace carpetas que no se publican (`docs-ia/`, `artifacts/`, `release/`, `dist/`). |
| `npm run check:flows` | Comprueba que el mapa técnico del README nombra cada archivo de código y script, y que los diagramas citan funciones que siguen existiendo. |
| `npm run check:contracts` | Cruza las preferencias Rust/TOML/TypeScript, los comandos internos Rust/Svelte y los recursos nativos Linux/Windows. |
| `npm run test:downloaded-packages` | Prueba `windows/test-downloaded-packages.ps1` sin compilar: un ZIP cuyo programa se abre pasa; uno roto o sin la app hace fallar la build. Solo Windows. |
| `npm run test:frontend-logic` | Ejecuta la lógica pura de idioma, identidad, scroll de terminal y los 20 atajos sin necesitar una ventana. |
| `npm run test:toolbar-layout` | Monta la barra real en Chromium sin ventana y prueba 504 combinaciones de ancho, idioma, controles y favoritos, y que el menú de idioma quepa en la ventana y llegue a su último idioma con scroll (980×640, 980×480 y 1366×768 al 100, 150 y 200 % de interfaz, y 480×270). Preparar el navegador una vez con `npx playwright install chromium --only-shell` (en Linux, añadir `--with-deps`). Guarda mediciones y capturas en un temporal, o en `E2E_CAPTURE_DIR` si se define. |
| `npm run test:ltools-contract` | Comprueba el contrato `ltools-actions-v1`, la validación de plataforma y la integración opcional de LTools; con `LTOOLS_TEST_BINARY` también prueba el CLI real. |
| `npm run test:e2e:ltools` | Ejecuta, contra un binario ya compilado, la E2E optativa de LTools: descubre el catálogo JSON real, abre el selector, fija una acción segura, cierra/reabre la Biblioteca para probar persistencia y verifica el comando canónico. Autodetecta el binario de la release más reciente; `E2E_BINARY` y `LTOOLS_TEST_BINARY` permiten fijarlos explícitamente. Si no hay release de LTools, lo informa como prueba omitida, nunca como éxito falso. |
| `npm run test:cleaner` | Prueba los limpiadores Bash y PowerShell en proyectos temporales; verifica los enlaces, conserva `release/` y descargas externas genéricas, y elimina solo temporales identificados de LTerminal. |
| `npm run test:version-restore` | Fuerza fallos de build y una copia de seguridad ausente; comprueba que no se anuncia éxito y que los cuatro manifiestos quedan byte a byte como estaban al terminar la prueba. |
| `npm run test:e2e-report` | Prueba que el validador acepta una batería E2E completa y rechaza estados fallidos, fases ausentes o una Biblioteca sin el contrato único de LTools. |
| `npm run test:e2e-native-driver` | Comprueba la detección de versión WebView2 y la selección de un Edge WebDriver compatible por build. |
| `npm run e2e` | Ejecuta el smoke WebDriver contra el binario existente indicado por `E2E_BINARY`; no compila. En Windows encuentra el Edge WebDriver compatible con WebView2 en PATH o en la caché de `src-tauri/target/e2e-driver/`; se puede fijar con `TAURI_NATIVE_DRIVER`. `E2E_CAPTURE_VIDEO=1` exige que `ffmpeg` esté disponible y hace fallar la pasada si no produce un MP4 válido. `E2E_SKIP_DEPENDENCY_REFRESH=1` omite solo el refresco completo para aislar pruebas visuales de matriz; la detección se valida aparte con `E2E_DEPENDENCY_AUDIT_ONLY=1`. Esa auditoría y el resto de esperas del E2E a una detección completa llegan hasta quince minutos (180 s fijos se quedaban justos con el anfitrión ocupado; el informe guarda `detectionRetryMs` para ver si empeora); se puede ajustar con `E2E_DEPENDENCY_TIMEOUT_MS` sin cambiar el comportamiento de la aplicación. `E2E_MOUSE_SELECTION_ONLY=1` prueba el arrastre real para seleccionar texto; `E2E_SHELL_MATRIX_ONLY=1` detecta y prueba todos los shells/REPL seguros disponibles; `E2E_DEPENDENCY_AUDIT_ONLY=1` recorre todas las secciones, grupos y acciones y verifica el estado individual `installed`, `absent`, `unknown` o `not-applicable`; desplaza cada tarjeta visible al centro del panel sin pulsar operaciones destructivas. `E2E_FULL_VISUAL_AUDIT=1` añade Ajustes, transiciones 1→2→3→4→1, entradas largas con comillas, `clear`, reflow, barras de progreso y scroll horizontal (las líneas de las sondas de reflow y de secuencia las imprime la propia shell de la pestaña con `type` en Windows o `/bin/sh` fuera, sin arrancar otra PowerShell: su arranque pasó de 15 s mientras la VM de WSL se apagaba o volvía a arrancar, builds 105 y 107); `npm run e2e:dependencies` activa esta cobertura, captura cada acción y genera segmentos de vídeo con la resolución nativa de cada cambio de ventana. La captura solicita 30 FPS por defecto en la auditoría completa (8 FPS en smoke); `E2E_VIDEO_FPS` admite hasta 60 para diagnósticos. El informe distingue la frecuencia solicitada de la efectiva, que puede ser menor bajo carga: para auditar parpadeos breves se debe medir la frecuencia real del MP4 y revisar frames contiguos. Los frames nativos de arranque se conservan como evidencia separada sin mezclarlos en el MP4; también se valida continuidad de origen y se publica la cobertura real, incluida la omisión de NSudo/k9s/Hyprland cuando el host no puede ejecutarlos. `E2E_DEPENDENCY_VISUAL_ACTIONS=0` desactiva solo ese recorrido y `E2E_DEPENDENCY_ACTION_HOLD_MS` ajusta la permanencia de cada tarjeta en el vídeo; `E2E_LANGUAGE_ONLY=1` cambia varios catálogos, valida las anclas traducidas y restaura el idioma automático del sistema; `E2E_LANGUAGE_SWEEP_ONLY=1` (escenario `language-sweep`, suite `nuevas`) pone uno a uno los 15 idiomas, recorre cada pestaña y subpestaña de Ajustes y la ventana, y falla si queda a la vista un texto del catálogo español con otra traducción, una palabra en «-ción» fuera del español, una clave del catálogo o un marcador `{nombre}` sin rellenar; `E2E_PROGRESS_LAYOUT_ONLY=1` simula barras de `update`/`upgrade`, mide el overflow y verifica que el ancho se recupera; `E2E_ADB_REFRESH_ONLY=1` crea un dispositivo ADB falso temporal y valida tres salidas visibles sin resize ni cambios de panel; `E2E_TERMINAL_ONLY_ONLY=1` activa el modo de terminal limpia, comprueba que ocupa la ventana sin overflow, captura el estado y lo recupera con `Ctrl+Shift+M`. `E2E_HORIZONTAL_SEQUENCE_COUNT` permite acotar la sonda de secuencia para diagnósticos locales sin reducir la cobertura por defecto. |
| `npm run e2e:admin` | Ejecuta `windows/e2e-elevated.ps1` desde una PowerShell elevada contra `release\WTerminal-1.0.0\wterminal.exe`. Usa un perfil aislado, comprueba el token administrativo efectivo, el escenario `windows-admin-permissions` (`E2E_WINDOWS_ADMIN_ONLY=1`) con NSudo abierto directo y sin «Reiniciar como administrador», que el ejecutable no lleva `RUNASADMIN` y que AppCompat queda exactamente como estaba. |
| `npm run metadata:sync` | Propaga los datos editados en `src-tauri/config/package-metadata.json` a npm, Cargo y Tauri. |
| `npm run build` | Solo el frontend, con precomprobación de permisos y sincronización de metadatos. `LTERMINAL_SKIP_CHECKS=1` conserva Vite pero omite las sondas externas y `svelte-check`. |
| `npm run build:preview` | Genera un frontend navegable en `dist-preview/` con un backend simulado; no usa Tauri, no abre PTY y no modifica el equipo. |
| `npm run preview` | Sirve `dist-preview/` en `http://127.0.0.1:4173`; si no existe, lo genera automáticamente. Acepta `--port 4174` y `--build` para regenerar antes de servir. Es el preview web funcional, separado de `dist/`. |
| `npm run build:fast` | Atajo multiplataforma para `build` con `LTERMINAL_SKIP_CHECKS=1`; útil durante el desarrollo, no sustituye una release completa. |
| `npm run dist:win` | Ejecuta la release completa de Windows, incluida la batería de herramientas y el E2E WebDriver; comprueba recursos, valida y genera la carpeta desempaquetada, su ZIP y el instalador NSIS (la app en un solo EXE, solo con `windows\build.ps1 -SingleFile`). Ninguno lleva el instalador de WebView2: si falta, lo instala el arranque o el NSIS (para la variante offline, `windows\build.ps1 -WebView2 Offline`). |
| `npm run dist:win:fast` | Build de desarrollo rápida de Windows: usa compilación incremental, omite LTO y conserva símbolos; ejecuta solo el smoke mínimo y salta las comprobaciones previas. No es una release. |
| `npm run dist:win:installer` | Genera el instalador NSIS de Windows (descarga WebView2 solo si falta) y ejecuta la batería ampliada/E2E. |
| `npm run dist:win:validate` | Release completa con `-ReleaseValidation`: además de la batería, vídeo, descargas reales, auditoría del catálogo, instalación real del NSIS (pide UAC y lo desinstala) y las suites extra (`components`, `nuevas`, `intermitentes`, `entornos-opcionales`, `distribution` y `admin-actions`). Solo quedan fuera `destructiva`, `destructiva-tras-reinicio` y `real-install`. |
| `npm run dist:win:quick` | La misma release con `-QuickValidation`: prueba lo mismo sin repetirlo (un solo recorrido completo con vídeo, y prueba corta de lo instalado). |
| `npm run e2e:suite` | Ejecuta suites E2E estandarizadas (`focused`, `full`, `video`, `downloads`, `dependency-audit`, `installer` y, desde el 12-11, `components`: eco, entrada larga, reflujo y marcas con Clink y PSReadLine encendidos, como los tiene el usuario; aún fuera de la release) contra un binario existente y escribe `summary.json`/`summary.md`. |
| `npm run e2e:installer` | Instala de verdad el NSIS indicado (un UAC), lo verifica, ejecuta el E2E sobre lo instalado y lo desinstala. |
| `npm run e2e:suite -- --suite admin-actions --binary <exe>` | **Acciones de administrador de verdad** (`E2E_ADMIN_ACTIONS_ONLY=1`, 05-12; cambia el equipo pero lo deja como estaba; desde el 21-12 la pasa también `-ReleaseValidation`, la última). Con WTerminal SIN elevar y solo en un Windows donde elevar no pregunta (`ConsentPromptBehaviorAdmin=0` o el UAC apagado, como la VM de pruebas; si no, falla diciéndolo en vez de quedarse esperando un UAC que nadie contesta). 1) `gsudo` tecleado en una pestaña de cmd y en una de PowerShell: `net session` sin gsudo no es administrador y con gsudo sí. 2) Cada acción de Dependencias que necesita administrador se pulsa desde su botón, con el aviso «Necesita administrador» a la vista: la orden que la app escribe en la pestaña (la registra como «Accion de instalacion ejecutada», con la pestaña y la orden entera) tiene que llevar gsudo delante, la salida de la orden elevada tiene que llegar a la pestaña (el «Chocolatey v…» o el `RestartNeeded` de la capacidad), sin quejas de permisos, y acabar con ✔. Se pasan todas las actualizaciones (Chocolatey y el kernel de WSL) y, de ida y vuelta, Ant y Maven (Chocolatey): se quitan y se vuelven a poner (o al revés si no estaban), y la comprobación de la herramienta (`install_check`) tiene que verlo. Antes, el cliente SSH: con gsudo se pregunta a Windows el estado de la capacidad `OpenSSH.Client`, y «Desinstalar cliente SSH» tiene que salir si y solo si está instalada (con el OpenSSH de WinGet en el PATH salía igual; ver 9.6). 3) Ninguna acción de administrador queda sin clasificar: lo que no se ejecuta sale con su motivo (activar Hyper-V pide reiniciar y dejó la VM medio rota el 17-11; añadir o quitar una capacidad de Windows deja Windows pendiente de reiniciar, y en la VM añadir OpenSSH.Client tardó 13 min; quitar NSudo, Nim, Scala o Elixir rompería `admin-real` o la matriz de shells; Dart y Gradle son descargas grandes para el mismo camino que Ant y Maven). La carpeta propia es `E2E_ADMIN_ACTIONS_STORE` (o `E2E_REAL_INSTALL_STORE`) o, sin ellas, la de donde ya está Chocolatey, para que lo reinstalado acabe donde estaba. Si `wsl --update` acaba con 403 porque GitHub agotó el cupo de consultas anónimas (60 por hora y la build las gasta; build 130), espera a que se reponga, hasta 65 min, y la repite una vez. Como `real-install`, lo que las actualizaciones cambian en el PATH del usuario se deja (build 130: actualizar Nim añade la carpeta de la versión nueva) y no cuenta como fuga. Deja `acciones-administrador.json` y una captura de cada botón y de cada resultado. |
| `npm run e2e:suite -- --suite real-install --binary <exe>` | **Instalación real del catálogo** (22-11; CAMBIA EL EQUIPO, fuera de toda validación automática): en la app de verdad y con la carpeta propia (`E2E_REAL_INSTALL_STORE`, por defecto `E:\WTerminal\entornos`) pulsa Instalar en todo lo que la detección da por no instalado y Actualizar en lo pendiente, una a una; espera el ✔ o el ✘, guarda la salida y una captura de cada fallo, mira que cada fallo traiga una explicación además de «código de salida» y, al final, que lo instalado se vea instalado en una detección nueva. `E2E_REAL_INSTALL_DRY=1` solo lista, `E2E_REAL_INSTALL_IDS` limita, `E2E_REAL_INSTALL_SKIP` excluye (Visual Studio y el `git pull` de proyectos ya lo están) y se para si C: baja de `E2E_REAL_INSTALL_MIN_FREE_GB` (1,5). Las preguntas de las acciones se contestan solas (`realInstallPrompt`, 28-11: Nushell se quedó esperando el «(s/N)»): mover a la carpeta propia lo que el instalador dejó fuera, «s» de serie (`E2E_REAL_INSTALL_MOVE=n` lo evita); el modelo de `ai-ollama-pull-any`, vacío; cualquier otro «(s/N)» o «[Yn]», y las preguntas de los instaladores de terceros con `-Interactive` (GHCup: `PromptForChoice` «(default is "C")» y «Press enter to accept the default […]»), su valor por defecto. Cada respuesta queda en el informe. De la salida de cada acción la página guarda solo la cola (64 KB por pestaña, `__wtRealTail`): guardar y unir cada 2 s la salida entera de un `cargo install --verbose` llenaba el montón de JavaScript hasta el «Out of Memory» de WebView2 (28-11). Si una acción no acaba, se corta con Ctrl+C, se contesta el «¿Desea terminar el trabajo por lotes (S/N)?» de cmd y se pulsa Intro antes de la siguiente; sin eso, la siguiente se escribía en esa pregunta y tampoco acababa (29-11). Si una acción ya no existe porque otra anterior la instaló como dependencia (en Ubuntu, Gradle trae el JDK y Ant, y el cliente de MariaDB trae `mysql`), cuenta como hecha cuando una detección nueva la ve instalada. Si la prueba corre con el Node.js de WinGet, ese Node.js queda anclado mientras dura (`winget pin`, que «Actualizar todo» respeta) y su «Actualizar» propio no se pulsa. Sin ese anclaje, el instalador de Node.js 26.14.0 cerró a mitad de la pasada todos los `node.exe`, y con ellos la prueba y el orquestador (02-12). El anclaje se quita al terminar (quitarlo necesita red: se reintenta una vez y, si no se puede, se avisa con la orden para quitarlo a mano); uno que ya hubiera puesto el usuario no se toca. Antes de instalar nada se compara el reloj con la cabecera `Date` de archive.ubuntu.com o de microsoft.com: con más de 10 minutos de diferencia se para y lo dice. Tras suspender la VM, su reloj quedó 31 h atrasado (02-12), apt rechazó los índices de Ubuntu («not valid yet») y todas las acciones de WSL fallaron sin culpa del catálogo. Deja `instalacion-real.json`. |
| `npm run e2e:suite -- --suite wsl1 --binary <exe>` | **Distros en WSL1** (23-12; OPCIONAL, no entra en ningún nivel). Sin ella, los E2E omiten WSL si alguna distro está en WSL1, porque su controlador `LXCORE.SYS` tumbó la VM con un pantallazo azul 0x1E. Puede tumbar Windows: guardar antes. Ver [niveles de validación](compilacion-y-distribucion/niveles-de-validacion-windows.md). |
| `npm run e2e:suite -- --suite destructiva --binary <exe>` | **Acciones destructivas** (06-12; OPCIONAL, CAMBIA EL EQUIPO y no entra en ninguna build). Lo que `admin-actions` deja fuera por grande o porque otras suites lo usan: quita y vuelve a poner, desde sus botones y con WTerminal sin elevar, Dart, Gradle, Elixir y Scala (Chocolatey, elevadas con gsudo; NSudo no, porque WinSlim trae el suyo y tras quitar el paquete el panel, con razón, no ofrece ponerlo; Nim tampoco, porque su paquete no quita su carpeta ni su PATH al desinstalarse y `nim` sigue funcionando) y MariaDB, PostgreSQL, R y QEMU (WinGet; OpenVPN no, porque reinstalar su controlador de red puede dejar Windows pendiente de reiniciar). Tras cada paso mira la tarjeta del panel y, tras ponerla, pulsa su «Ver versión», que tiene que acabar con ✔: puesta y utilizable, no solo detectada. Después pulsa «Activar Hyper-V», que deja Windows pendiente de reiniciar. `E2E_DESTRUCTIVE_IDS=a,b` elige las herramientas (`none`, ninguna) y `E2E_DESTRUCTIVE_HYPERV` (`activar`, `comprobar` o vacío) el paso de Hyper-V. **Coste:** ~1 h de descargas e instaladores en la VM y un reinicio; si una reinstalación falla, esa herramienta queda quitada hasta ponerla de nuevo desde el panel. Solo donde elevar no pregunta, como `admin-actions`. Antes de cada instalación con WinGet espera, hasta 3 min, a que acaben los desinstaladores NSIS que siguen solos tras el «Desinstalar» (`Au_.exe`); y si WinGet acaba con ✘ sin escribir nada, la repite una vez (build 130: QEMU, reinstalado encima de su desinstalador). Informe: `acciones-destructivas.json`. |
| `npm run e2e:suite -- --suite destructiva-tras-reinicio --binary <exe>` | **La destructiva, tras el reinicio** (opcional, ~2 min): Hyper-V está activado en Windows, el panel ya no ofrece activarlo y «Comprobar Hyper-V» acaba con ✔. Activado se queda: quitarlo pide otro reinicio. |
| `npm run e2e:suite -- --suite entornos-opcionales --binary <exe>` | **Entornos que el recorrido completo omite** (06-12; opcional, no cambia el equipo). Abre uno a uno gsudo y NSudo (con su sonda: administrador y TrustedInstaller; desde el 14-12 el recorrido completo también los abre donde elevar no pregunta, como en la VM, y solo los omite donde saldría el UAC), los asistentes de IA (arrancan y enseñan algo; no se escribe nada y de ellos no se guarda texto ni captura, porque su pantalla puede llevar la cuenta de quien los usa), los clientes de bases de datos (con o sin servidor: dan su prompt, piden la contraseña o dicen que no conectan, sin colgarse; nunca se escribe una credencial) y k9s sin clúster. Docker solo con `E2E_OPTIONAL_DOCKER=1`; `E2E_OPTIONAL_ENVIRONMENT_IDS=a,b` elige cuáles. **Coste:** ~10 min en la VM (gsudo y NSudo ~10 s cada uno, cada asistente 30–90 s con red, cada base de datos 15–60 s, k9s ~20 s). **Ganancia:** pequeña; gsudo y NSudo ya los abre `admin-real`, y un asistente sin sesión solo puede enseñar su inicio. Informe: `entornos-opcionales.json`. |
| `npm run dev:test` | Bucle rápido para desarrollo: compila con el perfil de Cargo `fast` (release sin LTO e incremental; `target/fast/`) y ejecuta solo lo pedido: `--only` escenarios del catálogo, `--matrix` la matriz de shells con unos entornos, `--rust` tests filtrados, `--js` scripts sueltos, con `--video`, `--repeat N` y `--env CLAVE=valor`. Apaga WSL al empezar y al terminar la tanda (no entre escenarios: cada arranque de WTerminal sondea las distros y forzaría un arranque en frío) y deja `summary.md` en `artifacts/dev-test/`. Con la misma regla que `windows/build.ps1`, si la unidad del temporal tiene menos de 5 GB libres y la de `target` 10 o más, los resultados y el temporal de esa ejecución van junto a `target` (25-11: las capturas de la auditoría del catálogo dejaron C: a 0 MB). `--list` enseña los escenarios. Lo que compila lleva dentro las claves públicas del actualizador, como una release, y deja en `firma/` el manifiesto del binario con sus firmas Ed25519 y SSHSIG verificadas (claves de `--keys-dir` o de la carpeta que recuerda `windows/build.ps1`; sin claves completas avisa y sigue sin firmar, y `--no-sign` lo omite). No sustituye a la build completa. |
| `npm run report:build -- --label <etiqueta>` | **Informe de la versión**, para la release. Lo hacen solas la build por etapas y `windows/build.ps1` cuando pasa suites (23-12; `-NoReport` lo salta). De una pasada de suites cualquiera: `--validation-dir <carpeta de artifacts/release-validation>` (repetible: una pasada posterior sobre el mismo ejecutable sustituye los escenarios que repite, marcados con ↻ y lo que dieron antes) y `--compile-report <e2e-report.json>` (el recorrido de la carpeta y del portable). También en la opción 9 de `build-tools/build.ps1`. Deja en `artifacts/release-report/<etiqueta>/` `WTerminal-<versión>-informe-windows-x64.zip` (en Linux, `LTerminal-<versión>-informe-linux-x86_64.zip`), lo que se publica, y al lado lo que lleva dentro, tal cual: `Informe.html`, una sola página que se abre sin conexión con qué es la versión y qué cubre el informe, las funciones, los ajustes y cada suite explicados, el veredicto, las etapas con sus tiempos, cada prueba con sus capturas, los vídeos con sus marcas de tiempo (se abren desde la página, con el zip extraído), los diagramas de la documentación enteros y los archivos de la release; y la carpeta `Adjuntos/` (capturas, vídeos, informes de cada suite, registros, diagramas y `SHA256SUMS.txt`). Sale solo al terminar cada build (`windows/build-stages.ps1`, también con fallos; `-NoReport` lo salta). Lo explicado viene de una **plantilla** que se rellena a mano: la build pone al día [`documentacion/versiones/<versión>.json`](../versiones/README.md) con lo que puede saber sola (las funciones y los ajustes de la guía de uso, las suites que han corrido), deja como `RELLENAR: …` lo demás, conserva lo ya rellenado y **avisa** de lo que falta. Lo que falta se rellena con preguntas con `npm run report:fill` (abajo). `--solo-pagina` rehace la página (y el zip con ella) tras rellenar sin repetir la build; `--release` mete el zip en `release/` y vuelve a firmar `SHA256SUMS.txt` (se niega con campos por rellenar); una build en verde y firmada lo hace sola al terminar (26-12). No enseña commits ni líneas cambiadas: lo que trae respecto a lo publicado en GitHub (`scripts/release-changes.mjs`) va en el zip, `cambios.json`. Lo firma Darkeiser003 (`--autor`), con coautores si se piden (`--coautor Christianlg97`, o `-ReportCoauthor` en `build-stages.ps1`). `--pipeline-dir` añade las etapas del orquestador de la VM; `--no-zip` y `--no-thumbs` lo aligeran (las miniaturas necesitan ffmpeg). Test: `test:build-report`. |
| `npm run report:fill -- [--label <etiqueta>]` | **Rellenar el informe con preguntas** (20-12). Pregunta campo a campo lo que falta en `documentacion/versiones/<versión>.json`, con su contexto y una sugerencia sacada de la guía cuando la hay: Intro salta, `=` acepta la sugerencia, `-` pone «Nada», `<` vuelve, `q` guarda y sale. `--todo` repasa también lo ya rellenado (para corregir un informe hecho), `--apartado functions` (o `tests`, `news`…) se limita a una parte, `--desde otro.json [--pisar]` trae lo escrito en otro archivo casando por id, `--lista` solo cuenta lo que falta. Con `--label` rehace la página al terminar. Ver [Versiones](../versiones/README.md). |
| `npm run test:windows-shell` | **WTerminal en el Explorador de verdad**: menús del botón derecho, «Abrir con», doble clic, Win+R, `wterminal://` y accesos directos, con cada extensión de la tabla. Registra una WTerminal de prueba con otro nombre y la quita al terminar. Lo pasa la build antes de empaquetar y su resultado va en el informe. Ver [La integración con Windows](pruebas/la-integracion-con-windows.md). |
| `npm run test:runners` | **Cada tipo de archivo, ejecutado de verdad**: el ejemplo de cada extensión con los programas que haya instalados, en cada shell (~2 min con el catálogo entero). `WTERMINAL_RUNNERS_ONLY=nim,go` elige extensiones. Dice cuáles no se han podido probar por falta del programa. |
| `npm run test:elevation` | **«Admin», ejecutado de verdad**: `.ps1`, `.bat`, `.py`, `.sh`, `.vbs` y una orden propia, con espacios en la carpeta, en el nombre y en un argumento, desde cmd, PowerShell y Git Bash. Comprueba los argumentos, los permisos y la carpeta de la consola elevada. Pide permisos de administrador una vez por archivo (18); no entra en la build. |
| `npm run test:e2e-suite` | Comprueba sin abrir la app el catálogo de suites, el ejecutor, su resumen y la comparación de binarios del instalador. |
| `npm run test:dev-test` | Comprueba sin compilar los argumentos de `dev:test`, la búsqueda de escenarios, el binario de cada perfil, que el perfil `fast` sigue siendo release sin LTO, la unidad de los resultados cuando falta sitio y la firma, con claves de usar y tirar. |
| `npm run test:e2e-shell-tools` | Comprueba sin WSL cómo `prepareWslBashWithBlesh` elige la distro del E2E de bash. |
| `npm run dist:win:linux` | Compila desde Linux el ejecutable Windows GNU x64, verifica los binarios nativos y ejecuta el smoke headless de Wine; el smoke GUI/WebView2 es optativo. |
| `npm run dist:win:linux:fast` | Build cruzada Windows GNU x64 rápida para desarrollo; omite las comprobaciones previas y conserva la salida portable para probarla en Wine/Windows. |
| `npm run dist:linux` | Ejecuta la build Linux completa: solicita la versión, valida y genera el AppImage. |
| `npm run dist:linux:fast` | Build de desarrollo rápida de Linux: compilación incremental sin LTO, smoke mínimo y sin comprobaciones previas. No es una release. |

Para una build completa y verificada, con sus comprobaciones previas y su
release comprimida, usar los scripts de `windows/` y `linux/` en vez de estos.
Tauri incrusta `dist/index.html` en el binario; por eso `src-tauri/build.rs`
declara ese archivo como entrada de Cargo. Sin ese enlace, una modificación
exclusivamente Svelte/CSS podía regenerar `dist/` y aun así reutilizar un
ejecutable incremental con el frontend anterior. La comprobación de scripts de
build exige esta dependencia y evita que una prueba aparentemente correcta se
ejecute contra una interfaz desactualizada.

Para repetir solo la prueba visual de selección en Linux sin recompilar, usa una
release existente y un perfil XDG temporal, para que el smoke no lea ni cambie
las preferencias o el portapapeles de tu sesión habitual:

```bash
e2e_profile="$(mktemp -d /tmp/lterminal-e2e.XXXXXX)"
mkdir -p "$e2e_profile/config" "$e2e_profile/data" "$e2e_profile/state" "$e2e_profile/cache"
XDG_CONFIG_HOME="$e2e_profile/config" \
XDG_DATA_HOME="$e2e_profile/data" \
XDG_STATE_HOME="$e2e_profile/state" \
XDG_CACHE_HOME="$e2e_profile/cache" \
E2E_BINARY="$PWD/release/dev/LTerminal-1.0.0-x86_64-dev.AppImage" \
E2E_MOUSE_SELECTION_ONLY=1 npm run e2e
```

Para probar shells y REPL sin ejecutar el resto de la batería, se puede usar el
mismo perfil temporal con `E2E_SHELL_MATRIX_ONLY=1 npm run e2e`. La prueba
descubre las opciones habilitadas en el selector y ejecuta una sonda inocua en
cada shell/REPL con sonda segura disponible; exige ver el eco y el resultado
evaluado en el PTY, registra las herramientas omitidas con su motivo, rechaza
errores del inicializador y restaura el entorno original. No inicia servicios
de bases de datos, contenedores, elevaciones ni dispositivos ADB reales.
`E2E_SHELL_MATRIX_IDS=lang:haskell,lang:scala,lang:haskell,lang:scala` limita
la matriz a esos entornos, en ese orden y con repeticiones, para repetir un
REPL intermitente. `E2E_SKIP_WSL=1` deja fuera todas las distros de WSL en
todas las pruebas, como en un equipo sin WSL, y el informe apunta cada una como
omitida con su motivo (`environment-probe-skipped`). Se usó en la build 68,
cuando la VM se quedó sin hipervisor (17-11). Los REPL de lenguajes tienen 60 s para enseñar su prompt
tras el arranque: los de JVM, .NET, GHC o Julia no pintan nada hasta su banner
y, con la máquina cargada, Scala pasó de 30 s. Un REPL que se cierra solo se
relanza hasta dos veces (otra shell y vuelta, como haría el usuario) y, si
sigue cayéndose, se omite con el motivo. Hay dos casos:
- Elm, con `resource busy (file is locked)` en su caché (antes de abrirlo, la
  prueba quita su caché del REPL si quedó rota: ver
  [Problemas conocidos](../uso/problemas-conocidos/el-repl-de-elm-no-contesta-y-se-queda-al-100-de-cpu.md#9-el-repl-de-elm-no-contesta-y-se-queda-al-100--de-cpu));
- cualquiera que termine con un código de fallo de Windows: 0xC0000374
  (corrupción del heap), 0xC0000005, 0xC00000FD o 0xC0000409. En la larga
  53, `php.exe` 8.5 terminó con 0xC0000374 a mitad de escribir la sonda, con
  la pestaña mostrando bien el aviso.

La matriz da por visible el prompt de una shell cuando reconoce su formato.
Además de las rutas de Windows y POSIX y de `usuario@equipo:ruta$`, acepta los
prompts de fábrica de zsh (`equipo% `, empezando por letra para no confundirlo
con un «100% ») y de fish (`usuario@equipo /ruta> `). Se añadieron en la build
96, la primera con zsh y fish instalados en Ubuntu. Las excepciones por REPL
(Gforth y Groovy esperan solo a la entrada lista) valen también para su versión
de WSL (`wsl:<distro>:lang:<id>`).

La terminal no puede corromper la memoria de otro proceso: es un fallo del
programa. El informe lo apunta como `environment-probe-relaunch` con su
`exitCode`.
`npm run test:e2e-environment-probes` comprueba localmente que los 89 REPL
declarados entre el código y el catálogo tienen una sonda o una omisión segura.

La integración con LTools también se puede probar sin recompilar:

```bash
E2E_BINARY="$PWD/release/dev/LTerminal-1.0.0-x86_64-dev.AppImage" \
LTOOLS_TEST_BINARY="$PWD/../Tools/release/ltools-1.0.0-linux-x86_64-cli.AppImage" \
npm run test:e2e:ltools
```

Esta prueba es optativa porque LTools no es una dependencia de LTerminal. La
release Linux se puede probar aunque el equipo no tenga FUSE montado: el
contrato establece automáticamente `APPIMAGE_EXTRACT_AND_RUN=1` al invocar el
AppImage. En Windows, usa el ejecutable CLI equivalente de la carpeta
`release/`. Si no se indica `E2E_BINARY`, la prueba busca automáticamente una
build local conocida; si no encuentra ninguna, termina como `SKIP` explícito.
Los puertos del driver y de la sonda nativa se reservan dinámicamente para no
colisionar con otra ejecución.
Si se ejecuta dentro de `xvfb-run` desde un escritorio Hyprland, usa
`E2E_SKIP_WINDOW_MANAGER=1`: así se omiten únicamente las comprobaciones del
dispatcher del compositor anfitrión, que no puede controlar la ventana del
display virtual; el resto del smoke sigue siendo obligatorio.

La interfaz no mantiene una lista cerrada: vuelve a leer `ltools-actions-v1`,
acepta los metadatos opcionales `label`, `shortLabel`, `description` y `quick`,
y muestra automáticamente cualquier acción nueva que cumpla las reglas de
seguridad. El usuario puede fijar todas las acciones compatibles que quiera;
no hay un límite artificial de ocho botones y la botonera mantiene su propio
scroll vertical. Las acciones nuevas no rompen la selección guardada y aparecen
en **Configurar…**. Las acciones que requieren un objetivo siguen fuera de esos
botones hasta que exista una interfaz explícita para pedirlo.

Para revisar exclusivamente el espacio horizontal que ocupan las salidas de
instaladores y actualizadores, reutiliza una build existente:

```bash
E2E_BINARY="$PWD/release/dev/LTerminal-1.0.0-x86_64-dev.AppImage" \
E2E_PROGRESS_LAYOUT_ONLY=1 npm run e2e
```

Este escenario no instala ni actualiza nada. Genera una barra corta de
`update`, una barra larga de `upgrade` con retorno de carro, toma capturas de
ambas y limpia después la pantalla. El informe falla si la barra corta crea
overflow, si la larga no lo crea solo por su contenido, o si la terminal no
recupera sus columnas mínimas al terminar.

Para comprobar el refresco de pantalla por el transporte ADB sin conectar un
dispositivo, usa ese mismo perfil con `E2E_ADB_REFRESH_ONLY=1 npm run e2e`. El
smoke antepone un `adb` simulado y aislado al `PATH`, selecciona su dispositivo,
emite tres frames separados y conserva capturas. La prueba falla si no se
repinta la salida o si cambia la geometría del panel durante el flujo.

Las builds normales (`dist:win`, `dist:win:installer` y `dist:linux`) usan el
perfil release comprimido: LTO completo, una unidad de generación y símbolos
eliminados. Para iteraciones de desarrollo están disponibles `-Fast` en
`windows/build.ps1`, `--fast` en `linux/build.sh` y `linux/build-windows.sh`, o
los comandos npm `*:fast`. Ese perfil conserva símbolos, activa compilación
incremental, reduce la optimización y desactiva LTO; por eso termina antes y
pesa más. `--fast` solo cambia la compilación: las pruebas se controlan aparte,
pero los comandos npm rápidos omiten deliberadamente las comprobaciones
previas y la batería ampliada. Antes de publicar hay que ejecutar la build
normal. Los artefactos rápidos quedan en `release/dev/` y llevan el sufijo
`-dev`, para que no se confundan con los publicables.

---

[← Convenciones del código](convenciones.md) · [Compilación y distribución →](compilacion-y-distribucion/README.md)
