# WTerminal · Diagrama de arranque y terminal

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Mapa del código](README.md)

## Diagrama de arranque y terminal

```mermaid
sequenceDiagram
    autonumber
    participant OS as Proceso/Windows
    participant Rust as lib.rs run()
    participant State as AppState
    participant Tabs as TabManager
    participant UI as App.svelte
    participant Store as AppStore
    participant Pane as TerminalPane
    participant API as api.ts
    participant PTY as portable-pty/shell
    OS->>Rust: main.rs → run()
    Rust->>Rust: migrate_local_data, PATH, WebView2, logger
    Rust->>State: AppState::new()
    Rust->>Rust: Builder.manage + generate_handler!
    Rust->>Tabs: setup → create_tab()
    Tabs->>PTY: spawn_pty() en segundo plano
    UI->>Store: onMount → load()
    par carga inicial
        Store->>API: listTabs()
        Store->>API: getPreferences()
        Store->>API: getAppInfo()
    end
    API->>Rust: invoke tabs_list/settings_get/app_info
    Store-->>UI: tabs y preferencias
    UI->>Pane: montar TerminalPane(tabId)
    Pane->>Pane: Terminal + FitAddon + fitAndReport()
    Pane->>API: markTabReady → tabs_ready
    Pane->>API: markFrontendReady → frontend_ready
    PTY-->>Tabs: bytes del banner y prompt
    Tabs-->>UI: evento pty-data(tabId, data)
    UI->>Pane: cola por tabId → xterm.write(callback)
    Pane-->>OS: primer frame visible y cursor
```

El orden exacto de `tabs_ready`, `frontend_ready` y la salida de la shell
depende de la latencia del proceso. Las barreras impiden que se pierdan bytes
cuando la PTY se adelanta al montaje de xterm. `App.svelte` registra listeners
una sola vez; `TerminalPane` se mantiene montado al cambiar de pestaña.

---

[← Inventario del backend Rust](inventario-del-backend-rust.md) · [Diagrama de entrada, salida y reflow →](diagrama-de-entrada-salida-y-reflow.md)
