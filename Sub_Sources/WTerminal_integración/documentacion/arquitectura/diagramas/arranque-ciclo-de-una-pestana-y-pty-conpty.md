# WTerminal · Arranque, ciclo de una pestaña y PTY/ConPTY

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Arranque, ciclo de una pestaña y PTY/ConPTY

La rejilla de xterm nunca baja de 1024 columnas (la geometría de ConPTY) y la
shell no arranca hasta la primera medición real (`viewport_confirmed`).

```mermaid
---
config:
  sequence:
    width: 240
    actorMargin: 36
---
sequenceDiagram
    autonumber
    box rgba(255,237,213,0.14) Backend Rust · wterminal.exe
        participant Lib as lib.rs<br/>run · setup
        participant Cmd as app/commands.rs<br/>tabs_list · settings_get<br/>app_info · pty_resize<br/>tabs_ready · frontend_ready
        participant Tabs as terminal/tabs.rs<br/>TabManager
        participant Files as terminal/session_files.rs<br/>write_session_files
        participant PTY as terminal/pty.rs<br/>spawn_pty · hilo lector
    end
    box rgba(219,234,254,0.14) Interfaz · WebView2
        participant App as App.svelte<br/>appState.load
        participant Pane as TerminalPane.svelte<br/>xterm + FitAddon
    end

    rect rgba(255,247,237,0.14)
        Note over Lib,PTY: Antes de la ventana
        opt otra WTerminal está abriendo la suya
            Lib->>Lib: app/startup.rs › take_turn espera a que se vea (10 s como mucho)
        end
        Lib->>Lib: migrate_local_data · AppState::new()
        opt falta el runtime de WebView2
            Lib->>Lib: platform/windows/webview2.rs › ensure_runtime lo dice antes de abrir
        end
        Lib->>Tabs: setup › create_tab(entorno por defecto, cwd)
        alt el entorno guardado ya no existe
            Tabs->>Tabs: se usa el entorno automático del sistema
        end
        Note right of Tabs: la pestaña nace con una<br/>rejilla de reserva: nunca<br/>menos de 1024 columnas<br/>(la geometría de ConPTY)<br/>y viewport_confirmed = false
    end

    rect rgba(239,246,255,0.14)
        Note over App,Pane: La interfaz carga
        App->>Cmd: Promise.all: tabs_list · settings_get · app_info
        Cmd-->>App: pestañas · preferencias · versión y plataforma
        App->>Pane: un TerminalPane por pestaña
        Pane->>Pane: abre xterm, carga FitAddon y fitAndReport()
        Pane->>Cmd: invoke pty_resize {tabId, cols, rows, exact}
        Cmd->>Tabs: resize_from_frontend: viewport_confirmed = true
    end

    rect rgba(255,247,237,0.14)
        Note over Tabs,PTY: La shell arranca con la medida real
        alt la medida llegó a tiempo
            Tabs->>Tabs: effective_startup_viewport: la de la casilla
        else no llegó (casilla oculta o diminuta)
            Tabs->>Tabs: la heredada o la de fábrica, y se corrige al medir
        end
        Tabs->>Tabs: generation += 1 · mata la sesión anterior si la había
        Tabs->>Files: write_session_files: banner · script de inicio · assist_lines
        Files-->>Tabs: rutas de la carpeta de sesión del proceso
        Tabs->>PTY: spawn_pty con WSTERM_UI, TERM y el entorno propio
        alt no arranca
            PTY-->>Tabs: error
            Tabs-->>Pane: pty-data «[No se pudo iniciar …]»
        else arranca
            loop cada lectura
                PTY-->>Tabs: on_pty_event(generation, PtyEvent)
                Tabs->>Tabs: ¿generation de la sesión actual?<br/>si no, se descarta
                alt la interfaz aún no está lista (ready = false)
                    Tabs->>Tabs: se guarda en tab.pending
                else lista
                    Tabs-->>Pane: emit pty-data {tabId, data}
                end
            end
        end
    end

    rect rgba(239,246,255,0.14)
        Note over Pane,Cmd: El apretón de manos
        Pane->>Cmd: tabs_ready {tabId}
        Cmd->>Tabs: mark_ready: ready = true
        Tabs-->>Pane: primero el banner pendiente y luego tab.pending, en orden
        Tabs->>Tabs: flush_pending_commands
        Cmd->>Cmd: start_full_detection: WSL, Docker y adb, ya fuera del camino crítico
        Pane->>Cmd: frontend_ready {tabId}
        Cmd-->>Pane: true cuando hay PTY y la ventana se pudo enseñar
        Pane->>Pane: releaseInput: lo tecleado mientras tanto sale ahora
    end

    rect rgba(255,247,237,0.14)
        Note over Pane,PTY: Teclear tras cambiar el tamaño
        Pane->>Cmd: invoke pty_resize {tabId, cols, rows, exact}
        Cmd->>PTY: resize(viewport)
        Pane->>Cmd: invoke pty_input {tabId, data}
        opt shell con runtime de MSYS2 o Cygwin (Git Bash)
            PTY->>PTY: spare_first_key: una fila más y vuelta,<br/>para que el runtime no se coma la tecla
        end
        Cmd->>PTY: write(data)
    end
    Note over Lib,Pane: Al arrancar, el hilo session-prune (prune_orphaned_sessions) borra<br/>las carpetas de sesión de procesos que ya no existen
```


---

[IPC por dominio →](ipc-por-dominio.md)
