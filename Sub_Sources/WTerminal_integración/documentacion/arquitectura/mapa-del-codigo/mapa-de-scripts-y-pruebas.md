# WTerminal · Mapa de scripts y pruebas
[← Builds, E2E y evidencia](builds-e2e-y-evidencia.md) · [Dónde empezar al investigar un síntoma →](donde-empezar-al-investigar-un-sintoma.md)
| `windows/default-terminal-suspend.ps1` | Aparta durante una build la terminal predeterminada de WTerminal y la repone al terminar (lo llaman `windows/build.ps1` y el orquestador de la VM; quien la aparta es quien la repone, y lo apuntado sobrevive a un corte o un reinicio). |
# WTerminal · Mapa de scripts y pruebas

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Mapa del código](README.md)

## Mapa de scripts y pruebas

| Archivos | Función |
|---|---|
| `windows/build.ps1`, `windows/build.bat` | Pipeline Windows: comprobaciones, build, instalador y artefactos portables. Termina con `Write-BuildSummary` (release, pruebas, informes, vídeos, capturas y logs) y guarda las evidencias en `artifacts/builds/`. |
| `windows/build-stages.ps1` | Larga por etapas y reanudable (22-11): comprobación previa opcional, `build.ps1 -FullTests -NoFocusedTests`, una suite cada vez con `run-e2e-suite.mjs` y veredicto; estado en `artifacts\build-stages\<etiqueta>`; reanudación tras reinicio con `-ResumeAfterReboot`. Antes de `video` y `dependency-audit`, que graban vídeo, instala ffmpeg si falta (`Gyan.FFmpeg.Essentials`, como `build.ps1`): la compilación va sin `-VideoTest` y en un Windows limpio las dos fallaban con «spawn ffmpeg ENOENT» (29-11, build 88). |
| `windows/build-stages-resume.ps1` | Al iniciar sesión, relanza la build por etapas que un reinicio dejó a medias (`pendiente.txt`), como mucho dos veces seguidas. |
| `scripts/sign-build.mjs` | Firma una build ya compilada: `SHA256SUMS.txt` de una carpeta o de archivos concretos (paquetes y el zip del informe), con su cabecera `#` de cobertura, firmado con Ed25519 y SSH y verificado; claves como en `dev-test` (`--dir`, `--files`, `--out`, `--keys-dir`). |
| `windows/make-latest.ps1` | La versión «Latest» (21-11): copia una release ya hecha con «Latest» en lugar del número, comprueba antes sus sumas, calcula `SHA256SUMS.txt`, lo firma como la build y deja `LATEST-ORIGEN.txt`; sin cambios no hace nada. `windows/build.ps1 -Latest` la llama al terminar en verde. |
| `tests/e2e/suites.mjs` | Catálogo único de suites E2E y niveles de validación (`-FullTests`, `-ReleaseValidation`). |
| `scripts/run-e2e-suite.mjs` | Ejecuta suites contra un binario y escribe `summary.json`/`summary.md`. |
| `scripts/lib/zip-entry.mjs` | Lee un archivo de dentro de un zip sin extraerlo (directorio central, zip64, deflate): con él el ensamblado y la publicación miran si el `Informe.html` del zip del informe tiene campos por rellenar. `storedZip` hace zips pequeños para las pruebas. |
| `scripts/build-report.mjs` | Informe de la versión (`npm run report:build -- --label <etiqueta>`): un solo zip con nombre por sistema (`WTerminal-<v>-informe-windows-x64.zip`) con dentro `Informe.html` (una página sola, sin nada externo) y `Adjuntos/` (capturas, vídeos, resúmenes e informes de cada suite, registros, diagramas y `SHA256SUMS.txt`); las dos piezas quedan también sueltas en la carpeta del informe para revisarlo. Lee `artifacts/build-stages/<etiqueta>`, `artifacts/release-validation/…-build-<etiqueta>` y, con `--pipeline-dir`, el orquestador de la VM. Pone al día la plantilla `documentacion/versiones/<versión>.json` y avisa de los campos por rellenar; `--solo-pagina` rehace la página tras rellenarla y `--release` la mete en `release/` y vuelve a firmar (se niega con campos por rellenar; si la firma falla, la release se queda como estaba), y una build en verde y firmada lo hace sola. |
| `scripts/build-report-page.html` | La plantilla de esa página: qué es la versión y qué cubre, las funciones, los ajustes y cada suite explicados (de la plantilla rellenada), aviso de plantilla sin terminar, etapas a escala, cada prueba con sus capturas, vídeos que se abren desde la página con sus marcas de tiempo, diagramas enteros con su explicación y los archivos de la release. Los datos van dentro (`<!--DATOS-->`) y los campos por rellenar en `<meta name="wterminal-report-pending">`. |
| `scripts/report-content.mjs` | La plantilla del informe: saca de la guía de uso las funciones, las pestañas de Ajustes y todos los ajustes, y de la build las suites; deja como `RELLENAR: …` lo que solo puede contar una persona, conserva lo ya rellenado por id y cuenta lo que falta. Desde el 20-12 saca también la descripción de cada suite del catálogo, una sugerencia de «para qué sirve» (el primer párrafo de su página de la guía), los ajustes nuevos respecto a lo guardado y el resultado de `test-windows-shell.mjs`; y da a `report-fill.mjs` los campos editables, cómo leer una respuesta y cómo traer lo rellenado de otro informe por id. |
| `scripts/report-fill.mjs` | Relleno semiautomático del informe (20-12, `npm run report:fill`): pregunta campo a campo lo que falta, con su contexto y su sugerencia (Intro salta, `=` acepta la sugerencia, `-` es «Nada», `<` vuelve, `q` sale), guardando tras cada respuesta; `--todo` repasa también lo ya rellenado para corregir un informe hecho, `--apartado` limita a una parte, `--desde otro.json [--pisar]` trae lo escrito en otro archivo (del usuario, de la versión anterior o de una IA), `--lista` solo cuenta lo que falta y `--label` rehace la página al terminar. |
| `scripts/lib/release-coverage.mjs` | Qué cubre una carpeta de release: los nombres de informe por sistema, de qué sistema es cada archivo y la cabecera `#` de `SHA256SUMS.txt` (Windows, Linux o los dos; con informe o sin él). |
| `tests/e2e/run-scenario.mjs` | Lanza un escenario del smoke con informe, log y límite de tiempo; sus capturas y vídeo van a `<id>-captures` junto al informe (`E2E_CAPTURE_DIR`). |
| `tests/e2e/powershell-profile-guard.mjs` | Copia y restauración de los dos `profile.ps1` del usuario: las suites comprueban que no cambian. |
| `tests/e2e/windows-path-guard.mjs` | Copia y restauración exacta del PATH del usuario y del estado de la integración (HKCU). |
| `tests/e2e/default-terminal-guard.mjs` | Copia y restauración exacta de lo que registra la terminal predeterminada (HKCU). La copia queda en disco mientras dura la prueba: si se corta, la siguiente la repone. |
| `tests/e2e/powershell-env.mjs` | Quita el `PSModulePath` heredado de PowerShell 7 (`dropPowerShell7ModulePath`, `windowsPowerShellEnvironment`) para que los `powershell.exe` 5.1 que lanzan las pruebas carguen sus propios módulos. |
| `scripts/test-installer.mjs`, `windows/test-installer-elevated.ps1` | Prueba real del instalador NSIS: instala con un UAC, verifica, E2E sobre lo instalado (con vídeo si la suite `video` va en la misma ejecución), desinstala y lanza la pasada visible. |
| `scripts/capture-installer-pages.ps1` | Pasada visible del instalador y del desinstalador NSIS: se eleva si hace falta, avanza cada página con su botón por defecto (id 1) y guarda una captura PNG por página en la carpeta indicada, más `pages.json`. Marca un programa, comprueba `first-run.json`, el primer arranque y que el desinstalador enseña lo del informe. La lanza `test-installer.mjs` tras la instalación silenciosa, y sus capturas van al informe. |
| `scripts/installer-strings.mjs` | Escribe `src-tauri/windows/installer/strings.nsh`, los textos del instalador en 15 idiomas, desde `src-tauri/locales`. `verify-i18n.mjs` falla si no está al día. |
| `scripts/generate-installer-art.ps1` | Genera `src-tauri/windows/installer/*.bmp` (barra lateral y cabeceras del asistente NSIS) a partir del icono y los colores del tema de fábrica. Se ejecuta a mano si cambian. |
| `scripts/test-e2e-suite.mjs` | Prueba sin app del catálogo de suites, el ejecutor y la comparación de binarios del instalador. |
| `scripts/dev-test.mjs` | `npm run dev:test`: compila con el perfil `fast` (release sin LTO e incremental) y ejecuta solo los escenarios, la matriz limitada, los tests de Rust o los scripts pedidos, con vídeo y repeticiones si se piden; firma lo que compila y resume en `artifacts/dev-test/`. |
| `scripts/test-dev-test.mjs` | Prueba sin compilar los argumentos de `dev:test`, la búsqueda de escenarios, el binario de cada perfil, que `fast` hereda de release y la firma. |
| `scripts/test-e2e-shell-tools.mjs` | Prueba sin WSL la elección de distro del E2E de bash: orden de preferencia, reintentos, distros sin las órdenes de ble.sh y fallos de instalación. |
| `scripts/prepare-e2e-shell-tools.mjs` | Solo para `E2E_SHELL_ASSIST_ONLY`: descarga a `artifacts/e2e-tools` (ignorado por git) Clink portable y el PSReadLine actual con versión y SHA-256 fijados, comprueba la firma de Microsoft de PSReadLine y los reutiliza; el smoke los pone delante en `PATH` y `PSModulePath`. No instala nada. |
| `scripts/test-single-file-portable.mjs` | Prueba sin app del empaquetador del portable de un solo `.exe`: formato, contenido, alteraciones y contrato con `single_file.rs`. |
| `windows/e2e-elevated.ps1` | E2E elevado con UAC en host Windows. |
| `linux/build.sh`, `linux/build-windows.sh` | Build Linux y build cruzada de Windows. |
| `linux/validate-release.sh`, `linux/exercise-host.sh` | Integridad de release y ejercicio del host Linux. |
| `scripts/prebuild.mjs`, `build-frontend.mjs`, `build-fast.mjs` | Precondiciones, bundle UI y ruta rápida de desarrollo. |
| `scripts/create-single-file-portable.mjs`, `finalize-offline-webview2.ps1`, `prepare-conpty.mjs` | Portable EXE único y recursos Windows necesarios. |
| `scripts/create-release-manifest.mjs`, `assemble-release.mjs`, `publish-github-release.mjs`, `sign-release-manifest.mjs`, `sign-release-ssh.mjs`, `update-release-hash.mjs`, `verify-release-artifacts.mjs` | Manifiesto, ensamblado de la release conjunta, subida a GitHub, hash, firmas y verificación de artefactos. |
| `scripts/e2e-native-driver.mjs`, `e2e-environment-probes.mjs`, `run-dependency-audit.mjs` | Driver, sondeos seguros y variante de dependencias. |
| `scripts/audit-video-frames.py`, `extract-video-frames.py`, `create-e2e-contact-sheet.py` | Decodificación de todos los frames, extracción precisa e índice visual de capturas. |
| `tests/e2e/smoke.mjs` | Escenarios E2E, acciones UI, vídeo, capturas e informe estructurado. |
| `tests/e2e/toolbar-layout.mjs`, `tests/e2e/terminal-url-matcher.mjs` | Contratos de geometría y resolución de URL del driver. |
| `tests/e2e/free-port.mjs` | Un puerto libre para tauri-driver al que `fetch` acepte conectarse: Node rechaza unos cuantos (1719, 2049, 6000…) aunque estén libres. |
| `tests/e2e/footer-paint.mjs` | Lee la captura de WebDriver (PNG) y comprueba que el pie de Ajustes se pinta donde lo pone el DOM (raya magenta del escenario `settings-nav`, 07-12). |
| `tests/ui/toolbar.js`, `tests/ui/toolbar.html` | Caso aislado de barra de herramientas y su página de prueba. |
| `scripts/verify-*.mjs` | Contratos estáticos de arquitectura, build, documentación, enlaces, i18n, fuente y reportes. |
| `scripts/test-*.mjs` | Pruebas preventivas y de lógica/build/firmas sin abrir toda la aplicación. |
| `scripts/clean-repository.ps1`, `clean-repository.sh` | Limpieza controlada de salidas. |
| `scripts/preview.mjs`, `build-preview.mjs`, `package-manager.mjs`, `package-scripts.mjs`, `run-rust-tool.mjs` | Preview y ejecución compatible de herramientas. |
| `scripts/probe-windows-tools.ps1`, `wine-gui-smoke.sh`, `patch-appimage-gtk-hook.mjs`, `package-windows-cross.mjs` | Herramientas y adaptaciones de empaquetado por host. |
| `scripts/publish-release-artifact.mjs`, `set-package-version.mjs`, `sync-package-metadata.mjs`, `verify-version.mjs` | Publicación y sincronía de metadatos. |
| `build-tools/build.ps1`, `build-tools/build.sh`, `build-tools/configure-git-signing.sh` | Atajos auxiliares de build y configuración de firma Git. |
| `fuzz/Cargo.toml`, `fuzz/Cargo.lock`, `fuzz/fuzz_targets/github_target.rs` | Crate y caso de fuzzing de destinos GitHub. |

