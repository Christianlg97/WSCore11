# Referencia del código

[Documentación](../../README.md) › Referencia del código

Una página por archivo, **generada del código** con `npm run docs:reference` (y comprobada en `npm run check`: si alguien cambia el código y no la regenera, la comprobación falla). Cada página dice qué es el archivo, qué expone y qué explica cada función, sus comandos IPC y desde dónde los llama la ventana, los eventos, los ajustes que lee, qué usa y quién lo usa, y lo que garantizan sus pruebas.

Para entender cómo encajan las piezas, empieza por la [visión general](../../arquitectura/vision-general.md), el [mapa del código](../../arquitectura/mapa-del-codigo/README.md) y los [flujos](../../flujos/README.md).

**345 archivos, 219.877 líneas, 196 comandos IPC y 1507 pruebas de Rust.**

## `build-tools/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`build.ps1`](build-tools/build.ps1.md) | 871 | — |
| [`build.sh`](build-tools/build.sh.md) | 497 | — |
| [`configure-git-signing.sh`](build-tools/configure-git-signing.sh.md) | 162 | — |

## `linux/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`build-windows.sh`](linux/build-windows.sh.md) | 1029 | Compila la carpeta desempaquetada de Windows desde Linux. |
| [`build.sh`](linux/build.sh.md) | 2235 | Build de LTerminal (Tauri 2 + Rust) para Linux. |
| [`exercise-host.sh`](linux/exercise-host.sh.md) | 151 | — |
| [`validate-release.sh`](linux/validate-release.sh.md) | 63 | — |

