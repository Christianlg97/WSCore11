# WTerminal · Estructura del repositorio

[WTerminal](../../README.md) › [Documentación](../README.md) › [Desarrollo](README.md) › Estructura del repositorio

> Qué hay en cada carpeta, qué capa del programa es y dónde tocar para cada
> tipo de cambio.

## De un vistazo

```text
.
├── README.md, CONTRIBUTING.md, SECURITY.md, LICENSE, THIRD-PARTY-NOTICES.txt
├── documentacion/        toda la documentación, por temas
├── package.json          scripts npm (build, pruebas, comprobaciones, informes)
├── index.html, vite.config.ts, svelte.config.js, tsconfig.json
├── src/                  la ventana: Svelte 5 + TypeScript + xterm.js
│   ├── App.svelte        raíz: listeners de Tauri, atajos, paleta, avisos, colas de salida
│   ├── main.ts           monta App
│   ├── components/       un .svelte por panel, barra o diálogo
│   ├── lib/              lógica pura y estado (api.ts, appState, temas, atajos…)
│   ├── styles/           app.css: variables de tema y densidad
│   └── assets/           fuentes (Nerd Font de símbolos) e imágenes
├── src-tauri/            el backend: Rust + Tauri 2
│   ├── src/              el código, por dominios (abajo)
│   ├── default_settings.toml   cada ajuste, su valor de fábrica y su explicación
│   ├── locales/          los 15 catálogos de idioma (compartidos con la ventana)
│   ├── config/           catálogos de datos: tecnologías, proyectos, metadatos
│   ├── resources/        plantillas que se instalan (perfil .ps1/.sh, metainfo de Linux)
│   ├── crates/           crates propios pequeños (github-target)
│   ├── vendor/conpty/    conpty.dll y OpenConsole de Windows Terminal
│   ├── windows/          el instalador NSIS (installer.nsi) y sus recursos
│   ├── tauri*.conf.json  configuración de Tauri por plataforma y forma de entrega
│   └── Cargo.toml, build.rs
├── scripts/              Node, PowerShell y Bash: comprobaciones, pruebas, build, firma, informes
├── tests/e2e/            las pruebas E2E con WebDriver (smoke.mjs y sus suites)
├── tests/ui/             la barra de herramientas en una página suelta (toolbar.html), para probar su disposición
├── windows/              build de Windows por etapas, instalador, E2E elevadas
├── linux/                build de Linux, build cruzada de Windows, validación
├── build-tools/          el menú interactivo de build (build.ps1 / build.sh) y la firma de git
├── fuzz/                 objetivos de fuzzing de Rust (cargo-fuzz)
├── artifacts/            (ignorada) builds, informes, capturas y vídeos de cada build
└── docs-ia/              (ignorada) notas de trabajo de los asistentes de IA
```

## El backend por dominios (`src-tauri/src/`)

| Carpeta | Qué hace | Archivos clave |
|---|---|---|
| `app/` | El puente con la ventana: los comandos IPC, el estado compartido, el control por IA y el contrato para abrir desde fuera. | `commands.rs`, `panel_commands.rs`, `state.rs`, `agent_control.rs`, `open_contract.rs`, `external_open.rs`, `run_rule.rs` |
| `config/` | Ajustes (leer, validar, guardar), rutas, idioma, identidad por plataforma, carpeta propia de herramientas, programas (cmd, PowerShell, Git), migración. | `preferences.rs`, `settings.rs`, `paths.rs`, `i18n.rs`, `identity.rs`, `toolchain_store.rs`, `programs.rs` |
| `terminal/` | Todo lo de una pestaña: PTY y ConPTY, la sesión y sus archivos (alias, ayuda, banner), la salida, la carpeta actual, órdenes internas, enlaces, marcas, traspaso de consolas. | `tabs.rs`, `pty.rs`, `session_files.rs`, `aliases.rs`, `stream.rs`, `current_dir.rs`, `internal_commands.rs`, `handoff.rs` |
| `environments/` | Qué se puede abrir: shells, WSL, Docker, Android, lenguajes y REPL, las IA (chat, claves, historial, guía). | `mod.rs`, `wsl.rs`, `docker.rs`, `languages.rs`, `agent_chat.rs`, `agent_guide.rs`, `ai_keys.rs` |
| `packages/` | Entorno y dependencias: el catálogo de acciones (instalar, actualizar, desinstalar), sus comprobaciones, alias de paquetes y «orden no encontrada». | `actions.rs`, `commands.rs`, `aliases.rs`, `command_not_found.rs`, `program_paths.rs` |
| `projects/` | Proyectos y GitHub: repositorios locales, GitHub CLI, la ficha «Gestionar…». | `commands.rs`, `github.rs`, `git_local.rs`, `gh_cli.rs`, `gh_manage.rs`, `gh_code.rs`, `gh_work.rs`, `gh_admin.rs` |
| `scripts/` | La Biblioteca: escanear, tipos de script, cómo se lanza cada uno, anclados. | `scan.rs`, `types.rs`, `launch.rs`, `pins.rs` |
| `explorer/` | El explorador lateral y los visores. | `files.rs`, `viewers.rs` |
| `platform/` | Lo que depende del sistema: integración con Windows (Explorador, asociaciones, PATH), elevación (gsudo, UAC), WebView2, tubería de control, papelera, primer arranque. | `windows_integration.rs`, `windows_shell_extras.rs`, `windows/elevation.rs`, `windows/control_pipe.rs`, `path_integration.rs`, `first_run.rs` |
| `infrastructure/` | Procesos (sin ventanas de consola, tiempos máximos, sondas), el PATH y `which`, el registro. | `process.rs`, `path_env.rs`, `logger.rs` |
| `system/` | La virtualización (Hyper-V, WSL2, VMP); la información del equipo para el banner (CPU, memoria, discos) está en `platform/system_info.rs`. | `mod.rs`, `virtualization.rs` |
| `updater/` | La actualización de la propia app (firma, checksum, aplicar) y la de paquetes nativos. | `commands.rs`, `security.rs`, `self_update.rs`, `package_updates.rs` |
| `lib.rs` | El arranque: argumentos de línea de órdenes, el registro de todos los comandos IPC (`generate_handler!`) y el ciclo de la ventana. | |