### Índice individual de `scripts/`

Los nombres `verify-*` inspeccionan contratos sin ejecutar la app; los
`test-*` ejercitan lógica o fixtures. Para localizar una condición precisa,
buscar el nombre de la comprobación que imprime cada archivo y luego su
entrada en `package.json`.

| Archivo | Qué examina o produce |
|---|---|
| `scripts/prebuild.mjs` | Precondiciones antes del bundle frontend. |
| `scripts/build-frontend.mjs` | Bundle Vite de la interfaz. |
| `scripts/build-fast.mjs` | Ruta de compilación rápida. |
| `scripts/build-preview.mjs` | Construcción de la vista previa sin backend. |
| `scripts/preview.mjs` | Arranque de la vista previa ya construida. |
| `scripts/package-manager.mjs` | Selección del gestor de paquetes disponible. |
| `scripts/package-scripts.mjs` | Lanzamiento portátil de los scripts de `package.json`. |
| `scripts/run-rust-tool.mjs` | Invocación de Cargo/herramientas Rust con entorno del proyecto. |
| `scripts/prepare-conpty.mjs` | Preparación y verificación del recurso ConPTY. |
| `scripts/build-handoff-proxy.mjs` | Compila `WTerminalHandoffProxy.dll`, el proxy COM del traspaso de consolas (MIDL + MSVC desde `src-tauri/handoff/handoff.idl`); fuera de Windows no hace nada. |
| `scripts/probe-windows-tools.ps1` | Disponibilidad de herramientas Windows para build y prueba. |
| `scripts/test-windows-shell.mjs` | WTerminal en el Explorador de verdad (`npm run test:windows-shell`): pasa las pruebas de `platform/shell_probe/`, da nombre a cada una y deja `artifacts/windows-integration/windows-integration.json` para el informe. Sale con 1 si algo falla. |
| `windows/test-downloaded-packages.ps1`, `scripts/test-downloaded-packages.mjs` | Abre cada paquete de la release con la marca de Internet y Defender activo, como quien lo acaba de descargar, y comprueba que no lo bloquea ni lo borra y que el ejecutable dice quién es su autor; el segundo prueba al primero sin compilar. |
| `scripts/create-single-file-portable.mjs` | Solo con `-SingleFile`: crea el portable de un solo `.exe` (`wterminal.exe` + `conpty.dll`, `OpenConsole.exe`, los avisos y, solo en la variante `-WebView2 Offline`, el instalador de WebView2, tras la imagen PE, con índice JSON y cola `WTPORT01`); `--verify` lo compara con la carpeta unpacked. No es un autoextraíble: arranca con doble clic. La build lo copia solo a una carpeta vacía, pasa el E2E completo con `E2E_EXPECT_SINGLE_FILE=1` (ConPTY desde la caché de runtime) y exige que no deje nada a su lado. |
| `scripts/finalize-offline-webview2.ps1` | Completa recursos offline WebView2 en un artefacto Windows. |
| `scripts/create-release-manifest.mjs` | Inventario de artefactos y hashes de release. `--platforms windows,linux` (de serie los dos) decide qué es obligatorio: zip y setup de Windows y el AppImage de Linux; el `-Portable.exe`, `.deb`, `.rpm` y `.tar.gz` entran si están. |
| `scripts/assemble-release.mjs` | Prepara la carpeta que se sube a GitHub a partir de builds ya validadas: comprueba hashes y firmas de cada origen, rechaza `NO-PUBLICAR.txt`, copia a una carpeta vacía, crea el manifiesto común y lo firma. Ver [Publicar una release](../../desarrollo/compilacion-y-distribucion/publicar-una-release.md#14-publicar-una-release). |
| `scripts/github-suite.mjs` (`npm run ci:github`) | La suite `github`: los mismos trabajos que ejecuta GitHub al subir un commit, sobre una copia limpia de lo que entraría en él. Lo de Windows, con un perfil vacío; lo de Linux, en una Ubuntu de WSL aparte. Fija aquí las versiones de Node, Rust y cada analizador. |
| `scripts/publish-github-release.mjs` (`npm run release:github`) | Sube a GitHub la carpeta ensamblada: vuelve a comprobar hashes, extras, adjuntos obligatorios de la versión de la etiqueta y las dos firmas (solo con las claves públicas); exige sesión de `gh` y la etiqueta en GitHub; crea la release en borrador, sube y comprueba en GitHub nombres y tamaños; nunca reemplaza adjuntos. `--dry-run` no llama a `gh`; `--publish` la publica. |
| `scripts/sign-release-manifest.mjs` | Firma Ed25519 del manifiesto. |
| `scripts/sign-release-ssh.mjs` | Firma OpenSSH del manifiesto. |
| `scripts/lib/ssh-signing.mjs` | Funciones compartidas del formato de firma SSH. |
| `scripts/update-release-hash.mjs` | Actualiza suma publicada tras empaquetado. |
| `scripts/publish-release-artifact.mjs` | Coloca un artefacto verificado en el destino de publicación. |
| `scripts/set-package-version.mjs` | Cambia la versión declarada de los paquetes. |
| `scripts/sync-package-metadata.mjs` | Sincroniza metadatos entre manifiestos. |
| `scripts/patch-appimage-gtk-hook.mjs` | Ajusta integración GTK del AppImage. |
| `scripts/package-windows-cross.mjs` | Empaqueta una build Windows hecha desde otro host. |
| `scripts/wine-gui-smoke.sh` | Prueba de ventana Windows bajo Wine. |
| `scripts/clean-repository.ps1`, `scripts/clean-repository.sh` | Limpieza de salidas de trabajo por host. |
| `scripts/e2e-native-driver.mjs` | Descubre/conecta WebDriver a WebView2 y coordina control nativo. |
| `scripts/e2e-environment-probes.mjs` | Clasifica entornos/acciones que pueden probarse sin efectos reales. |
| `scripts/run-dependency-audit.mjs` | Lanza la auditoría E2E de dependencias. |
| `scripts/audit-video-frames.py` | Decodifica todos los frames y mide negro, quietud y cambios. |
| `scripts/extract-video-frames.py` | Extrae fotogramas concretos de un MP4. |
| `scripts/create-e2e-contact-sheet.py` | Monta una hoja de contacto de capturas E2E. |
| `scripts/verify-architecture.mjs` | Comprueba módulos, recursos y adaptadores de plataforma. |
| `scripts/verify-build-scripts.mjs` | Contratos de los scripts de empaquetado. |
| `scripts/verify-contracts.mjs` | Fronteras y nombres de comandos entre capas. |
| `scripts/verify-docs.mjs` | Existencia de enlaces y rutas locales documentadas. |
| `scripts/verify-flow-documentation.mjs` | Anclas de flujos y cobertura individual de archivos fuente en este mapa. |
| `scripts/generate-docs-reference.mjs` (`npm run docs:reference`) | Genera `documentacion/referencia/codigo/`: una página por archivo fuente con sus funciones, comandos IPC, quién los llama y en qué archivo de Rust acaban. Determinista; `--check` (`npm run check:docs-reference`, dentro de `npm run check`) falla si la referencia no está al día con el código. |
| `scripts/lib/docs.mjs` | Dónde está la documentación para los verificadores: `docsFiles`, `docsFolder` y `docsCorpus` (README raíz más `documentacion/`, sin la referencia generada). |
| `scripts/verify-mermaid.mjs` (`npm run check:diagrams`) | Renderiza cada bloque Mermaid de la documentación con Edge o Chrome sin ventana y Mermaid fijado; falla si alguno no compila. Sin navegador o sin red avisa y sale bien (salvo `--strict`); `--out` guarda los SVG y un resumen, que el informe de build enseña. |
| `scripts/verify-encoding.mjs` | Codificación uniforme de archivos de texto. |
| `scripts/verify-e2e-report.mjs` | Estructura y coherencia del informe E2E. |
| `scripts/verify-fuzzing.mjs` | Configuración de fuzzing. |
| `scripts/verify-github-security.mjs` | Seguridad de workflows y referencias fijadas. |
| `scripts/verify-i18n.mjs` | Claves y catálogos traducidos, textos que siguen en español y textos copiados del inglés. |
| `scripts/i18n-identical-allowlist.json` | Textos revisados que coinciden con el español de verdad, por idioma, y cuántos siguen copiados del inglés en cada uno (esa cifra puede bajar, no subir). |
| `scripts/verify-install-sources.mjs` | Fuentes permitidas de instalación. |
| `scripts/verify-links.mjs` | Destinos HTTP/Git citados por código y docs. |
| `scripts/verify-logic-surface.mjs` | Presencia de guardas de lógica de frontend/backend. |
| `scripts/verify-release-artifacts.mjs` | Estructura, contenido y arquitectura de distribución. |
| `scripts/verify-runtime-assets.mjs` | Recursos que necesita una app compilada. |
| `scripts/verify-test-surface.mjs` | Contratos y escenarios que no deben desaparecer del E2E. |
| `scripts/verify-version.mjs` | Consistencia de versión entre paquetes. |
| `scripts/verify-winget-catalog.mjs` | IDs WinGet del catálogo. |
| `scripts/verify-workspace.mjs` | Rutas y estado mínimo del workspace. |
| `scripts/test-build-menu.mjs` | Opciones del menú de build. |
| `scripts/test-clean-repository.mjs` | Guardas de la limpieza de salidas. |
| `scripts/test-e2e-environment-probes.mjs` | Sondas y clasificación de entornos E2E. |
| `scripts/test-e2e-native-driver.mjs` | Conexión y control del driver nativo. |
| `scripts/test-e2e-report.mjs` | Fixtures válidos e inválidos de informe. |
| `scripts/test-e2e-url-matcher.mjs` | Resolución de URL/puerto de WebView2. |
| `scripts/test-e2e-free-port.mjs` | El puerto del driver: los que rechaza `fetch`, el reintento y una conexión de verdad. |
| `scripts/test-e2e-footer-paint.mjs` | Lectura de PNG con sus cinco filtros y pie en su sitio, pintado en otro sitio o sin pintar. |
| `scripts/test-build-report.mjs` | Firma del informe (autor y coautores), cuál es la publicación más reciente de GitHub y qué se lee del diff: funciones, pruebas, escenarios, contratos, ajustes, acciones, textos y apartados del README; la plantilla (sugerencias, ajustes nuevos, pruebas en el Explorador y que cada una tenga su texto) y el relleno de `report-fill.mjs` (respuestas, apartados, traer de otro archivo sin pisar). |
| `scripts/release-changes.mjs` | Qué trae una versión respecto a lo publicado en GitHub, leído del código: la publicación más reciente, su commit y el diff hasta lo que se compila, por clases de cambio. |
| `scripts/test-frontend-logic.mjs` | Idioma, identidad y atajos. |
| `scripts/test-install-actions-preventive.mjs` | Acciones y sondeos de catálogo. |
| `scripts/test-ltools-contract.mjs` | Contrato de acciones LTools. |
| `scripts/test-ltools-e2e.mjs` | Ejercicio E2E de LTools. |
| `scripts/test-prepare-conpty.mjs` | Integridad del recurso ConPTY preparado. |
| `scripts/test-preventive.mjs` | Guardas de UI/layout y rutas históricas. |
| `scripts/test-preview.mjs` | Generación y arranque de preview. |
| `scripts/test-release-hash.mjs` | Hashes de artefactos. |
| `scripts/test-release-manifest.mjs` | Construcción de manifiesto: los dos sistemas, los paquetes Linux opcionales y los obligatorios que faltan. |
| `scripts/test-assemble-release.mjs` | Ensamblado de la release conjunta con builds de prueba: carpeta limpia, hashes de origen, salida no vacía, `NO-PUBLICAR.txt` y sistemas obligatorios. |
| `scripts/test-github-suite.mjs` | La suite `github` sin ejecutar sus trabajos: opciones, versiones y huellas fijas, que un fallo no tape los demás y que un paso imprescindible pare lo que depende de él. |
| `scripts/test-publish-github-release.mjs` | Subida a GitHub con un `gh` falso (estado en un JSON, sin red): `--dry-run` sin llamadas, borrador con los 7 adjuntos comprobados, release con adjuntos intacta, `--publish`, sin sesión, sin etiqueta, versión equivocada, hash cambiado, archivo de más, `NO-PUBLICAR.txt` y solo Windows. |
| `scripts/test-release-publish.mjs` | Publicación local de artefactos. |
| `scripts/test-release-signature.mjs` | Firma Ed25519. |
| `scripts/test-release-ssh-signature.mjs` | Firma OpenSSH. |
| `scripts/test-toolbar-layout.mjs` | Geometría de barra y pestañas. |
| `scripts/test-version-restore.mjs` | Restauración de metadatos de versión. |
| `scripts/test-windows-cross-release.mjs` | Estructura de la build Windows cruzada. |

---

[← Builds, E2E y evidencia](builds-e2e-y-evidencia.md) · [Dónde empezar al investigar un síntoma →](donde-empezar-al-investigar-un-sintoma.md)