## `scripts/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`assemble-release.mjs`](scripts/assemble-release.mjs.md) | 163 | Prepara la carpeta que se sube a GitHub a partir de builds ya validadas: comprueba hashes y firmas de cada origen, rechaza `NO-PUBLICAR.txt`, copia a una carpeta vacía, crea el… |
| [`build-fast.mjs`](scripts/build-fast.mjs.md) | 22 | Ruta de compilación rápida. |
| [`build-frontend.mjs`](scripts/build-frontend.mjs.md) | 35 | Bundle Vite de la interfaz. |
| [`build-handoff-proxy.mjs`](scripts/build-handoff-proxy.mjs.md) | 113 | Compila `WTerminalHandoffProxy.dll`, el proxy COM del traspaso de consolas (MIDL + MSVC desde `src-tauri/handoff/handoff.idl`); fuera de Windows no hace nada. |
| [`build-preview.mjs`](scripts/build-preview.mjs.md) | 22 | Construcción de la vista previa sin backend. |
| [`build-report-page.html`](scripts/build-report-page.html.md) | 633 | La plantilla de esa página: qué es la versión y qué cubre, las funciones, los ajustes y cada suite explicados (de la plantilla rellenada), aviso de plantilla sin terminar,… |
| [`build-report.mjs`](scripts/build-report.mjs.md) | 899 | Informe de la versión (`npm run report:build -- --label <etiqueta>`): un solo zip con nombre por sistema (`WTerminal-<v>-informe-windows-x64.zip`) con dentro `Informe.html`… |
| [`capture-installer-pages.ps1`](scripts/capture-installer-pages.ps1.md) | 452 | Pasada visible del instalador y del desinstalador NSIS: se eleva si hace falta, avanza cada página con su botón por defecto (id 1) y guarda una captura PNG por página en la… |
| [`clean-repository.ps1`](scripts/clean-repository.ps1.md) | 540 | — |
| [`clean-repository.sh`](scripts/clean-repository.sh.md) | 369 | Vista previa por defecto; usa --apply para borrar las salidas conocidas y informes Markdown generados, sin tocar documentación mantenida. |
| [`create-release-manifest.mjs`](scripts/create-release-manifest.mjs.md) | 114 | Inventario de artefactos y hashes de release. `--platforms windows,linux` (de serie los dos) decide qué es obligatorio: zip y setup de Windows y el AppImage de Linux; el… |
| [`create-single-file-portable.mjs`](scripts/create-single-file-portable.mjs.md) | 193 | Solo con `-SingleFile`: crea el portable de un solo `.exe` (`wterminal.exe` + `conpty.dll`, `OpenConsole.exe`, los avisos y, solo en la variante `-WebView2 Offline`, el… |
| [`dev-test.mjs`](scripts/dev-test.mjs.md) | 404 | `npm run dev:test`: compila con el perfil `fast` (release sin LTO e incremental) y ejecuta solo los escenarios, la matriz limitada, los tests de Rust o los scripts pedidos, con… |
| [`e2e-environment-probes.mjs`](scripts/e2e-environment-probes.mjs.md) | 392 | Clasifica entornos/acciones que pueden probarse sin efectos reales. |
| [`e2e-native-driver.mjs`](scripts/e2e-native-driver.mjs.md) | 85 | Descubre/conecta WebDriver a WebView2 y coordina control nativo. |
| [`finalize-offline-webview2.ps1`](scripts/finalize-offline-webview2.ps1.md) | 92 | Completa recursos offline WebView2 en un artefacto Windows. |
| [`generate-docs-reference.mjs`](scripts/generate-docs-reference.mjs.md) | 517 | La referencia del código, generada del propio código: una página por archivo de src/, src-tauri/src/, scripts/, tests/, windows/, linux/ y build-tools/, con lo que es (el mapa… |
| [`generate-installer-art.ps1`](scripts/generate-installer-art.ps1.md) | 78 | Genera `src-tauri/windows/installer/*.bmp` (barra lateral y cabeceras del asistente NSIS) a partir del icono y los colores del tema de fábrica. Se ejecuta a mano si cambian. |
| [`github-suite.mjs`](scripts/github-suite.mjs.md) | 482 | La suite «github»: las mismas pruebas que hace GitHub al subir un commit. Los flujos de .github/workflows solo eligen el equipo y llaman aquí, así que lo que pasa en el PC es… |
| [`installer-strings.mjs`](scripts/installer-strings.mjs.md) | 71 | Escribe `src-tauri/windows/installer/strings.nsh`, los textos del instalador en 15 idiomas, desde `src-tauri/locales`. `verify-i18n.mjs` falla si no está al día. |
| [`package-manager.mjs`](scripts/package-manager.mjs.md) | 27 | Selección del gestor de paquetes disponible. |
| [`package-scripts.mjs`](scripts/package-scripts.mjs.md) | 73 | Lanzamiento portátil de los scripts de `package.json`. |
| [`package-windows-cross.mjs`](scripts/package-windows-cross.mjs.md) | 220 | Empaqueta una build Windows hecha desde otro host. |
| [`patch-appimage-gtk-hook.mjs`](scripts/patch-appimage-gtk-hook.mjs.md) | 71 | Ajusta integración GTK del AppImage. |
| [`prebuild.mjs`](scripts/prebuild.mjs.md) | 40 | Precondiciones antes del bundle frontend. |
| [`prepare-conpty.mjs`](scripts/prepare-conpty.mjs.md) | 320 | Preparación y verificación del recurso ConPTY. |
| [`prepare-e2e-shell-tools.mjs`](scripts/prepare-e2e-shell-tools.mjs.md) | 235 | Solo para `E2E_SHELL_ASSIST_ONLY`: descarga a `artifacts/e2e-tools` (ignorado por git) Clink portable y el PSReadLine actual con versión y SHA-256 fijados, comprueba la firma… |
| [`preview.mjs`](scripts/preview.mjs.md) | 48 | Arranque de la vista previa ya construida. |
| [`probe-windows-tools.ps1`](scripts/probe-windows-tools.ps1.md) | 176 | Disponibilidad de herramientas Windows para build y prueba. |
| [`publish-github-release.mjs`](scripts/publish-github-release.mjs.md) | 227 | Sube a GitHub una release ya ensamblada por `assemble-release.mjs`. No compila ni cambia ningún archivo: 1. comprueba la carpeta: sin `NO-PUBLICAR.txt`, con `SHA256SUMS.txt` y… |
| [`publish-release-artifact.mjs`](scripts/publish-release-artifact.mjs.md) | 62 | Coloca un artefacto verificado en el destino de publicación. |
| [`release-changes.mjs`](scripts/release-changes.mjs.md) | 356 | Qué trae una versión respecto a lo publicado en GitHub, leído del código: la publicación más reciente, su commit y el diff hasta lo que se compila, por clases de cambio. |
| [`report-content.mjs`](scripts/report-content.mjs.md) | 346 | La plantilla del informe: saca de la guía de uso las funciones, las pestañas de Ajustes y todos los ajustes, y de la build las suites; deja como `RELLENAR: …` lo que solo puede… |
| [`report-fill.mjs`](scripts/report-fill.mjs.md) | 186 | Relleno semiautomático del informe (20-12, `npm run report:fill`): pregunta campo a campo lo que falta, con su contexto y su sugerencia (Intro salta, `=` acepta la sugerencia,… |
| [`run-dependency-audit.mjs`](scripts/run-dependency-audit.mjs.md) | 35 | Lanza la auditoría E2E de dependencias. |
| [`run-e2e-suite.mjs`](scripts/run-e2e-suite.mjs.md) | 252 | Ejecuta suites contra un binario y escribe `summary.json`/`summary.md`. |
| [`run-rust-tool.mjs`](scripts/run-rust-tool.mjs.md) | 60 | Invocación de Cargo/herramientas Rust con entorno del proyecto. |
| [`set-package-version.mjs`](scripts/set-package-version.mjs.md) | 55 | Cambia la versión declarada de los paquetes. |
| [`sign-build.mjs`](scripts/sign-build.mjs.md) | 108 | Firma una build ya compilada: `SHA256SUMS.txt` de una carpeta o de archivos concretos (paquetes y el zip del informe), con su cabecera `#` de cobertura, firmado con Ed25519 y… |
| [`sign-release-manifest.mjs`](scripts/sign-release-manifest.mjs.md) | 50 | Firma Ed25519 del manifiesto. |
| [`sign-release-ssh.mjs`](scripts/sign-release-ssh.mjs.md) | 25 | Firma OpenSSH del manifiesto. |
| [`sync-package-metadata.mjs`](scripts/sync-package-metadata.mjs.md) | 188 | Sincroniza metadatos entre manifiestos. |
| [`test-assemble-release.mjs`](scripts/test-assemble-release.mjs.md) | 135 | Ensamblado de la release conjunta con builds de prueba: carpeta limpia, hashes de origen, salida no vacía, `NO-PUBLICAR.txt` y sistemas obligatorios. |
| [`test-build-menu.mjs`](scripts/test-build-menu.mjs.md) | 193 | Opciones del menú de build. |
| [`test-build-report.mjs`](scripts/test-build-report.mjs.md) | 555 | Firma del informe (autor y coautores), cuál es la publicación más reciente de GitHub y qué se lee del diff: funciones, pruebas, escenarios, contratos, ajustes, acciones, textos… |
| [`test-clean-repository.mjs`](scripts/test-clean-repository.mjs.md) | 249 | Guardas de la limpieza de salidas. |
| [`test-dev-test.mjs`](scripts/test-dev-test.mjs.md) | 151 | Prueba sin compilar los argumentos de `dev:test`, la búsqueda de escenarios, el binario de cada perfil, que `fast` hereda de release y la firma. |
| [`test-downloaded-packages.mjs`](scripts/test-downloaded-packages.mjs.md) | 49 | Prueba windows/test-downloaded-packages.ps1 sin compilar nada: un ZIP con un programa que se abre pasa, y un .exe que no lo es, o un ZIP sin la app, no. |
| [`test-e2e-environment-probes.mjs`](scripts/test-e2e-environment-probes.mjs.md) | 239 | Sondas y clasificación de entornos E2E. |
| [`test-e2e-footer-paint.mjs`](scripts/test-e2e-footer-paint.mjs.md) | 90 | Lectura de PNG con sus cinco filtros y pie en su sitio, pintado en otro sitio o sin pintar. |
| [`test-e2e-free-port.mjs`](scripts/test-e2e-free-port.mjs.md) | 33 | El puerto del driver: los que rechaza `fetch`, el reintento y una conexión de verdad. |
| [`test-e2e-native-driver.mjs`](scripts/test-e2e-native-driver.mjs.md) | 27 | Conexión y control del driver nativo. |
| [`test-e2e-report.mjs`](scripts/test-e2e-report.mjs.md) | 937 | Fixtures válidos e inválidos de informe. |
| [`test-e2e-shell-tools.mjs`](scripts/test-e2e-shell-tools.mjs.md) | 102 | Prueba sin WSL la elección de distro del E2E de bash: orden de preferencia, reintentos, distros sin las órdenes de ble.sh y fallos de instalación. |
| [`test-e2e-suite.mjs`](scripts/test-e2e-suite.mjs.md) | 188 | Prueba sin app del catálogo de suites, el ejecutor y la comparación de binarios del instalador. |
| [`test-e2e-url-matcher.mjs`](scripts/test-e2e-url-matcher.mjs.md) | 30 | Resolución de URL/puerto de WebView2. |
| [`test-frontend-logic.mjs`](scripts/test-frontend-logic.mjs.md) | 3079 | Idioma, identidad y atajos. |
| [`test-github-suite.mjs`](scripts/test-github-suite.mjs.md) | 49 | La suite `github` sin ejecutar sus trabajos: opciones, versiones y huellas fijas, que un fallo no tape los demás y que un paso imprescindible pare lo que depende de él. |
| [`test-install-actions-preventive.mjs`](scripts/test-install-actions-preventive.mjs.md) | 245 | Acciones y sondeos de catálogo. |
| [`test-installer.mjs`](scripts/test-installer.mjs.md) | 374 | Prueba real del instalador NSIS de Windows (cambia el equipo y lo deja como estaba). Uso: node scripts/test-installer.mjs --installer release/WTerminal-X-x64-setup.exe… |
| [`test-ltools-contract.mjs`](scripts/test-ltools-contract.mjs.md) | 147 | Contrato de acciones LTools. |
| [`test-ltools-e2e.mjs`](scripts/test-ltools-e2e.mjs.md) | 91 | Ejercicio E2E de LTools. |
| [`test-prepare-conpty.mjs`](scripts/test-prepare-conpty.mjs.md) | 133 | Integridad del recurso ConPTY preparado. |
| [`test-preventive.mjs`](scripts/test-preventive.mjs.md) | 224 | Guardas de UI/layout y rutas históricas. |
| [`test-preview.mjs`](scripts/test-preview.mjs.md) | 56 | Generación y arranque de preview. |
| [`test-publish-github-release.mjs`](scripts/test-publish-github-release.mjs.md) | 178 | Subida a GitHub con un `gh` falso (estado en un JSON, sin red): `--dry-run` sin llamadas, borrador con los 7 adjuntos comprobados, release con adjuntos intacta, `--publish`,… |
| [`test-release-hash.mjs`](scripts/test-release-hash.mjs.md) | 70 | Hashes de artefactos. |
| [`test-release-manifest.mjs`](scripts/test-release-manifest.mjs.md) | 106 | Construcción de manifiesto: los dos sistemas, los paquetes Linux opcionales y los obligatorios que faltan. |
| [`test-release-publish.mjs`](scripts/test-release-publish.mjs.md) | 89 | Publicación local de artefactos. |
| [`test-release-signature.mjs`](scripts/test-release-signature.mjs.md) | 49 | Firma Ed25519. |
| [`test-release-ssh-signature.mjs`](scripts/test-release-ssh-signature.mjs.md) | 65 | Firma OpenSSH. |
| [`test-single-file-portable.mjs`](scripts/test-single-file-portable.mjs.md) | 89 | Prueba sin app del empaquetador del portable de un solo `.exe`: formato, contenido, alteraciones y contrato con `single_file.rs`. |
| [`test-toolbar-layout.mjs`](scripts/test-toolbar-layout.mjs.md) | 131 | Geometría de barra y pestañas. |
| [`test-version-restore.mjs`](scripts/test-version-restore.mjs.md) | 142 | Restauración de metadatos de versión. |
| [`test-windows-cross-release.mjs`](scripts/test-windows-cross-release.mjs.md) | 88 | Estructura de la build Windows cruzada. |
| [`test-windows-shell.mjs`](scripts/test-windows-shell.mjs.md) | 117 | WTerminal en el Explorador de verdad (`npm run test:windows-shell`): pasa las pruebas de `platform/shell_probe/`, da nombre a cada una y deja… |
| [`update-release-hash.mjs`](scripts/update-release-hash.mjs.md) | 61 | Actualiza suma publicada tras empaquetado. |
| [`verify-architecture.mjs`](scripts/verify-architecture.mjs.md) | 77 | Comprueba módulos, recursos y adaptadores de plataforma. |
| [`verify-build-scripts.mjs`](scripts/verify-build-scripts.mjs.md) | 413 | Contratos de los scripts de empaquetado. |
| [`verify-contracts.mjs`](scripts/verify-contracts.mjs.md) | 84 | Fronteras y nombres de comandos entre capas. |
| [`verify-docs.mjs`](scripts/verify-docs.mjs.md) | 118 | Existencia de enlaces y rutas locales documentadas. |
| [`verify-e2e-report.mjs`](scripts/verify-e2e-report.mjs.md) | 1041 | Estructura y coherencia del informe E2E. |
| [`verify-encoding.mjs`](scripts/verify-encoding.mjs.md) | 87 | Codificación uniforme de archivos de texto. |
| [`verify-flow-documentation.mjs`](scripts/verify-flow-documentation.mjs.md) | 323 | Anclas de flujos y cobertura individual de archivos fuente en este mapa. |
| [`verify-fuzzing.mjs`](scripts/verify-fuzzing.mjs.md) | 61 | Configuración de fuzzing. |
| [`verify-github-security.mjs`](scripts/verify-github-security.mjs.md) | 319 | Seguridad de workflows y referencias fijadas. |
| [`verify-i18n.mjs`](scripts/verify-i18n.mjs.md) | 477 | Claves y catálogos traducidos, textos que siguen en español y textos copiados del inglés. |
| [`verify-install-sources.mjs`](scripts/verify-install-sources.mjs.md) | 96 | Fuentes permitidas de instalación. |
| [`verify-links.mjs`](scripts/verify-links.mjs.md) | 296 | Destinos HTTP/Git citados por código y docs. |
| [`verify-logic-surface.mjs`](scripts/verify-logic-surface.mjs.md) | 146 | Presencia de guardas de lógica de frontend/backend. |
| [`verify-mermaid.mjs`](scripts/verify-mermaid.mjs.md) | 178 | Los diagramas de la documentación se escriben a mano, pero que se dibujen se comprueba solo (13-12): cada bloque ```mermaid de README.md y de documentacion/ se renderiza con… |
| [`verify-release-artifacts.mjs`](scripts/verify-release-artifacts.mjs.md) | 129 | Estructura, contenido y arquitectura de distribución. |
| [`verify-runtime-assets.mjs`](scripts/verify-runtime-assets.mjs.md) | 147 | Recursos que necesita una app compilada. |
| [`verify-test-surface.mjs`](scripts/verify-test-surface.mjs.md) | 1823 | Contratos y escenarios que no deben desaparecer del E2E. |
| [`verify-version.mjs`](scripts/verify-version.mjs.md) | 39 | Consistencia de versión entre paquetes. |
| [`verify-winget-catalog.mjs`](scripts/verify-winget-catalog.mjs.md) | 119 | IDs WinGet del catálogo. |
| [`verify-workspace.mjs`](scripts/verify-workspace.mjs.md) | 88 | Rutas y estado mínimo del workspace. |
| [`wine-gui-smoke.sh`](scripts/wine-gui-smoke.sh.md) | 102 | Prueba de ventana Windows bajo Wine. |

## `scripts/lib/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`docs.mjs`](scripts/lib/docs.mjs.md) | 40 | Dónde está la documentación para los verificadores: `docsFiles`, `docsFolder` y `docsCorpus` (README raíz más `documentacion/`, sin la referencia generada). |
| [`release-coverage.mjs`](scripts/lib/release-coverage.mjs.md) | 92 | Qué cubre una carpeta de release: los nombres de informe por sistema, de qué sistema es cada archivo y la cabecera `#` de `SHA256SUMS.txt` (Windows, Linux o los dos; con… |
| [`ssh-signing.mjs`](scripts/lib/ssh-signing.mjs.md) | 169 | Funciones compartidas del formato de firma SSH. |
| [`zip-entry.mjs`](scripts/lib/zip-entry.mjs.md) | 153 | Lee un archivo de dentro de un zip sin extraerlo (directorio central, zip64, deflate): con él el ensamblado y la publicación miran si el `Informe.html` del zip del informe… |

## `src/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`App.svelte`](src/App.svelte.md) | 2738 | Raíz y composición; registra una vez listeners PTY, colas de salida, atajos, avisos de actualización y carga inicial. Monta los paneles bajo demanda. `runAppAction` es el único… |
| [`PreviewApp.svelte`](src/PreviewApp.svelte.md) | 200 | Vista aislada para la comprobación de estilos sin arrancar Tauri. |
| [`main.ts`](src/main.ts.md) | 20 | Decide entre interfaz normal y preview; monta Svelte sobre `#app` e instala el filtro del menú del navegador. |

## `src-tauri/src/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`lib.rs`](src-tauri/src/lib.rs.md) | 1054 | Migra datos, prepara PATH/estado, construye Tauri, registra IPC y crea la primera pestaña en `setup`. Antes de todo instala un runtime asíncrono propio… |
| [`main.rs`](src-tauri/src/main.rs.md) | 8 | Llama a `lib::run()`. |

## `src-tauri/src/app/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`agent_control.rs`](src-tauri/src/app/agent_control.rs.md) | 500 | `wterminal --ctl <orden>` (14-11): las IA que lanza WTerminal lo manejan. **`open`:** al lanzar la primera IA, una tubería (en Linux, un socket) que solo puede abrir el propio… |
| [`commands.rs`](src-tauri/src/app/commands.rs.md) | 1611 | IPC de pestañas, PTY, entorno, ajustes, perfil, información y telemetría. |
| [`external_open.rs`](src-tauri/src/app/external_open.rs.md) | 949 | Quién atiende el contrato (11-12). **Cliente** (`dispatch`, en `run` antes de la ventana): manda la petición a la WTerminal abierta y sale, o abre la ventana con ella;… |
| [`mod.rs`](src-tauri/src/app/mod.rs.md) | 12 | Declara módulos de aplicación. |
| [`open_contract.rs`](src-tauri/src/app/open_contract.rs.md) | 1652 | El contrato público, puro (11-12): `OpenRequest`, `AdoptRequest`, las líneas JSON de la tubería (`ControlRequest`, `ControlResponse` con `v`, `code`, `tabId`, `window`, `pid`,… |
| [`panel_commands.rs`](src-tauri/src/app/panel_commands.rs.md) | 1417 | IPC de Biblioteca y Explorador; valida rutas visibles y escribe comandos en la pestaña. |
| [`profile_parts.rs`](src-tauri/src/app/profile_parts.rs.md) | 702 | Las partes de un perfil portable (schemaVersion 2): ajustes (subconjunto y parche), programas, proyectos (`merge_projects`), Biblioteca (`collect_library`/`restore_library`,… |
| [`run_rule.rs`](src-tauri/src/app/run_rule.rs.md) | 406 | Con qué orden se ejecuta un archivo (`RunRule`), igual en el panel, en el Explorador y en `wterminal run`: la del usuario (`scriptRunCommands`), la de su fila de `runners.rs` o… |
| [`startup.rs`](src-tauri/src/app/startup.rs.md) | 251 | El turno para abrir la ventana cuando arrancan varias WTerminal a la vez (`take_turn`: comparten el proceso de WebView2). Lo que se hace después de enseñar la ventana, en un… |
| [`state.rs`](src-tauri/src/app/state.rs.md) | 838 | `AppState`, `TabManager`, inventario de entornos y caché de catálogo; arranca detección completa en segundo plano. |

## `src-tauri/src/config/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`i18n.rs`](src-tauri/src/config/i18n.rs.md) | 443 | Catálogos y traductor backend. |
| [`identity.rs`](src-tauri/src/config/identity.rs.md) | 81 | Nombre WTerminal/LTerminal y metadatos por plataforma. |
| [`install_dir.rs`](src-tauri/src/config/install_dir.rs.md) | 127 | Determina ubicación instalada y portable. |
| [`migration.rs`](src-tauri/src/config/migration.rs.md) | 227 | Traslada datos de ubicaciones anteriores al slug estable. |
| [`mod.rs`](src-tauri/src/config/mod.rs.md) | 19 | Reexporta módulos de configuración. |
| [`paths.rs`](src-tauri/src/config/paths.rs.md) | 198 | Directorios de datos, caché, logs y perfiles. |
| [`plugins.rs`](src-tauri/src/config/plugins.rs.md) | 350 | Inventario y operaciones del sistema de plugins. |
| [`preferences.rs`](src-tauri/src/config/preferences.rs.md) | 3310 | Esquema, defaults, validación y persistencia de preferencias. Temas: `effective_palette` y `NEUTRAL_THEME_ID`, temas propios (`CustomTheme`, como mucho 24, ids `custom-…`),… |
| [`programs.rs`](src-tauri/src/config/programs.rs.md) | 1721 | Pestaña Programas (22-11): cmd (`PROMPT`, `Command Processor`), PowerShell 5 y 7 (bloque «WTerminal» en `profile.ps1`) y Git (`git config --global`);… |
| [`programs_catalog.rs`](src-tauri/src/config/programs_catalog.rs.md) | 450 | El catálogo de ajustes de los programas y el criterio con el que entran (27-12): lo que se suma a los de siempre y los programas que solo están aquí. Un id en mayúsculas es una… |
| [`programs_more.rs`](src-tauri/src/config/programs_more.rs.md) | 1165 | Más programas de esa pestaña: Git Bash (`.bashrc`/`.inputrc`), npm, pip, WinGet (`settings.json` con copia), Python y Node (variables de usuario), Claude Code y Gemini CLI… |
| [`regenerable.rs`](src-tauri/src/config/regenerable.rs.md) | 274 | Limpieza de lo que se puede volver a generar (24-11): cachés de la carpeta propia (`clearable_cache_paths`), descargas del panel (`clearable_category_dir`, solo si la carpeta… |
| [`settings.rs`](src-tauri/src/config/settings.rs.md) | 331 | Lectura/escritura de configuración de aplicación. |
| [`single_file.rs`](src-tauri/src/config/single_file.rs.md) | 705 | Portable de un solo `.exe`: lee los archivos añadidos tras la imagen PE (respetando una firma Authenticode posterior), coloca `conpty.dll`/`OpenConsole.exe` en… |
| [`skins.rs`](src-tauri/src/config/skins.rs.md) | 1084 | Temas instalables (`.wterminal-theme`): valida el archivo entero, lo guarda, retira y exporta, y lleva los de ejemplo. |
| [`store_adopt.rs`](src-tauri/src/config/store_adopt.rs.md) | 1916 | «Traer lo ya instalado» a la carpeta propia: vista previa con el espacio de cada cosa, copia sin tocar el original (`copy_tree` + `verify_copy`), diario en `store-journal.json`… |
| [`toolchain_store.rs`](src-tauri/src/config/toolchain_store.rs.md) | 3230 | Carpeta propia (`%LOCALAPPDATA%\WTerminal\entornos`) por categorías (`Category`: cachés, descargas del panel, modelos de IA, herramientas nuevas, historial de los REPL;… |

## `src-tauri/src/environments/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`agent_chat.rs`](src-tauri/src/environments/agent_chat.rs.md) | 3328 | Backend del chat lateral con los agentes. **Sesiones propias (24-11):** `with_native_session` añade a Claude Code `--session-id`/`--resume` y pasa Codex a `exec resume <id> -`… |
| [`agent_chat_history.rs`](src-tauri/src/environments/agent_chat_history.rs.md) | 621 | Historial de los chats (23-11). Un archivo por conversación en `agent-chats/<id>.json` dentro de la carpeta de datos, y `agent-chats/session.json` con los chats abiertos y el… |
| [`agent_guide.rs`](src-tauri/src/environments/agent_guide.rs.md) | 1710 | La guía de WTerminal para los agentes de IA (14-11), solo en el código: los principios («primero WTerminal», con su porqué), cómo proponer desde el chat, la tabla de tareas y… |
| [`ai.rs`](src-tauri/src/environments/ai.rs.md) | 496 | Entornos de IA: CLIs de asistentes detectadas en el PATH (y Claude Code fuera de él, ver `path_env`), con `cli_args` para abrir en modo chat las que lo necesitan (`llm chat`,… |
| [`ai_cli_defaults.rs`](src-tauri/src/environments/ai_cli_defaults.rs.md) | 71 | (Llegan también a lo que lanza el chat: `hidden_command` añade el entorno base desde el 13-11.) Valores por defecto de sistema para Gemini CLI y Qwen Code… |
| [`ai_keys.rs`](src-tauri/src/environments/ai_keys.rs.md) | 669 | Clave de API de las IA que leen su clave de una variable de entorno: Grok (`GROK_API_KEY`), Codex, mods, ShellGPT, llm y aider (`OPENAI_API_KEY`), Gemini (`GEMINI_API_KEY`) y… |
| [`android.rs`](src-tauri/src/environments/android.rs.md) | 366 | Dispositivos y transporte ADB. |
| [`docker.rs`](src-tauri/src/environments/docker.rs.md) | 366 | Contenedores y disponibilidad de Docker. |
| [`languages.rs`](src-tauri/src/environments/languages.rs.md) | 739 | REPL y herramientas de lenguajes. Los de WSL (`detect_wsl_language_environments`) se lanzan con `wsl::repl_launch_args` y solo con las herramientas que se pueden ejecutar… |
| [`mod.rs`](src-tauri/src/environments/mod.rs.md) | 1530 | Modelo `Environment`/inventario; detección rápida y completa; selección por defecto. **Lanzadores de pip** (`broken_python_launchers`): IPython, Jupyter y cualquier REPL o IA… |
| [`wsl.rs`](src-tauri/src/environments/wsl.rs.md) | 1606 | Estado de WSL y distribuciones: sonda rápida (`printenv SHELL`, 15 s y un reintento para la VM en frío) y, al abrir Dependencias, inventario detallado con `LISTING_SCRIPT` (sin… |

## `src-tauri/src/explorer/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`files.rs`](src-tauri/src/explorer/files.rs.md) | 1038 | Listado y operaciones de archivo con validación. |
| [`mod.rs`](src-tauri/src/explorer/mod.rs.md) | 7 | Declara explorador y reexporta papelera. |
| [`viewers.rs`](src-tauri/src/explorer/viewers.rs.md) | 589 | Selección de visores para abrir un archivo. |

## `src-tauri/src/infrastructure/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`logger.rs`](src-tauri/src/infrastructure/logger.rs.md) | 282 | Eventos y métricas estructurados en `main.log`. |
| [`mod.rs`](src-tauri/src/infrastructure/mod.rs.md) | 7 | Módulos de infraestructura compartida. |
| [`path_env.rs`](src-tauri/src/infrastructure/path_env.rs.md) | 704 | PATH combinado y refresco desde el sistema. `is_tool_installed` descarta los lanzadores `.bat`/`.cmd` sencillos cuyo intérprete ya no existe (p. ej. los de RubyGems tras… |
| [`process.rs`](src-tauri/src/infrastructure/process.rs.md) | 1281 | Lanzamiento, captura y timeout de procesos externos. `run_with_timeout_env` vacía stdout/stderr en hilos aparte (`drain_in_background`) mientras espera: leer solo al terminar… |

## `src-tauri/src/packages/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`actions.rs`](src-tauri/src/packages/actions.rs.md) | 11304 | Construye el catálogo de acciones por plataforma, familia, gestor y comando. |
| [`aliases.rs`](src-tauri/src/packages/aliases.rs.md) | 618 | Nombres equivalentes de herramientas/paquetes. |
| [`command_not_found.rs`](src-tauri/src/packages/command_not_found.rs.md) | 403 | Sugiere herramienta al fallar un comando. |
| [`commands.rs`](src-tauri/src/packages/commands.rs.md) | 5177 | IPC de catálogo/sondas/refresco/ejecución, instantáneas y caché de estados. `install_run` ejecuta la acción de la última lista del panel y, si una comprobación posterior la… |
| [`descriptions.rs`](src-tauri/src/packages/descriptions.rs.md) | 414 | Descripciones legibles de acciones. |
| [`ltools.rs`](src-tauri/src/packages/ltools.rs.md) | 1320 | Catálogo y ejecución de acciones LTools (`ltools-actions-v1` de `wtools-cli.exe actions list --format json`). Tolerante a versiones nuevas de Tools: ignora campos desconocidos,… |
| [`mod.rs`](src-tauri/src/packages/mod.rs.md) | 11 | Declara módulos de paquetes. |
| [`program_paths.rs`](src-tauri/src/packages/program_paths.rs.md) | 526 | Programas que su instalador deja fuera del PATH (MariaDB, PostgreSQL, R, OpenVPN, QEMU, MySQL, Make, Maxima, SWI-Prolog, 7-Zip, SuperCollider, el `sh` de Git): los busca por la… |
| [`system_profile.rs`](src-tauri/src/packages/system_profile.rs.md) | 618 | Cómo se instala en un Linux que no se conoce: la tabla de gestores como datos (`LINUX_MANAGERS`: apt, dnf, pacman, zypper, apk, xbps, emerge, eopkg, yum, rpm-ostree,… |

## `src-tauri/src/packages/actions/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`updates.rs`](src-tauri/src/packages/actions/updates.rs.md) | 759 | «Actualizaciones» por origen (WinGet, Microsoft Store, Chocolatey, GitHub y webs oficiales, lenguajes; en Linux y macOS el sistema, AUR, Flatpak, Snap, Mac App Store) y… |

## `src-tauri/src/platform/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`default_terminal.rs`](src-tauri/src/platform/default_terminal.rs.md) | 1196 | WTerminal como terminal predeterminada de Windows (15-12): registra en HKCU (y en HKLM para las consolas de administrador, con UAC) el servidor de traspaso, su proxy COM y… |
| [`desktop_entry.rs`](src-tauri/src/platform/desktop_entry.rs.md) | 177 | Linux (17-11): «Abrir con LTerminal» en el gestor de archivos, una entrada de escritorio del usuario con `MimeType=inode/directory` en `~/.local/share/applications` que lanza… |
| [`explorer_menus.rs`](src-tauri/src/platform/explorer_menus.rs.md) | 417 | «Abrir WTerminal aquí» (también como administrador) en carpetas y discos, «Abrir con WTerminal» en cualquier archivo, `wterminal://` y los nombres de Win+R. |
| [`first_run.rs`](src-tauri/src/platform/first_run.rs.md) | 1395 | Une el instalador modular con la app: aplica una vez por usuario lo elegido en la página de componentes (`first-run.json`: integración, ajustes y programas); en una copia sin… |
| [`handoff_banner.rs`](src-tauri/src/platform/handoff_banner.rs.md) | 1342 | El banner en las consolas traspasadas: qué ejecutables son shells y cómo se escribe en su consola antes de su primera línea, sin tocar sus archivos de arranque. |
| [`mod.rs`](src-tauri/src/platform/mod.rs.md) | 137 | Selección de implementación de host por sistema. |
| [`path_integration.rs`](src-tauri/src/platform/path_integration.rs.md) | 1435 | Integración del ejecutable en PATH (HKCU). Ajustes bloquea la casilla mientras se aplica: dos escrituras cruzadas dejaban entradas sueltas. El E2E guarda y repone una copia… |
| [`recycle.rs`](src-tauri/src/platform/recycle.rs.md) | 191 | Envío a papelera del sistema. |
| [`registry_hive.rs`](src-tauri/src/platform/registry_hive.rs.md) | 543 | Leer y escribir el registro del usuario (y el del equipo): verbos, clases y de qué copia de WTerminal es una orden. `TestHive` da a cada prueba una rama propia que se borra al… |
| [`script_associations.rs`](src-tauri/src/platform/script_associations.rs.md) | 1634 | Las extensiones en el Explorador: «Ejecutar en WTerminal», «Abrir con WTerminal», «Abrir con» (`RegisteredApplications` y `Capabilities`) y el doble clic en las que no son de… |
| [`shell_startup_legacy.rs`](src-tauri/src/platform/shell_startup_legacy.rs.md) | 351 | Lo que las versiones anteriores añadían al arranque de las shells (AutoRun de cmd, perfiles, `.bashrc`…) para el banner, y cómo se quita. |
| [`system_info.rs`](src-tauri/src/platform/system_info.rs.md) | 2563 | Datos de sistema y hardware para banner e información. `build_banner`/`build_banner_with` componen el banner; con la imagen activada lo hacen en lo que queda tras el margen de… |
| [`traits.rs`](src-tauri/src/platform/traits.rs.md) | 34 | Contratos de operaciones dependientes de plataforma. |
| [`windows_integration.rs`](src-tauri/src/platform/windows_integration.rs.md) | 786 | Estado y activación de integración Windows (menús, App Paths, `wterminal://`) y de los permisos de administrador: `WindowsIntegrationStatus` lleva `elevated`, `nsudoLauncher`,… |
| [`windows_shell_extras.rs`](src-tauri/src/platform/windows_shell_extras.rs.md) | 704 | El acceso «WTerminal» del buscador, qué terminal predeterminada tiene puesta Windows y lo que se enciende de fábrica, una vez por usuario y por versión (`ExtrasDefaults`). |
| [`windows_shell_legacy.rs`](src-tauri/src/platform/windows_shell_legacy.rs.md) | 387 | Lo que registraban las versiones 1 a 6 de lo de fábrica en los tipos de archivo de otras aplicaciones, y cómo se devuelve a como estaba. |

## `src-tauri/src/platform/linux/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`mod.rs`](src-tauri/src/platform/linux/mod.rs.md) | 99 | Adaptador Linux. |
| [`path.rs`](src-tauri/src/platform/linux/path.rs.md) | 46 | Rutas y herramientas en Linux. |

## `src-tauri/src/platform/shell_probe/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`explorer.rs`](src-tauri/src/platform/shell_probe/explorer.rs.md) | 434 | Lo que se le pide a la shell de Windows: el menú de un archivo, «Abrir con», abrirlo, su icono y su tipo, y si sale la pregunta. |
| [`keys.rs`](src-tauri/src/platform/shell_probe/keys.rs.md) | 234 | El turno de las pruebas y las claves que usan, con su limpieza (también lo de una prueba que se cortó). |
| [`mod.rs`](src-tauri/src/platform/shell_probe/mod.rs.md) | 17 | Las pruebas en el Explorador de verdad (`npm run test:windows-shell`); solo se compila con las pruebas. |
| [`stand_in.rs`](src-tauri/src/platform/shell_probe/stand_in.rs.md) | 137 | El programa que hace de WTerminal y apunta con qué argumentos lo han abierto. |
| [`tests.rs`](src-tauri/src/platform/shell_probe/tests.rs.md) | 618 | Esas pruebas: cada extensión en su menú y en «Abrir con», doble clic, carpetas, discos, Win+R, direcciones, sin el ejecutable y al quitarla. |

## `src-tauri/src/platform/windows/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`control_pipe.rs`](src-tauri/src/platform/windows/control_pipe.rs.md) | 599 | La tubería de control (11-12): `\\.\pipe\WTerminal.<SID>.<sesión>` (`.admin` la elevada, `WTERMINAL_PIPE` la cambia), DACL solo del usuario y SYSTEM, etiqueta de integridad… |
| [`elevation.rs`](src-tauri/src/platform/windows/elevation.rs.md) | 594 | Token efectivo (`is_process_elevated`), modo del sudo de Windows leído del registro (`WindowsSudo`), ruta de gsudo, citado de argumentos con las reglas de `CommandLineToArgvW`… |
| [`handoff_server.rs`](src-tauri/src/platform/windows/handoff_server.rs.md) | 551 | El servidor de traspaso de consolas (`wterminal.exe handoff-server`, COM `ITerminalHandoff3`): un proceso por consola; no traspasa las ocultas ni mezcla niveles de elevación;… |
| [`mod.rs`](src-tauri/src/platform/windows/mod.rs.md) | 234 | Adaptador Windows. |
| [`path.rs`](src-tauri/src/platform/windows/path.rs.md) | 282 | Rutas y localización de herramientas en Windows. Al releer el PATH del registro, una `%VAR%` que no está en el entorno del proceso se toma del registro (usuario y luego equipo,… |
| [`webview2.rs`](src-tauri/src/platform/windows/webview2.rs.md) | 773 | Preflight de WebView2 antes de la ventana: instalador local, embebido (variante Offline) o descargado de Microsoft, siempre tras comprobar con `WinVerifyTrust` que lo firma… |

## `src-tauri/src/projects/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`commands.rs`](src-tauri/src/projects/commands.rs.md) | 1624 | IPC de proyectos, favoritos, descarga, CD y ejecución. |
| [`gh_admin.rs`](src-tauri/src/projects/gh_admin.rs.md) | 1871 | «Gestionar…» de «Mi GitHub», áreas de administración: artefactos, workflows con entradas, secretos (valor por la entrada estándar de `gh secret set`), variables, entornos,… |
| [`gh_cli.rs`](src-tauri/src/projects/gh_cli.rs.md) | 744 | «Mi GitHub»: sesión y repositorios de la cuenta con GitHub CLI (`gh api user`, `gh repo list/create/edit/archive/unarchive/rename/delete`) con argumentos fijos y validados… |
| [`gh_code.rs`](src-tauri/src/projects/gh_code.rs.md) | 594 | «Gestionar…» → Código de «Mi GitHub» con `gh api`: archivos y carpetas por rama (`contents`), commits con sus cambios, comparar ramas o etiquetas, y listar, crear y borrar… |
| [`gh_manage.rs`](src-tauri/src/projects/gh_manage.rs.md) | 1490 | «Gestionar…» de «Mi GitHub» con `gh`: detalles (`gh repo view/edit`), releases (`gh release list/view/create/upload/edit/delete/delete-asset`), pull requests (`gh pr… |
| [`gh_work.rs`](src-tauri/src/projects/gh_work.rs.md) | 652 | «Gestionar…» de «Mi GitHub», fase de trabajo diario: ver una issue o PR con descripción, etiquetas, comentarios y archivos (`gh issue\|pr view --json`), comentar, cerrar y… |
| [`git_local.rs`](src-tauri/src/projects/git_local.rs.md) | 473 | Git en la copia local de un repositorio de la cuenta (`local_clone`: la carpeta la calcula el backend): estado (`parse_status`), commit de todo y ramas (`branch_args`: `switch… |
| [`github.rs`](src-tauri/src/projects/github.rs.md) | 2273 | Cliente HTTP, catálogos y metadatos GitHub. |
| [`mod.rs`](src-tauri/src/projects/mod.rs.md) | 12 | Declara proyectos y GitHub. |
| [`release_watch.rs`](src-tauri/src/projects/release_watch.rs.md) | 482 | Versiones nuevas de los proyectos que sigues (21-12). Recorre `Proyectos/_releases` sin red (`watched_releases`) y pregunta a GitHub por la última release de cada uno… |

## `src-tauri/src/scripts/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`launch.rs`](src-tauri/src/scripts/launch.rs.md) | 1778 | Planificación de comando de ejecución y elevación. |
| [`mod.rs`](src-tauri/src/scripts/mod.rs.md) | 23 | API interna de Biblioteca. |
| [`pins.rs`](src-tauri/src/scripts/pins.rs.md) | 232 | Favoritos persistentes de scripts. |
| [`runners.rs`](src-tauri/src/scripts/runners.rs.md) | 589 | La tabla de los tipos de archivo que sabe ejecutar WTerminal (`FILE_RUNNERS`): extensión, lenguaje, grupo, programas y cómo se ejecuta o se compila. De ella salen las… |
| [`scan.rs`](src-tauri/src/scripts/scan.rs.md) | 1020 | Descubrimiento de scripts desde carpetas permitidas. |
| [`types.rs`](src-tauri/src/scripts/types.rs.md) | 665 | Los tipos de archivo de la Biblioteca y la Ruta actual (`FileTypes`): los de la tabla `runners.rs`, los del usuario y lo que solo se abre (`RESOURCES`), con su grupo, su nombre… |

## `src-tauri/src/scripts/runners/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`tests.rs`](src-tauri/src/scripts/runners/tests.rs.md) | 939 | Un ejemplo por tipo, su orden en cada shell y su ejecución de verdad (`npm run test:runners`). |

## `src-tauri/src/system/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`mod.rs`](src-tauri/src/system/mod.rs.md) | 6 | Reexporta información y virtualización. |
| [`virtualization.rs`](src-tauri/src/system/virtualization.rs.md) | 327 | Sondas de capacidades de virtualización. |

## `src-tauri/src/terminal/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`aliases.rs`](src-tauri/src/terminal/aliases.rs.md) | 3327 | Alias de shell configurados y de scripts. En Windows, `ls`/`ll` entienden opciones de Unix: en cmd con `wt-ls.cmd` (`CMD_LS_SCRIPT`, `CMD_LS_HELPER`), en PowerShell con la… |
| [`banner_image.rs`](src-tauri/src/terminal/banner_image.rs.md) | 128 | Imagen propia del banner: `banner_image_read` la valida por su firma (`image_mime`: PNG, JPEG, GIF, WebP, BMP, ICO, SVG con `<svg`) y tamaño (`MAX_BANNER_IMAGE_BYTES`, 8 MB) y… |
| [`cmd_failure.rs`](src-tauri/src/terminal/cmd_failure.rs.md) | 161 | Órdenes fallidas en cmd, que no da código en su marca `D`: `cmd_not_found_text` lee una vez de `cmd.exe` (como datos, `FormatMessageW`) el mensaje 9009, «… no se reconoce como… |
| [`console_ui.rs`](src-tauri/src/terminal/console_ui.rs.md) | 1606 | Texto, cabeceras y avisos de acciones imprimibles en terminal. En cmd cada acción es una sola línea (`cmd_framed`/`cmd_one_line`): la cabecera y el cierre se escriben en… |
| [`current_dir.rs`](src-tauri/src/terminal/current_dir.rs.md) | 680 | Extrae cwd de OSC 7 y prompts de respaldo. |
| [`handoff.rs`](src-tauri/src/terminal/handoff.rs.md) | 705 | El traspaso de consolas (11-12): abrir las tuberías VT que manda el sistema (`open_console`, por nombre o handles duplicados), la señal de tamaño de conpty… |
| [`internal_commands.rs`](src-tauri/src/terminal/internal_commands.rs.md) | 279 | Analiza comandos internos de la aplicación. |
| [`links.rs`](src-tauri/src/terminal/links.rs.md) | 598 | Enlaces de la salida (Ctrl+clic). IPC `terminal_open_link`: comprueba que `terminalLinks` sigue activo y vuelve a validar el texto con `validate_link` (`ALLOWED_SCHEMES` =… |
| [`mod.rs`](src-tauri/src/terminal/mod.rs.md) | 20 | Declara los submódulos de terminal. |
| [`powershell.rs`](src-tauri/src/terminal/powershell.rs.md) | 140 | Adaptación de comandos a PowerShell. |
| [`pty.rs`](src-tauri/src/terminal/pty.rs.md) | 1751 | Crea `portable-pty`, reader/waiter, fallback de pipes y tamaño físico. **Orden de la salida y el fin:** el hilo que espera al proceso no avisa del fin hasta que el lector ha… |
| [`semantic_zones.rs`](src-tauri/src/terminal/semantic_zones.rs.md) | 174 | Separa marcadores semánticos de acciones/progreso de los bytes visibles. |
| [`session_files.rs`](src-tauri/src/terminal/session_files.rs.md) | 657 | Archivos temporales de inicialización, ayuda y banner, y el `wt-ls.cmd` de las pestañas de cmd (se reescribe solo si cambió). |
| [`shell_assist.rs`](src-tauri/src/terminal/shell_assist.rs.md) | 1364 | Sugerencias del historial y colores en la línea de órdenes con la herramienta de cada shell: inyecta Clink en cmd con un perfil propio (`default_settings` con sugerencias en… |
| [`shell_paths.rs`](src-tauri/src/terminal/shell_paths.rs.md) | 123 | Ubicación de ejecutables de shells. |
| [`spawn_cwd.rs`](src-tauri/src/terminal/spawn_cwd.rs.md) | 115 | Selección segura del cwd de una sesión nueva. |
| [`stream.rs`](src-tauri/src/terminal/stream.rs.md) | 271 | Decodificación UTF-8 incremental, separación de clear y eventos PTY. |
| [`tabs.rs`](src-tauri/src/terminal/tabs.rs.md) | 3696 | `TabManager`: ciclo de vida, generación de sesión, orden de eventos, comandos pendientes, banner y resize. `write_command_shown` escribe la orden de un panel y, antes, avisa a… |

## `src-tauri/src/updater/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`commands.rs`](src-tauri/src/updater/commands.rs.md) | 996 | Consulta release, manifiesto, estado y aplicación. |
| [`language_sources.rs`](src-tauri/src/updater/language_sources.rs.md) | 648 | Los orígenes sin una orden que liste lo pendiente (23-12): pipx, herramientas globales de .NET, Composer, GHCup, MSYS2 y las descargas oficiales (Kotlin, ADB, Composer). Lee la… |
| [`mod.rs`](src-tauri/src/updater/mod.rs.md) | 8 | Declara actualizador. |
| [`package_updates.rs`](src-tauri/src/updater/package_updates.rs.md) | 1032 | Aviso de actualizaciones de programas (21-12): pregunta en paralelo, con una consulta de solo lectura y 45 s de tope por origen, a todos los orígenes presentes (WinGet y… |
| [`security.rs`](src-tauri/src/updater/security.rs.md) | 615 | Verificación de firma Ed25519/OpenSSH y checksum. |
| [`self_update.rs`](src-tauri/src/updater/self_update.rs.md) | 1666 | Validación del árbol y sustitución del binario. |

## `src/components/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`AgentChat.svelte`](src/components/AgentChat.svelte.md) | 2101 | Un chat con los agentes de IA (`:chat`, paleta, atajo `shortcutToggleAgentChat`, botón ✦ de la fila de pestañas). Va dentro de `AgentChats.svelte`, uno por pestaña de chat… |
| [`AgentChats.svelte`](src/components/AgentChats.svelte.md) | 957 | El panel lateral del chat con varios chats a la vez (14-11): las pestañas de chat (cada una con su agente y un punto que late si trabaja), «+» para otro chat en paralelo (hasta… |
| [`BarItems.svelte`](src/components/BarItems.svelte.md) | 36 | Pinta los botones de una barra en el orden del tema, sueltos o en sus menús. |
| [`BarMenu.svelte`](src/components/BarMenu.svelte.md) | 152 | Un menú de barra de un tema: el botón que despliega los que lleva dentro. |
| [`CommandPalette.svelte`](src/components/CommandPalette.svelte.md) | 544 | Paleta de comandos (`Ctrl+Shift+P`): diálogo modal con un `combobox` que controla un `listbox` agrupado (`role="group"` por sección) y anuncia la opción activa con… |
| [`ControlFace.svelte`](src/components/ControlFace.svelte.md) | 22 | El icono y el texto de un botón de barra, con lo que diga la ficha del tema. |
| [`DependenciesPanel.svelte`](src/components/DependenciesPanel.svelte.md) | 1875 | Muestra secciones y acciones, combina catálogo con estado cacheado, consulta acciones pendientes y solicita refresco o ejecución. |
| [`ExplorerSidebar.svelte`](src/components/ExplorerSidebar.svelte.md) | 820 | Lista y manipula archivos; sigue el cwd del tab activo y descarta respuestas antiguas. |
| [`FirstSteps.svelte`](src/components/FirstSteps.svelte.md) | 464 | Las guías de primeros pasos (21-11; avanzada desde el 04-12): diálogo con los pasos de `first-steps.ts`, el resaltado del botón del que habla cada uno… |
| [`GithubAdmin.svelte`](src/components/GithubAdmin.svelte.md) | 488 | Las áreas de `gh_admin.rs` dentro de «Gestionar…» (Actions: más, Configuración, Seguridad, Comunidad y Cuenta): lista de cada área con sus acciones, formularios, borrar con dos… |
| [`GithubRepoManager.svelte`](src/components/GithubRepoManager.svelte.md) | 1046 | «Gestionar…» de un repositorio de «Mi GitHub»: detalles, releases (crear con adjuntos, subir, publicar, borrar), git local (commit, ramas, push/pull en la terminal), pull… |
| [`HistorySearch.svelte`](src/components/HistorySearch.svelte.md) | 266 | Búsqueda en las órdenes escritas (`Ctrl+Shift+R`): diálogo como la paleta (`combobox` + `listbox`) sobre `app.commandHistory`; Intro deja la orden escrita sin ejecutarla con… |
| [`InstallQueueStatus.svelte`](src/components/InstallQueueStatus.svelte.md) | 21 | Lo que se está instalando de esa cola, con «Siguiente» y «Parar la cola»: en Ajustes y en el aviso de la ventana. |
| [`MenuItems.svelte`](src/components/MenuItems.svelte.md) | 26 | Las opciones de un menú del botón derecho, en el orden y los grupos del tema. |
| [`MissingToolDialog.svelte`](src/components/MissingToolDialog.svelte.md) | 211 | El popup de herramienta que falta (20-12): sale cuando un panel pide algo que no está instalado (clonar sin Git, entrar en GitHub sin `gh`). «Sí» lanza su instalación con… |
| [`Panel.svelte`](src/components/Panel.svelte.md) | 602 | Contenedor común de los paneles, cabecera y cierre. Se desplaza la lista (`.panel-scroll`); sin alto para ella (`data-ui-short`, de `theme.ts::shortViewport`), el panel entero. |
| [`ProfileImport.svelte`](src/components/ProfileImport.svelte.md) | 310 | Importar un perfil por partes: `profile_inspect`, casillas por parte, resultado (Biblioteca, Proyectos) y los programas que faltan con «Instalar» y «Instalar todos» en cola… |
| [`ProgramsSettings.svelte`](src/components/ProgramsSettings.svelte.md) | 367 | La pestaña Programas de Ajustes: una tarjeta por programa instalado, el control de cada ajuste, «Deshacer el último cambio» y los no instalados. |
| [`ProjectsPanel.svelte`](src/components/ProjectsPanel.svelte.md) | 1299 | Busca repositorios, gestiona favoritos, releases y acciones de proyecto. |
| [`ScriptsPanel.svelte`](src/components/ScriptsPanel.svelte.md) | 1511 | Biblioteca de scripts, filtros, LTools, argumentos y ejecución opcional elevada. La selección, el nombre y la confirmación de las acciones de LTools salen de… |
| [`SettingsPanel.svelte`](src/components/SettingsPanel.svelte.md) | 5329 | Edita tema, terminal, atajos, idioma, integración, perfiles y plugins; guarda el borrador por `app.savePreferences`. |
| [`SettingsResetDialog.svelte`](src/components/SettingsResetDialog.svelte.md) | 399 | Diálogo de «Restablecer» (13-11): casillas por pestaña y por apartado, cada una con lo que hace y su riesgo; nada marcado de entrada, el foco en «Cancelar» y un resumen en rojo… |
| [`SkinEditor.svelte`](src/components/SkinEditor.svelte.md) | 552 | El editor de temas instalables: opciones de la pieza elegida, sitio, menús, lados de cada barra, colores, estilos, datos y CSS; guarda, deshace y exporta. |
| [`SkinPreview.svelte`](src/components/SkinPreview.svelte.md) | 423 | La vista previa del editor: la ventana o una de sus partes en pequeño, con el mismo CSS que la de verdad. Pulsar una pieza la elige y arrastrar un botón lo mueve en su barra. |
| [`SkinViews.svelte`](src/components/SkinViews.svelte.md) | 35 | La barra con las partes de la terminal, en «Crea tu tema» y en el editor. |
| [`StorePanel.svelte`](src/components/StorePanel.svelte.md) | 549 | Vista propia de la carpeta propia (panel `store`, se abre desde Ajustes con «Gestionar la carpeta propia…»): carpeta de cada categoría, interruptor por elemento, «Traer lo ya… |
| [`TabBar.svelte`](src/components/TabBar.svelte.md) | 873 | Activación, creación, cierre y orden de pestañas. |
| [`TerminalPane.svelte`](src/components/TerminalPane.svelte.md) | 7742 | Crea xterm/FitAddon/SearchAddon, enruta entrada, mide y redimensiona rejilla, conserva scrollback, foco y cursor. La liberación del ancho horizontal usa `wideReleaseTimer`; el… |
| [`ThemeEditor.svelte`](src/components/ThemeEditor.svelte.md) | 521 | El editor de temas de color de Personalización (27-12): colores por grupos con su código, muestra de la ventana con los del borrador, aviso de contraste, temas propios y los 16… |
| [`Toolbar.svelte`](src/components/Toolbar.svelte.md) | 952 | Selector de entorno y navegación principal. Nombra grupos y entornos con `environmentGroupLabel`/`environmentLabel` de `command-palette.ts`, igual que la paleta. Al abrir el… |
| [`WindowsIntegrationSettings.svelte`](src/components/WindowsIntegrationSettings.svelte.md) | 641 | La parte nueva de «Integración de Windows» en Ajustes (11-12): abrir desde otros programas (`externalControl`, `externalOpenTarget`), abrir aquí como administrador, «terminal»… |

## `src/lib/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`agent-chat-history.ts`](src/lib/agent-chat-history.ts.md) | 238 | Lógica pura del historial de los chats (23-11): `newChatId`, el título automático (`autoTitle`), lo que se guarda de cada mensaje (`toStoredMessages`: una respuesta a medias… |
| [`agent-chat.ts`](src/lib/agent-chat.ts.md) | 257 | Lógica pura del chat de agentes: `splitAgentAnswer` (texto y bloques ```código```, también un bloque sin cerrar mientras llega) y `stripAnsi`. La prueba… |
| [`api.ts`](src/lib/api.ts.md) | 1108 | Envoltorios tipados de todos los comandos y eventos; cola y época de entrada por pestaña; APIs de ventana, diálogos y portapapeles. |
| [`appState.svelte.ts`](src/lib/appState.svelte.ts.md) | 1169 | `AppStore`: pestañas, paneles, inventario, preferencias y serialización de operaciones de ciclo de vida. |
| [`banner-image.ts`](src/lib/banner-image.ts.md) | 268 | Imagen a la izquierda del banner: `findBannerBlocks` reconoce cada banner por su título tras un margen de 10 a 42 espacios, el que dejó el backend al imprimirlo… |
| [`browser-context-menu.ts`](src/lib/browser-context-menu.ts.md) | 55 | Quita el menú del clic derecho del navegador interno («Atrás», «Actualizar», «Imprimir») donde la app no pone uno suyo; lo deja en campos de texto y sobre texto seleccionado… |
| [`busy-tabs.ts`](src/lib/busy-tabs.ts.md) | 281 | Pestañas ocupadas (26-11), puro para probarlo en Node: `commandLabel` (el nombre de la orden para la pestaña), `classifyCommand` (registros, servidores, compilaciones,… |
| [`command-history.ts`](src/lib/command-history.ts.md) | 38 | Órdenes escritas, puro para probarlo en Node: `rememberCommand` (sin vacías, sin duplicados, sin pegados de varias líneas, hasta 1000) y `searchCommands` (palabras en cualquier… |
| [`command-marks.ts`](src/lib/command-marks.ts.md) | 258 | Marcas OSC 133, puro para probarlo en Node: `CommandTracker` (qué es una orden, cómo acabó y cuánto tardó; `appCommand` apunta la orden que escribe un botón, que la pestaña no… |
| [`command-palette.ts`](src/lib/command-palette.ts.md) | 608 | Registro y filtrado de la paleta, puro para probarlo en Node: `PALETTE_APP_ACTIONS` (acciones de `runAppAction` con su atajo y su comando `:` equivalente),… |
| [`dependency-check.ts`](src/lib/dependency-check.ts.md) | 70 | Lo que hace el panel de «Entorno y dependencias» con la respuesta de `install_check`, puro para probarlo en Node: `isInstallAction`, `isDiagnosticAction`, `keepsWhenAbsent`… |
| [`first-steps.ts`](src/lib/first-steps.ts.md) | 269 | Los pasos de las dos guías: la básica (`FIRST_STEPS`, 10) y la avanzada (`ADVANCED_STEPS`, 16), con el selector del botón que resalta cada paso, las órdenes que enseña para… |
| [`floating-tip.ts`](src/lib/floating-tip.ts.md) | 65 | Posición de tarjetas flotantes (`position: fixed`) dentro de un panel: `placeFloatingTip` calcula en coordenadas de la ventana junto a la fila (debajo, o encima si no caben… |
| [`full-screen-app.ts`](src/lib/full-screen-app.ts.md) | 152 | Modo pantalla completa de una pestaña: `fullScreenTransition` decide, a partir de los DECSET/DECRST que pasan por xterm, cuándo un programa usa la pantalla alternativa… |
| [`input-selection.ts`](src/lib/input-selection.ts.md) | 127 | Cortar o borrar una selección de la línea que se escribe: `promptInputStart` (dónde acaba el prompt), `columnAtTextIndex`/`contentEndColumn` (texto a celdas, caracteres… |
| [`install-queue.svelte.ts`](src/lib/install-queue.svelte.ts.md) | 77 | La cola de instalaciones (27-12): lanza los programas a la vista, de uno en uno, y pasa al siguiente con `INSTALL_FINISHED_EVENT`. La usan `ProfileImport` y, con los programas… |
| [`keep-inside.ts`](src/lib/keep-inside.ts.md) | 7 | Acción que deja un menú entero dentro de la ventana. |
| [`keyed-serial-queue.ts`](src/lib/keyed-serial-queue.ts.md) | 18 | Cola serial por clave para operaciones concurrentes. |
| [`link-cache.ts`](src/lib/link-cache.ts.md) | 34 | `invalidateLinkCache`: xterm guarda por fila los enlaces bajo el ratón y no los vuelve a pedir mientras el ratón siga en esa fila; tras cada escritura se olvida esa fila para… |
| [`localization.ts`](src/lib/localization.ts.md) | 89 | Comparación y búsqueda localizada; texto de marca por plataforma. |
| [`low-disk.ts`](src/lib/low-disk.ts.md) | 28 | El aviso de poco disco antes de actualizar todo un origen (23-12): `BULK_UPDATE_IDS` (todas las acciones de actualizar por origen), `LOW_DISK_BYTES` (5 GB) y `confirmLowDisk`,… |
| [`ltools-selection.ts`](src/lib/ltools-selection.ts.md) | 104 | Reconciliación de selección de acciones LTools guardada, y lo que comparten la Biblioteca y la paleta de comandos: clave de almacenamiento por sistema… |
| [`notices.ts`](src/lib/notices.ts.md) | 187 | Los avisos que la app saca por su cuenta (`NOTICE_SETTINGS`, 17-11): cada uno con el ajuste que apaga su «No volver a mostrar» y dónde está su única casilla en Ajustes… |
| [`panels.svelte.ts`](src/lib/panels.svelte.ts.md) | 45 | Panel activo y navegación entre superficies. |
| [`performance.ts`](src/lib/performance.ts.md) | 103 | Marcas de tiempo y métricas `frontend.performance`. |
| [`profile-parts.ts`](src/lib/profile-parts.ts.md) | 77 | Perfiles por partes (20-12): `PROFILE_PARTS` (igual que el backend), `profileParts`, `withProfilePart` (nunca deja ninguna), `settingsGroupsFromKeys`/`settingsKeysForGroups`… |
| [`profile-update.ts`](src/lib/profile-update.ts.md) | 62 | El aviso de guardar en el perfil los ajustes cambiados (21-11): `preferencesFingerprint` (huella sin lo que la app escribe sola), `latestProfile` y `shouldOfferProfileUpdate`.… |
| [`script-types.ts`](src/lib/script-types.ts.md) | 35 | Los tipos marcados en la Biblioteca: los de fábrica, marcar uno o un grupo y cuáles hay que volver a escanear. La lista de tipos llega del backend. |
| [`server-repls.ts`](src/lib/server-repls.ts.md) | 16 | Los REPL que son clientes de un servidor (MySQL, PostgreSQL, Redis…): `serverReplExample` da la orden de ejemplo que enseña el aviso de `App.svelte` cuando se cierran porque el… |
| [`settings-draft.ts`](src/lib/settings-draft.ts.md) | 35 | El borrador de Ajustes mientras carga (09-12): `draftAfterLoad` pone lo que el usuario tocó mientras se leían los valores encima de lo recién leído, en vez de perderlo. |
| [`settings-fill.ts`](src/lib/settings-fill.ts.md) | 28 | Lo que Ajustes enseña del sistema (integración con Windows, PATH, plugins, perfiles): `fillWhenReady` lo rellena cuando llega, sin que el panel lo espere, y respeta lo que el… |
| [`settings-reset.ts`](src/lib/settings-reset.ts.md) | 224 | Reparto de las preferencias en los apartados de «Restablecer» (`RESET_GROUPS`, con su riesgo: `safe`, `caution` o `danger`), `keysForGroups`, `dangerousGroups` y `tabState`.… |
| [`settings-search.ts`](src/lib/settings-search.ts.md) | 89 | Buscador de Ajustes: `foldSearchText` (sin mayúsculas ni tildes), `settingsSearchVisibility` (qué títulos de sección, encabezados, filas y notas se ven para una búsqueda) y… |
| [`settings-tabs.ts`](src/lib/settings-tabs.ts.md) | 24 | Las nueve categorías de Ajustes, en su orden: la única lista, para el panel, «Restablecer», los avisos y las pruebas. |
| [`shortcuts.ts`](src/lib/shortcuts.ts.md) | 265 | Normalización, comparación y defaults de atajos, incluido `shortcutCommandPalette` (`Ctrl+Shift+P`). |
| [`sixel-conpty.ts`](src/lib/sixel-conpty.ts.md) | 161 | Imágenes Sixel alineadas con ConPTY: ConPTY las mide como un VT340 (celda virtual de 10×20 y píxel 2:1 salvo atributos de trama) y baja `floor(alto·aspecto/20)` filas; antes de… |
| [`skin-labels.ts`](src/lib/skin-labels.ts.md) | 110 | El nombre de cada pieza de un tema en el idioma de la interfaz (`partLabel`). |
| [`skin-parts.ts`](src/lib/skin-parts.ts.md) | 355 | Las fichas de un tema instalable: orden de cada barra, menús, qué propiedades admite cada pieza y su CSS. Nombres, límites e iconos salen de… |
| [`skin.ts`](src/lib/skin.ts.md) | 140 | Aplica un tema instalable a la ventana: sus colores por encima de las preferencias (`skinPreferences`) y su CSS acotado a lo de dentro de `main` y fuera de `data-protected`… |
| [`terminal-columns.ts`](src/lib/terminal-columns.ts.md) | 253 | Cálculo de columnas de reserva, entrada y salida visible; reconoce el prompt (`isShellInputLine`) y el título del último banner (`bannerTitleRow`): con un prompt por debajo del… |
| [`terminal-links.ts`](src/lib/terminal-links.ts.md) | 86 | Enlaces de la salida: `TERMINAL_LINK_REGEX` (la expresión estricta de `@xterm/addon-web-links` ampliada a `file://`; las rutas sueltas no se detectan para no subrayar cada… |
| [`terminal-menu.ts`](src/lib/terminal-menu.ts.md) | 93 | El menú del clic derecho de la terminal, modular (20-12): sus opciones (`TERMINAL_MENU_ITEMS`, igual que en `preferences.rs`), sus nombres en Ajustes, leer y cambiar… |
| [`terminal-prompt.ts`](src/lib/terminal-prompt.ts.md) | 109 | Reconocimiento de prompt y señales de disponibilidad de REPL. |
| [`terminal-ready.ts`](src/lib/terminal-ready.ts.md) | 29 | Reintento acotado del handshake de disponibilidad. |
| [`terminal-render.ts`](src/lib/terminal-render.ts.md) | 68 | Planificación y refresco final del renderer xterm. |
| [`terminal-scroll.ts`](src/lib/terminal-scroll.ts.md) | 61 | Normalización de delta de rueda y desplazamiento. |
| [`terminalRegistry.ts`](src/lib/terminalRegistry.ts.md) | 170 | Relación `tabId → Terminal` que usa el listener único de `App.svelte`, y `tabId → TerminalControls` (`openSearch`, `saveOutput`, `copyLastOutput`, `jumpToCommand`,… |
| [`theme.ts`](src/lib/theme.ts.md) | 407 | Conversión de preferencias a tema, fuente y cursor xterm. `effectivePalette` (base neutra de «Negro y plata», `NEUTRAL_THEME_ID`, salvo `themeRecolorAll`, mismas reglas que… |
| [`types.ts`](src/lib/types.ts.md) | 1751 | Tipos compartidos de respuestas IPC, acciones, preferencias, inventarios y eventos. |
| [`windows-integration.ts`](src/lib/windows-integration.ts.md) | 157 | Integración con Windows en Ajustes (11-12): el elemento de cada asociación (`associationItem`), quién abre ahora esa extensión (`associationOpener`), qué no se puede cambiar… |

## `src/styles/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`app.css`](src/styles/app.css.md) | 370 | Layout global, superficies, paneles, scrollbar y variables de tema. |

## `tests/e2e/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`default-terminal-guard.mjs`](tests/e2e/default-terminal-guard.mjs.md) | 90 | Copia y restauración exacta de lo que registra la terminal predeterminada (HKCU). La copia queda en disco mientras dura la prueba: si se corta, la siguiente la repone. |
| [`fake-ai-tui.mjs`](tests/e2e/fake-ai-tui.mjs.md) | 166 | Simulador de una IA de terminal (como `gh.cmd` para GitHub): caja del ancho que anuncia la PTY, spinner redibujado unas 20 veces por segundo con salida sincronizada, modo en… |
| [`footer-paint.mjs`](tests/e2e/footer-paint.mjs.md) | 113 | Lee la captura de WebDriver (PNG) y comprueba que el pie de Ajustes se pinta donde lo pone el DOM (raya magenta del escenario `settings-nav`, 07-12). |
| [`free-port.mjs`](tests/e2e/free-port.mjs.md) | 41 | Un puerto libre para tauri-driver al que `fetch` acepte conectarse: Node rechaza unos cuantos (1719, 2049, 6000…) aunque estén libres. |
| [`powershell-env.mjs`](tests/e2e/powershell-env.mjs.md) | 32 | Quita el `PSModulePath` heredado de PowerShell 7 (`dropPowerShell7ModulePath`, `windowsPowerShellEnvironment`) para que los `powershell.exe` 5.1 que lanzan las pruebas carguen… |
| [`powershell-profile-guard.mjs`](tests/e2e/powershell-profile-guard.mjs.md) | 48 | Copia y restauración de los dos `profile.ps1` del usuario: las suites comprueban que no cambian. |
| [`run-scenario.mjs`](tests/e2e/run-scenario.mjs.md) | 109 | Lanza un escenario del smoke con informe, log y límite de tiempo; sus capturas y vídeo van a `<id>-captures` junto al informe (`E2E_CAPTURE_DIR`). |
| [`smoke.mjs`](tests/e2e/smoke.mjs.md) | 24250 | Orquestador WebDriver sobre el binario indicado por `E2E_BINARY`; produce JSON, capturas y vídeo. |
| [`suites.mjs`](tests/e2e/suites.mjs.md) | 362 | Catálogo único de suites E2E y niveles de validación (`-FullTests`, `-ReleaseValidation`). |
| [`terminal-url-matcher.mjs`](tests/e2e/terminal-url-matcher.mjs.md) | 22 | — |
| [`toolbar-layout.mjs`](tests/e2e/toolbar-layout.mjs.md) | 49 | Se ejecuta tanto en WebView2 como en WebKit: no usa referencias WebDriver ni el ancho del contenedor como sustituto del ancho de sus botones. |
| [`windows-path-guard.mjs`](tests/e2e/windows-path-guard.mjs.md) | 110 | Copia y restauración exacta del PATH del usuario y del estado de la integración (HKCU). |

## `tests/ui/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`toolbar.html`](tests/ui/toolbar.html.md) | 6 | — |
| [`toolbar.js`](tests/ui/toolbar.js.md) | 36 | — |

## `windows/`

| Archivo | Líneas | Qué es |
|---|---|---|
| [`build-stages-resume.ps1`](windows/build-stages-resume.ps1.md) | 38 | Al iniciar sesión, relanza la build por etapas que un reinicio dejó a medias (`pendiente.txt`), como mucho dos veces seguidas. |
| [`build-stages.ps1`](windows/build-stages.ps1.md) | 336 | Larga por etapas y reanudable (22-11): comprobación previa opcional, `build.ps1 -FullTests -NoFocusedTests`, una suite cada vez con `run-e2e-suite.mjs` y veredicto; estado en… |
| [`build.ps1`](windows/build.ps1.md) | 3361 | — |
| [`default-terminal-suspend.ps1`](windows/default-terminal-suspend.ps1.md) | 147 | Aparta durante una build la terminal predeterminada de WTerminal y la repone al terminar (lo llaman `windows/build.ps1` y el orquestador de la VM; quien la aparta es quien la… |
| [`e2e-elevated.ps1`](windows/e2e-elevated.ps1.md) | 145 | E2E elevado con UAC en host Windows. |
| [`make-latest.ps1`](windows/make-latest.ps1.md) | 216 | La versión «Latest» (21-11): copia una release ya hecha con «Latest» en lugar del número, comprueba antes sus sumas, calcula `SHA256SUMS.txt`, lo firma como la build y deja… |
| [`test-downloaded-packages.ps1`](windows/test-downloaded-packages.ps1.md) | 110 | Abre cada paquete de la release como si se acabara de descargar de Internet. |
| [`test-installer-elevated.ps1`](windows/test-installer-elevated.ps1.md) | 91 | — |
