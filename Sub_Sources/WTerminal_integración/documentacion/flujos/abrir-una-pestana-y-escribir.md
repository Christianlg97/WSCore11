# WTerminal · Flujo: abrir una pestaña y escribir una orden

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Abrir una pestaña y escribir

> Qué pasa desde que pulsas «+» hasta que la shell te enseña su prompt, y desde
> que tecleas `dir` hasta que la salida aparece en pantalla.

## Lo que ve el usuario

1. Pulsa «+» (o `Ctrl+Shift+T`, o la paleta › «Nueva pestaña»).
2. Aparece una pestaña con el nombre del entorno y, enseguida, el banner y el
   prompt en la misma carpeta en la que estaba la pestaña anterior.
3. Teclea `dir` e Intro: la salida va apareciendo según la escribe la shell.

## Parte 1: crear la pestaña

| # | Dónde | Qué pasa |
|---|---|---|
| 1 | [`Toolbar.svelte`](../referencia/codigo/src/components/Toolbar.svelte.md) / atajo en [`App.svelte`](../referencia/codigo/src/App.svelte.md) (`runAppAction('newTab')`) | Pide una pestaña del entorno actual. |
| 2 | [`appState.svelte.ts`](../referencia/codigo/src/lib/appState.svelte.ts.md) › `createTab` | Pasa por `enqueueTabLifecycle`: crear, cerrar y cambiar de entorno van **en fila**, nunca a la vez (dos pulsaciones rápidas no crean pestañas cruzadas). |
| 3 | [`api.ts`](../referencia/codigo/src/lib/api.ts.md) › `createTab` | `invoke('tabs_create', { envId, paneCount })`. |
| 4 | [`commands.rs`](../referencia/codigo/src-tauri/src/app/commands.rs.md) › `tabs_create` | Elige el entorno (el pedido o el de fábrica) y **hereda la carpeta** de la pestaña activa (`active_cwd`): abrir WSL desde un cmd en `C:\proyecto` empieza en `/mnt/c/proyecto`. |
| 5 | [`tabs.rs`](../referencia/codigo/src-tauri/src/terminal/tabs.rs.md) › `create_tab_with_panes` | Registra la pestaña como pendiente (`tab-N`), con el tamaño de la última ventana conocida, y la marca como activa. |
| 6 | `tabs.rs` › `spawn_pty` | Sube la **generación** de la pestaña (la salida de una sesión anterior de esa pestaña se descarta después), calcula la carpeta de arranque ([`spawn_cwd.rs`](../referencia/codigo/src-tauri/src/terminal/spawn_cwd.rs.md)) y prepara los archivos de la sesión ([`session_files.rs`](../referencia/codigo/src-tauri/src/terminal/session_files.rs.md): alias, ayuda, banner, colores e integración de la shell). |
| 7 | [`pty.rs`](../referencia/codigo/src-tauri/src/terminal/pty.rs.md) | Arranca la shell en una pseudoconsola (ConPTY en Windows, `portable-pty`) en un hilo aparte, para no bloquear la ventana; un hilo **lector** lee lo que escribe la shell y otro **espera** a que termine. |
| 8 | `commands.rs` → `api.ts` → `appState` | Devuelve el resumen (`id`, nombre, entorno); la pestaña se añade a `tabs` y se monta su [`TerminalPane.svelte`](../referencia/codigo/src/components/TerminalPane.svelte.md). |
| 9 | `TerminalPane.svelte` | Crea xterm.js, mide columnas y filas reales y llama a `tabs_ready`: hasta entonces el backend **retiene la salida** (si llegara antes de que xterm exista, se perdería). Con `frontend_ready` se libera la entrada. |
| 10 | La shell | Carga el archivo de inicio de WTerminal (una sola línea tecleada: `build_init_invocation`), pinta el banner y su prompt. |

## Parte 2: escribir una orden y ver la salida

| # | Dónde | Qué pasa |
|---|---|---|
| 1 | xterm.js en `TerminalPane.svelte` | Cada tecla llega a `term.onData`. Si la línea empieza por `:` y es Intro, va al [flujo de las órdenes internas](orden-interna.md) y **no** a la shell. |
| 2 | `api.ts` › `sendInput` | `invoke('pty_input', { tabId, data })`. Es una de las tres llamadas de alta frecuencia que no se registran una a una en el log. |
| 3 | `commands.rs` › `pty_input` | Descarta entradas enormes (`MAX_PTY_INPUT_CHARS`), anota que el usuario escribió (`note_user_input`, para las marcas y el aviso de pestaña ocupada) y lo escribe en la pseudoconsola (`tabs.rs` › `write`). |
| 4 | La shell | Ejecuta `dir` y escribe su salida en la pseudoconsola. |
| 5 | Hilo lector de `tabs.rs` | Lee los bytes, los convierte a texto sin partir caracteres UTF-8 ([`stream.rs`](../referencia/codigo/src-tauri/src/terminal/stream.rs.md)), detecta la carpeta actual (OSC 7 y prompts conocidos, [`current_dir.rs`](../referencia/codigo/src-tauri/src/terminal/current_dir.rs.md)) y emite el evento **`pty-data`** con la generación de la sesión. |
| 6 | [`App.svelte`](../referencia/codigo/src/App.svelte.md) › `api.onData` | Junta los trozos que llegan seguidos en una sola escritura (`outputBatches`, hasta `OUTPUT_BATCH_MAX`) y los encola **por pestaña** (`outputQueues`): una pestaña lenta no frena a las demás y el orden nunca se altera. Descarta lo de una generación vieja. |
| 7 | `TerminalPane.svelte` | Escribe en xterm.js, que lo interpreta (colores, cursor, OSC 133 de las [marcas de orden](../uso/marcas-de-orden.md), Sixel) y lo pinta en el siguiente fotograma. Ajusta el ancho si una línea larga lo pide (columnas protegidas, reflow). |
| 8 | `App.svelte` | Emite `winslim:terminal-output-busy` y, al parar la salida, `winslim:terminal-output-idle`: con eso el explorador sigue la carpeta y la pestaña sabe si está «ocupada». |

