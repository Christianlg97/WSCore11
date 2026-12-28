# WTerminal · Arquitectura

[WTerminal](../../README.md) › [Documentación](../README.md) › [Arquitectura](README.md)

## Arquitectura

Dos lados con una separación estricta: un backend en Rust que es el único que
toca el sistema, y un frontend en Svelte que solo pinta.

El banner se imprime una sola vez como salida normal del PTY dentro de
`terminal-host`, por lo que comparte scrollback, cursor y selección con la
shell sin superponerse a ellos. Este README concentra la documentación
mantenida del repositorio.

El recorrido operativo, con el orden de arranque, el ciclo de vida de una
pestaña, la frontera IPC, los procesos, el actualizador y los límites de
confianza está desarrollado en este README. El
[mapa de arquitectura](mapa-del-codigo/README.md#mapa-de-archivos-llamadas-y-mantenimiento) permite seguir esos recorridos
por archivos y funciones concretos.

```
src-tauri/src/
├── app/                     Arranque, estado y comandos Tauri
├── config/                  Identidad, rutas, preferencias, migración e i18n
├── environments/            Shells, WSL, Docker, Android y lenguajes
├── explorer/                Explorador y catálogo de visores
├── infrastructure/          Procesos y caché de PATH compartidos
├── packages/                Catálogo y acciones de instalación
├── platform/                Adaptadores compilados de Windows y Linux
├── projects/                GitHub y panel de proyectos
├── scripts/                 Escaneo, favoritos y lanzamiento de scripts
├── system/                  Modelos y políticas del sistema
├── terminal/                PTY, pestañas, flujo y sesiones
├── updater/                 Actualización de la aplicación
├── default_settings.toml    Valores de fábrica auditables
└── locales/                 Catálogos de traducción

src/
├── lib/api.ts               Único punto que conoce los nombres de los comandos
├── lib/appState.svelte.ts   Estado compartido de la interfaz
└── components/              Terminal, barra, y los cinco paneles
```

### Diagramas de conjunto

Compatibles con [mermaid.live](https://mermaid.live). El primero sitúa cada
pieza en su proceso y sus fronteras; el segundo sigue el arranque en el orden
real; el tercero, una tecla de ida y vuelta.

#### Mapa de capas, procesos y fronteras

```mermaid
---
config:
  flowchart:
    subGraphTitleMargin:
      top: 6
      bottom: 26
---
flowchart TB
  classDef user fill:#fce7f3,stroke:#be185d,color:#500724
  classDef ui fill:#dbeafe,stroke:#1d4ed8,color:#0b1f4d
  classDef ipc fill:#ede9fe,stroke:#6d28d9,color:#2e1065
  classDef rust fill:#ffedd5,stroke:#c2410c,color:#431407
  classDef os fill:#e5e7eb,stroke:#374151,color:#111827
  classDef data fill:#dcfce7,stroke:#15803d,color:#052e16
  classDef net fill:#cffafe,stroke:#0e7490,color:#083344

  subgraph QUIEN["Quién pide algo"]
    direction LR
    U(["👤 Usuario<br/>teclado · ratón · arrastrar"]):::user
    EXT(["Explorador, scripts o una IA<br/>wterminal open/run/edit · wterminal --ctl"]):::user
  end

  subgraph WV["msedgewebview2.exe · interfaz Svelte (solo pinta)"]
    direction LR
    APP["App.svelte<br/>onMount: se suscribe a los eventos<br/>y lanza app.load()"]:::ui
    PANE["TerminalPane.svelte (una por pestaña)<br/>xterm.js + FitAddon<br/>colas de entrada y salida por tabId"]:::ui
    PANELS["Paneles<br/>Ajustes · Entorno y dependencias<br/>Proyectos · Scripts · Explorador<br/>Chat · Paleta de comandos"]:::ui
    STATE["lib/appState.svelte.ts<br/>pestañas · preferencias<br/>cola de guardado de Ajustes"]:::ui
    API["lib/api.ts<br/>el único que conoce los nombres IPC<br/>invokeLogged: mide y registra cada llamada"]:::ui
    APP --> PANE & PANELS --> STATE --> API
  end

  subgraph IPC["Frontera IPC de Tauri 2 (JSON)"]
    direction LR
    INV{{"invoke(comando, args)<br/>pty_input {tabId, data} · pty_resize {tabId, cols, rows}<br/>install_run {tabId, actionId} · settings_save {incoming}…<br/>→ Result&lt;T, String&gt;"}}:::ipc
    EVT{{"eventos (emit → listen)<br/>pty-data {tabId, data} · pty-exit {tabId, code}<br/>pty-clear · tab-closed · env-changed · envs-updated<br/>update-progress · agent-chat-* · external-open"}}:::ipc
  end

  subgraph RS["wterminal.exe · backend Rust (toca el sistema)"]
    direction LR
    LIB["lib.rs › run()<br/>generate_handler! registra<br/>todos los comandos"]:::rust
    ST["app/state.rs › AppState<br/>TabManager · entornos<br/>cachés de detección"]:::rust
    TABS["terminal/tabs.rs<br/>create_tab · spawn_pty<br/>hilos pty-queue-* por pestaña"]:::rust
    PTY["terminal/pty.rs + stream.rs<br/>hilo lector · Utf8Decoder<br/>ClearSplitter → PtyEvent"]:::rust
    DOM["Dominios<br/>packages · config · environments<br/>projects · explorer · scripts<br/>updater · system"]:::rust
    PLAT["platform/windows · platform/linux<br/>registro · elevación (gsudo)<br/>PATH · integración con el SO"]:::rust
    LIB --> ST --> TABS --> PTY
    ST --> DOM --> PLAT
    DOM -- "escribe la orden a la vista" --> TABS
  end

  subgraph SO["Sistema operativo"]
    direction LR
    CON["conpty.dll + OpenConsole.exe<br/>la pseudoconsola"]:::os
    SH["Shells y programas<br/>cmd · PowerShell · pwsh · WSL<br/>Git Bash · REPL · CLI de IA"]:::os
    MGR["Gestores de paquetes<br/>WinGet · Chocolatey · Scoop<br/>pip · npm · cargo · gem · dotnet"]:::os
    REG["Registro de Windows<br/>Environment (Path y variables)<br/>Uninstall · menús del Explorador"]:::os
    CON <--> SH --> MGR
  end

  subgraph DATA["Datos en disco"]
    direction LR
    CFG[("%APPDATA%\WTerminal<br/>settings.json · perfiles<br/>diario de la carpeta propia")]:::data
    LOGS[("Registros y sesión<br/>logs/ · ui-N-ini.cmd / ui-N-fin.cmd<br/>banners de cada pestaña")]:::data
    STORE[("Carpeta propia<br/>…\entornos (la que se elija)<br/>cache · herramientas · toolchains · programas")]:::data
  end

  NET(["Red<br/>GitHub Releases (manifiesto firmado)<br/>orígenes de WinGet · PyPI · npm · NuGet"]):::net

  U -- "teclas y clics" --> APP
  EXT -- "tubería con nombre o argumentos" --> LIB
  API == "invoke" ==> INV ==> LIB
  LIB -. "Ok(valor) o Err(texto traducido)" .-> API
  TABS -. "emit" .-> EVT -. "listen → colas por pestaña" .-> PANE
  PTY == "bytes de la tecla" ==> CON
  CON == "salida VT" ==> PTY
  PLAT -- "lee y escribe" --> REG
  DOM -- "lee y guarda" --> CFG
  LIB -- "log_info! · log_error!" --> LOGS
  DOM -- "variables y PATH propios" --> STORE
  MGR -- "instala en" --> STORE
  MGR -- "descarga" --> NET
  DOM -- "updater: comprueba firmas" --> NET

  style QUIEN fill:#be185d14,stroke:#be185d
  style WV fill:#1d4ed814,stroke:#1d4ed8
  style IPC fill:#6d28d914,stroke:#6d28d9,stroke-dasharray:5 4
  style RS fill:#c2410c14,stroke:#c2410c
  style SO fill:#37415114,stroke:#374151
  style DATA fill:#15803d14,stroke:#15803d
```

#### Arranque, en el orden real

```mermaid
---
config:
  flowchart:
    subGraphTitleMargin:
      top: 6
      bottom: 26
---
flowchart TD
  classDef rust fill:#ffedd5,stroke:#c2410c,color:#431407
  classDef ui fill:#dbeafe,stroke:#1d4ed8,color:#0b1f4d
  classDef dec fill:#fef9c3,stroke:#a16207,color:#422006
  classDef exit fill:#f3f4f6,stroke:#6b7280,color:#111827,stroke-dasharray:4 3
  classDef thr fill:#fef3c7,stroke:#b45309,color:#451a03
  classDef data fill:#dcfce7,stroke:#15803d,color:#052e16
  classDef ipc fill:#ede9fe,stroke:#6d28d9,color:#2e1065

  START(["wterminal.exe arranca<br/>main.rs → lib.rs › run()"]):::rust

  subgraph CLI["1 · Modos sin ventana"]
    direction TB
    C1{"¿--ctl?"}:::dec -- "sí" --> X1["agent_control::run_cli<br/>una IA maneja WTerminal"]:::exit
    C1 -- "no" --> C2{"¿AGENT_GUIDE_ARG?"}:::dec -- "sí" --> X2["agent_guide::guide → stdout"]:::exit
    C2 -- "no" --> C3{"¿desinstalar o<br/>instalar WebView2?"}:::dec -- "sí" --> X3["uninstall_cleanup · uninstall_report<br/>webview2::install_command"]:::exit
    C3 -- "no" --> C4["open_contract::parse_cli(args)"]:::rust --> C5{"external_open::dispatch"}:::dec
    C5 -- "Exit(code): ya hay una ventana<br/>y se le pasó la petición" --> X4["send_to_running → sale"]:::exit
  end

  subgraph PRE["2 · Antes de la ventana"]
    direction TB
    P1["install_async_runtime · apply_runtime_argument_overrides"]:::rust
    P2["migrate_local_data<br/>datos de versiones anteriores"]:::rust
    P3{"¿--import-profile?"}:::dec -- "sí" --> P3b["import_profile_file<br/>(si falla, sale con 1)"]:::rust
    P4{"¿hay que relanzarse elevado?"}:::dec -- "sí" --> X5["relaunch_elevated_on_start → return"]:::exit
    P5["prewarm_hardware_info · github::shared_client<br/>pty::sideloaded_conpty · logger::banner ARRANQUE"]:::rust
    P6{"webview2::ensure_runtime"}:::dec -- "UserExit" --> X6["sale con 1"]:::exit
    P7["toolchain_store::refresh_environment<br/>variables + PATH de la carpeta propia"]:::rust
    P8["ai_cli_defaults::install"]:::rust
    P9["path_env::refresh_system_path<br/>PATH del registro → proceso"]:::rust
    P10["AppState::new()"]:::rust
    P1 --> P2 --> P3
    P3 -- "no" --> P4
    P3b --> P4
    P4 -- "no" --> P5 --> P6 -- "Ready / Missing (se registra)" --> P7 --> P8 --> P9 --> P10
  end

  T1[["hilo session-prune<br/>prune_orphaned_sessions"]]:::thr
  T2[["hilo regenerable-clean<br/>auto_clean_if_due"]]:::thr
  P8 -.-> T1
  P8 -..-> T2

  subgraph SETUP["3 · Builder › setup"]
    direction TB
    S1["tabs.attach_app · agent_control::start<br/>external_open::start_server (tubería)"]:::rust
    S2["first_run::pending · path_integration::ensure_default_enabled<br/>startup::schedule: Explorador, terminal predeterminada y herramientas"]:::rust
    S3["schedule_auto_profile"]:::rust
    S4{"¿petición de arranque<br/>o pestaña adoptada?"}:::dec
    S5["tabs.create_tab(entorno, cwd)<br/>la primera pestaña: su PTY espera a la medición"]:::rust
    S6["window.set_title<br/>«Administrador: WTerminal» si está elevado"]:::rust
    S1 --> S2 --> S3 --> S4 -- "entorno por defecto o el pedido" --> S5 --> S6
    S4 -- "adopt_at_startup" --> S6
  end
  T3[["hilo default-terminal-repair"]]:::thr
  T4[["hilo update-startup<br/>commands_update::on_startup"]]:::thr
  T5[["hilo programs-warm-up"]]:::thr
  S2 -.-> T3
  S6 -.-> T4 & T5

  subgraph FE["4 · Interfaz (WebView2)"]
    direction TB
    F1["App.svelte › onMount<br/>api.onData · onClear · onExit · onTabClosed<br/>onEnvironmentChanged · onAgentControl · onExternalOpen"]:::ui
    F2["app.load(): Promise.all<br/>listTabs · getPreferences · getAppInfo"]:::ui
    F3["TerminalPane: xterm + fitAndReport<br/>pty_resize con la medición real"]:::ui
    F4["tabs_ready · frontend_ready<br/>la ventana se enseña"]:::ui
    F5["checkForUpdateOnStartup → checkPackageUpdatesOnStartup"]:::ui
    F1 --> F2 --> F3 --> F4
    F1 --> F5
  end

  SPAWN["tabs.rs › spawn_pty<br/>solo con viewport_confirmed"]:::rust
  RUN(["Bucle de eventos de Tauri"]):::rust
  END(["RunEvent::Exit / WindowEvent::Destroyed<br/>tabs.shutdown · session_files::cleanup · banner CIERRE"]):::exit

  START --> C1
  C5 -- "StartWindow / StartWindowAdopt / sin CLI" --> P1
  P10 --> S1
  S6 --> RUN --> F1
  F3 -- "invoke pty_resize {cols, rows}" --> SPAWN
  RUN --> END

  style CLI fill:#a1620714,stroke:#a16207,stroke-dasharray:5 4
  style PRE fill:#c2410c14,stroke:#c2410c
  style SETUP fill:#c2410c14,stroke:#c2410c
  style FE fill:#1d4ed814,stroke:#1d4ed8
```

#### Una tecla, de ida y vuelta

```mermaid
---
config:
  sequence:
    width: 240
    actorMargin: 36
---
sequenceDiagram
  autonumber
  actor U as Usuario
  box rgba(219,234,254,0.14) Interfaz · WebView2
    participant X as xterm.js<br/>(TerminalPane)
    participant A as lib/api.ts<br/>sendInput · onData
  end
  box rgba(255,237,213,0.14) Backend Rust
    participant C as app/commands.rs<br/>pty_input
    participant T as terminal/tabs.rs<br/>TabManager
    participant R as terminal/pty.rs<br/>hilo lector
  end
  box rgba(229,231,235,0.14) Sistema
    participant P as ConPTY<br/>(OpenConsole)
    participant S as Shell<br/>(cmd, pwsh, bash…)
  end

  U->>X: pulsa «d»
  X->>X: captura de atajos (¿es de la app?) y luego term.onData("d")
  X->>A: sendInput(tabId, "d")
  Note over A: inputQueues: una promesa<br/>por pestaña. Si cambió<br/>la época (pestaña<br/>reiniciada), lo pendiente<br/>se descarta.
  A->>C: invoke("pty_input", {tabId, data: "d"})
  C->>C: rechaza si data supera MAX_PTY_INPUT_CHARS
  C->>T: note_user_input · write(tabId, data)
  T->>P: bytes UTF-8 por la tubería de entrada
  P->>S: tecla
  S-->>P: eco «d» como secuencias VT
  P-->>R: bytes (una lectura puede cortar un carácter)
  R->>R: Utf8Decoder.push: guarda el carácter a medias
  R->>R: ClearSplitter.push: separa los «clear» de la shell
  alt PtyEvent::Data(texto)
    R->>T: on_event(Data)
    T-->>A: emit("pty-data", {tabId, data})
    A->>A: outputBatches: junta trozos de la misma época<br/>(hasta OUTPUT_BATCH_MAX)
    A->>X: term.write(lote, callback)
    X-->>U: la «d» se ve
  else PtyEvent::Clear
    T-->>A: emit("pty-clear", {tabId})
    A->>X: vacía pantalla y scrollback (nueva época de salida)
  end
  opt la shell termina
    T-->>A: emit("pty-exit", {tabId, code})
    A->>X: estado de la pestaña: terminada (código)
  end
```


---

[Tecnologías →](tecnologias/README.md)
