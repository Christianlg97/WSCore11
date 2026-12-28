# WTerminal · Detección de entornos y WSL

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Detección de entornos y WSL

La primera pestaña no espera a la detección completa: el arranque solo busca
las shells del sistema y el resto (WSL, lenguajes, Docker, Android, IA) llega
después, en un hilo aparte y en paralelo.

```mermaid
---
config:
  flowchart:
    subGraphTitleMargin:
      top: 6
      bottom: 26
    wrappingWidth: 320
---
flowchart TB
  classDef ui fill:#dbeafe,stroke:#1d4ed8,color:#0b1f4d
  classDef rust fill:#ffedd5,stroke:#c2410c,color:#431407
  classDef os fill:#e5e7eb,stroke:#374151,color:#111827
  classDef dec fill:#fef9c3,stroke:#a16207,color:#422006
  classDef thr fill:#fef3c7,stroke:#b45309,color:#451a03
  classDef ok fill:#d1fae5,stroke:#047857,color:#022c22
  classDef err fill:#fee2e2,stroke:#b91c1c,color:#450a0a
  classDef evt fill:#fae8ff,stroke:#a21caf,color:#3b0764

  subgraph ARR["1 · Arranque rápido"]
    direction TB
    Q1["lib.rs setup<br/>detect_environments(quick = true)"]:::rust
    Q2["detect_system_shells<br/>cmd · PowerShell · pwsh · Git Bash · MSYS2"]:::rust
    Q3["Inventario mínimo: ya se puede<br/>abrir la primera pestaña"]:::ok
    Q1 --> Q2 --> Q3
  end

  subgraph HILO["2 · Hilo env-detect"]
    direction TB
    H0["tabs_ready › AppState::start_full_detection<br/>una sola vez por proceso"]:::rust
    H1["espera startup_detection_defer<br/>para no competir con el primer prompt"]:::thr
    H2["maybe_start_docker_on_windows"]:::rust
    H3["publish_without_wsl<br/>detect_environments_without_wsl"]:::rust
    H4["refresh_environments<br/>detect_environments(quick = false)"]:::rust
    H0 --> H1 --> H2 --> H3 --> H4
  end

  subgraph FULL["3 · Pasada completa: detect_environments_with"]
    direction TB
    F0["refresh_system_path · ensure_adb_on_path<br/>virtualization::reset_cache<br/>wsl::reset_cache_unless_fresh"]:::rust
    subgraph PAR["En paralelo"]
      direction LR
      W["WSL · zoom A<br/>detect_wsl_environments"]:::thr
      L["Lenguajes<br/>detect_language_environments<br/>− broken_python_launchers"]:::thr
      D["Docker<br/>detect_docker_environments<br/>solo si hay docker en el PATH"]:::thr
      A["Android<br/>detect_android_environments<br/>adb devices"]:::thr
      P["detect_pkg_manager"]:::thr
    end
    F1["IA · zoom B<br/>detect_ai_environments<br/>CLIs de IA y un chat por modelo de Ollama"]:::rust
    F0 --> PAR --> F1
  end

  subgraph WSLZ["Zoom A · wsl.rs"]
    direction TB
    S1["get_wsl_context<br/>wsl.exe --list --quiet<br/>LISTING_TIMEOUT 5 s, un reintento"]:::os
    S2["parse_installed_distros"]:::rust
    S3["probe_distro por distro<br/>wsl.exe -d X --exec sh LISTING_SCRIPT"]:::os
    S4{"¿responde?"}:::dec
    S5["shells · gestor de paquetes<br/>marcadores de ble.sh y plugins de zsh"]:::ok
    S8{"SHELL_PROBE: ¿ve la carpeta<br/>temporal en /mnt?"}:::dec
    S9["host_files_hidden<br/>la pestaña abre como Docker:<br/>banner sí, alias y ayuda no"]:::rust
    S6["«sin comprobar»<br/>FIRST_PROBE_TIMEOUT 30 s<br/>y RETRY_PROBE_TIMEOUT 10 s agotados"]:::err
    S7["tabs.rs heal_unverified_wsl<br/>reintenta al abrir la pestaña"]:::rust
    S1 --> S2 --> S3 --> S4
    S4 -->|sí| S5 --> S8
    S8 -->|no| S9
    S4 -->|no, en frío| S6 --> S7
  end

  subgraph AIZ["Zoom B · ai.rs"]
    direction TB
    I1["path_env::which<br/>PATH o known_install_location"]:::rust
    I2["Claude Code: ~/.local/bin, npm<br/>o %APPDATA%/Claude/claude-code/…"]:::os
    I3["installed_ollama_models<br/>manifiestos en OLLAMA_MODELS o ~/.ollama"]:::os
    I1 --> I2
  end

  INV["Inventory<br/>envs · default_env_id · docker_daemon_ready<br/>android_device_count · pkg_manager"]:::ok
  EV1(["emit envs-updated parcial, sin WSL"]):::evt
  EV2(["emit envs-updated completo"]):::evt
  UI["Interfaz: selector de pestañas<br/>y menú de entornos"]:::ui
  PRE["begin_install_prefetch: precarga de Dependencias<br/>salvo en modo de bajo consumo"]:::rust

  Q3 -.-> H0
  H3 --> EV1
  H4 --> FULL
  FULL --> INV --> EV2
  EV1 -.-> UI
  EV2 -.-> UI
  EV2 --> PRE
  UI ~~~ WSLZ
  PRE ~~~ AIZ

  style ARR fill:#c2410c14,stroke:#c2410c
  style HILO fill:#b4530914,stroke:#b45309
  style FULL fill:#c2410c14,stroke:#c2410c
  style PAR fill:#b4530914,stroke:#b45309,stroke-dasharray:5 4
  style WSLZ fill:#37415114,stroke:#374151,stroke-dasharray:5 4
  style AIZ fill:#37415114,stroke:#374151,stroke-dasharray:5 4
```


---

[← IPC por dominio](ipc-por-dominio.md) · [Entorno y dependencias, con sus sondas →](entorno-y-dependencias-con-sus-sondas.md)
