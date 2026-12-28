# WTerminal · Mapa del código

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › Mapa del código

> Cada archivo y carpeta, las fronteras, los diagramas del mapa y cómo mantenerlo.

## Mapa de archivos, llamadas y mantenimiento


Esta sección es el mapa técnico completo del código: **cada archivo de
`src/` y `src-tauri/src/`** y cada script de `scripts/`, `windows/`,
`linux/`, `tests/` y `build-tools/`, quién llama a quién, dónde se
transforma un dato entre Svelte, IPC, Rust, la PTY y el sistema, el origen
de los datos y diagramas que se pueden pegar en
[mermaid.live](https://mermaid.live). Las flechas indican llamadas o eventos
reales; una respuesta asíncrona no garantiza que otra solicitud haya
terminado. Para orientarse sin leerla entera:

| Si necesitas cambiar… | Empieza aquí | Continúa por… |
|---|---|---|
| Arranque, primera ventana o PTY | [`src-tauri/src/lib.rs`](../../../src-tauri/src/lib.rs) (`run`, `setup`) | [`app/state.rs`](../../../src-tauri/src/app/state.rs) → [`terminal/tabs.rs`](../../../src-tauri/src/terminal/tabs.rs) → [`src/App.svelte`](../../../src/App.svelte) |
| Entrada, prompt, cursor y scroll | [`TerminalPane.svelte`](../../../src/components/TerminalPane.svelte) (`releaseInput`, `fitAndReport`) | [`api.ts`](../../../src/lib/api.ts) → [`app/commands.rs`](../../../src-tauri/src/app/commands.rs) → [`terminal/tabs.rs`](../../../src-tauri/src/terminal/tabs.rs) → [`terminal/pty.rs`](../../../src-tauri/src/terminal/pty.rs) |
| Salida PTY o `cls` | [`terminal/pty.rs`](../../../src-tauri/src/terminal/pty.rs) | [`terminal/stream.rs`](../../../src-tauri/src/terminal/stream.rs) → [`terminal/tabs.rs`](../../../src-tauri/src/terminal/tabs.rs) → [`src/App.svelte`](../../../src/App.svelte) → xterm |
| Dependencias y detección | [`DependenciesPanel.svelte`](../../../src/components/DependenciesPanel.svelte) | [`api.ts`](../../../src/lib/api.ts) → [`packages/commands.rs`](../../../src-tauri/src/packages/commands.rs) → [`packages/actions.rs`](../../../src-tauri/src/packages/actions.rs) y [`environments/mod.rs`](../../../src-tauri/src/environments/mod.rs) |
| Ajustes, idioma y tema | [`SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte) | [`appState.svelte.ts`](../../../src/lib/appState.svelte.ts) → [`api.ts`](../../../src/lib/api.ts) → [`app/commands.rs`](../../../src-tauri/src/app/commands.rs) → [`config/preferences.rs`](../../../src-tauri/src/config/preferences.rs) |
| Releases y vídeo E2E | [`windows/build.ps1`](../../../windows/build.ps1) | [`tests/e2e/smoke.mjs`](../../../tests/e2e/smoke.mjs) → [`e2e-native-driver.mjs`](../../../scripts/e2e-native-driver.mjs) → [`audit-video-frames.py`](../../../scripts/audit-video-frames.py) |

Una ruta común de entrada y salida se lee así:

```mermaid
sequenceDiagram
    autonumber
    participant User as Usuario
    participant Pane as TerminalPane.svelte
    participant API as src/lib/api.ts
    participant Cmd as app/commands.rs
    participant Tabs as terminal/tabs.rs
    participant PTY as terminal/pty.rs + shell
    participant App as App.svelte
    User->>Pane: tecla, pegado o Enter
    Pane->>Pane: reservar columnas y mantener el cursor visible
    Pane->>API: sendInput(tabId, bytes)
    API->>Cmd: invoke pty_input
    Cmd->>Tabs: note_user_input + write
    Tabs->>PTY: bytes a la shell
    PTY-->>Tabs: eco y resultado
    Tabs-->>App: pty-data(tabId, data)
    App->>App: cola de salida y época del tab
    App->>Pane: xterm.write(data, callback)
    Pane->>API: resize(tabId, cols, rows) si cambia la matriz
    API->>Cmd: invoke pty_resize
    Cmd->>Tabs: resize de la PTY
```

## Contenido

| Página | De qué trata |
|---|---|
| [Fronteras y fuentes de verdad](fronteras-y-fuentes-de-verdad.md) | `src/lib/api.ts` es el puente único: |
| [Mapa de directorios](mapa-de-directorios.md) | Estas rutas salen de `config/paths.rs`; no debe codificarse su valor absoluto en la UI. |
| [Inventario del frontend](inventario-del-frontend.md) |  |
| [Inventario del backend Rust](inventario-del-backend-rust.md) | Los archivos de `release/`, `artifacts/` y `src-tauri/target/` son salidas generadas. |
| [Diagrama de arranque y terminal](diagrama-de-arranque-y-terminal.md) | El orden exacto de `tabs_ready`, `frontend_ready` y la salida de la shell depende de la latencia del proceso. |
| [Diagrama de entrada, salida y reflow](diagrama-de-entrada-salida-y-reflow.md) | Para una entrada larga, `reserveCurrentInputColumns` y `queueInputPtyResize` preparan la matriz antes de entregar bytes a la shell. |
| [Diagrama de paneles e IPC](diagrama-de-paneles-e-ipc.md) | El identificador entre paréntesis es el nombre que `api.ts` entrega a `invoke`. |
| [Builds, E2E y evidencia](builds-e2e-y-evidencia.md) | `scripts/run-dependency-audit.mjs` ejecuta la variante de Dependencias; `scripts/e2e-native-driver.mjs` conecta el WebView2 y controla captura nativa. |
| [Mapa de scripts y pruebas](mapa-de-scripts-y-pruebas.md) | Los nombres `verify-*` inspeccionan contratos sin ejecutar la app; los `test-*` ejercitan lógica o fixtures. |
| [Dónde empezar al investigar un síntoma](donde-empezar-al-investigar-un-sintoma.md) |  |
| [Mantener este mapa al cambiar código](mantener-este-mapa-al-cambiar-codigo.md) | de esta sección (el contrato `check:flows` exige que esté cada archivo). |
| [Reglas que atraviesan todo el backend](reglas-que-atraviesan-todo-el-backend.md) | repositorios y entradas de archivos pasan por listas blancas o por una comprobación contra la vista actual. |