## Diagrama

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuario
    participant TP as TerminalPane.svelte
    participant AS as appState.svelte.ts
    participant C as app/commands.rs
    participant T as terminal/tabs.rs
    participant S as La shell en ConPTY
    U->>AS: «+» o Ctrl+Shift+T
    AS->>C: tabs_create(envId, paneCount)
    alt el entorno guardado ya no existe
        C-->>AS: None, y se usa el entorno automático
    else entorno válido
        C->>T: create_tab_with_panes, en la carpeta de la pestaña activa
        T->>S: spawn_pty (cmd, pwsh, wsl.exe…)
        alt la shell no arranca
            T-->>TP: pty-data «[No se pudo iniciar …]» en rojo
            Note over T: log_warn<br/>«No se pudo spawnear el pty»
        else arranca
            T-->>AS: TabSummary
            AS->>TP: monta xterm en su casilla
            TP->>C: tabs_ready
            C->>T: mark_ready: banner y lo que esperaba en cola
            C->>C: start_full_detection (WSL, Docker, adb), solo la primera vez
            S-->>T: prompt
            T-->>TP: pty-data
        end
    end
    U->>TP: dir e Intro
    TP->>C: pty_input
    opt la shell aún no ha sacado el prompt
        T->>T: lo escrito espera en cola y sale en orden
    end
    C->>T: escribe en la ConPTY
    S-->>T: salida
    T-->>TP: pty-data, en orden por pestaña
    TP-->>U: se pinta (y las marcas OSC 133 delimitan la orden)
    opt exit o Ctrl+D
        S-->>T: termina
        T-->>TP: pty-exit(code)
        TP->>AS: cierra la pestaña, y con la última, la aplicación
    end
```

## Si algo falla

| Síntoma | Dónde mirar |
|---|---|
| La pestaña se queda en blanco | ¿Llegó `pty-data`? Si no, la shell no arrancó (ruta, permisos, WSL apagado): ver [problemas conocidos](../uso/problemas-conocidos/README.md). Si llegó y no se ve: cola del frontend, tamaño o repintado ([matriz de síntomas](../arquitectura/flujos-de-ejecucion/matriz-de-sintomas-y-primera-evidencia.md)). |
| El eco de lo que escribo sale en otra fila | Filas de ConPTY y de xterm distintas durante un cambio de tamaño ([flujo de entrada, cursor y teclado](../arquitectura/flujos-de-ejecucion/flujo-de-entrada-cursor-y-teclado.md)). |
| La pestaña se cierra al instante | La shell terminó (código en el log `pty-exit`); ver [al terminar la shell](../uso/pestanas/al-terminar-la-shell.md). |

## En los registros

«Pestaña creada» (`tabId`, `envId`), el arranque de la PTY con su duración, `ipc.tabs_create`, y al cerrar `pty-exit` con el código de la shell. Desde la página, `window.__wtTerminalState` y `__wtPendingIpc` dan el estado en vivo ([diagnóstico desde la página](../sistema/datos-y-registros/diagnostico-desde-la-pagina-wtpendingipc-wtterminalstate.md)).

## Qué lo prueba

Casi toda la suite `focused`: arranque, `new-tab-echo` (el eco de la primera orden pegado al prompt, también forzando la carrera), `horizontal`, `horizontal-read` (leer una línea larga sin que la vista se mueva sola), `long-input`, `input-follow`, `scrollback-output`, `tiny-grow`, `command-marks` y el recorrido completo de cada entorno en la etapa de compilar (ver [pruebas](../desarrollo/pruebas/README.md)).

## Para profundizar

- [Flujo global: de la ventana al prompt](../arquitectura/flujos-de-ejecucion/flujo-global-de-la-ventana-al-prompt.md)
- [Flujo de salida PTY](../arquitectura/flujos-de-ejecucion/flujo-de-salida-pty.md) y [de entrada, cursor y teclado](../arquitectura/flujos-de-ejecucion/flujo-de-entrada-cursor-y-teclado.md)
- [Flujo de una pestaña y las carreras de cierre](../arquitectura/flujos-de-ejecucion/flujo-de-una-pestana-y-las-carreras-de-cierre.md)
- [Diagrama: arranque, ciclo de una pestaña y PTY/ConPTY](../arquitectura/diagramas/arranque-ciclo-de-una-pestana-y-pty-conpty.md)
