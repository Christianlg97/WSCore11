# WTerminal · Almacenamiento y cachés

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Almacenamiento y cachés

```mermaid
flowchart TD
  ST["config/toolchain_store.rs status"] --> AL["app_locations: ajustes, logs,<br/>WebView2, runtime del portable, Clink"]
  ST --> CA["cachés propias bajo effective_root<br/>(%LOCALAPPDATA%/WTerminal/entornos o toolchainStoreDir)"]
  ST --> EX["external_locations + external_sizes<br/>cargo, rustup, npm, pip, winget, Ollama, discos WSL"]
  CA --> Cat{"¿la categoría tiene carpeta propia?<br/>(toolchainStoreCategoryDirs)"}
  Cat -->|"sí"| CD["esa carpeta"]
  Cat -->|"no"| RD["la carpeta común"]
  CD --> OV
  RD --> OV["overrides_for por Category: cachés, descargas, IA,<br/>herramientas e historial"]
  OV --> Own{"¿el usuario ya fijó la variable?<br/>(PIP_CACHE_DIR, npm_config_cache…)"}
  Own -->|"sí"| Keep["se respeta la suya"]
  Own -->|"no"| Set["se pone la de WTerminal"]
  Set --> XP["extra_path_dirs + process::set_extra_path:<br/>bin de las herramientas nuevas delante en el PATH"]
  Set --> RE["refresh_environment: solo procesos de WTerminal<br/>(el registro del usuario no se toca)"]
  ST --> UI["SettingsPanel.svelte: tarjeta settings-storage-tip<br/>para qué sirve, si se puede borrar y qué pasa"]
  UI --> FT["floating-tip.ts placeFloatingTip + fitFloatingTip<br/>coordenadas de ventana, siempre dentro del panel"]
  UI --> CL{"«Vaciar cachés»"}
  CL --> CC["clear_caches: solo las cachés propias;<br/>descargas, modelos e historial no"]
  BOOT["arranque"] --> PR["session_files.rs prune_orphaned_sessions<br/>%TEMP%/wterminal/PID de procesos que ya no existen"]
```


---

[← Enlaces de la salida](enlaces-de-la-salida.md) · [Paleta de comandos →](paleta-de-comandos.md)