Cada archivo tiene su página en la [referencia del código](../referencia/codigo/README.md), con sus funciones, comandos y pruebas.

## La ventana (`src/`)

| Carpeta | Qué hay |
|---|---|
| `components/` | `TerminalPane.svelte` (una terminal: xterm, entrada, órdenes internas, tamaño), `Toolbar.svelte`, `TabBar.svelte`, `SettingsPanel.svelte`, `DependenciesPanel.svelte`, `ProjectsPanel.svelte`, `GithubRepoManager.svelte`, `ScriptsPanel.svelte`, `ExplorerSidebar.svelte`, `AgentChat.svelte`, `CommandPalette.svelte`, `WindowsIntegrationSettings.svelte`… |
| `lib/` | `api.ts` (la única puerta a Rust), `appState.svelte.ts` (el estado de la app y sus colas), `types.ts`, y la lógica pura que se prueba sin ventana: `theme.ts`, `shortcuts.ts`, `command-palette.ts`, `terminal-columns.ts`, `command-marks.ts`, `agent-chat.ts`… |
| `styles/app.css` | Las variables de color, densidad y tamaño de la interfaz. Ningún componente pone colores fijos. |

## Dónde tocar para cada cambio

| Quiero… | Toco | Y también |
|---|---|---|
| Un ajuste nuevo | `default_settings.toml` (con su comentario), `preferences.rs` (campo y validación), `types.ts`, `SettingsPanel.svelte` | `settings-reset.ts` (su grupo), los 15 catálogos, [todos los ajustes](../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md) |
| Un comando IPC nuevo | la función con `#[tauri::command]` en su dominio, `lib.rs` (`generate_handler!`), `api.ts` | el [contrato IPC](../arquitectura/contrato-ipc/README.md); `npm run docs:reference` |
| Una orden interna nueva (`:algo`) | `internal_commands.rs` (`parse`), `TerminalPane.svelte` (`runInternal`), `types.ts` | la ayuda (`aliases.rs` › `render_internal`), la guía de la IA, la paleta si tiene sentido, los catálogos |
| Una acción de Entorno y dependencias | `packages/actions.rs` (catálogo y orden) | sus pruebas en el mismo archivo, la etiqueta en los catálogos |
| Un texto visible | `app.t('clave', 'español')` o `t.t("clave", "español")` | la clave en los 15 catálogos (`npm run check:i18n`) |
| Un flujo con diagrama | el código | su diagrama en [arquitectura/diagramas](../arquitectura/diagramas/README.md) y su entrada en `verify-flow-documentation.mjs` |
| Un escenario E2E | `tests/e2e/smoke.mjs` (rama `E2E_…_ONLY`) y `tests/e2e/suites.mjs` | [pruebas](pruebas/README.md) |

## Lo que no está en el repositorio

- `artifacts/`: lo que deja cada build (binarios, instaladores, informes, capturas, vídeos). Se limpia con el [limpiador](limpieza-del-repositorio.md).
- `docs-ia/`: notas de trabajo de los asistentes; está en `.gitignore`.
- `target/`, `node_modules/`, `dist/`, `release/`: compilados y dependencias.
