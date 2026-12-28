# WTerminal · Fronteras y fuentes de verdad

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Mapa del código](README.md)

## Fronteras y fuentes de verdad

| Dato | Dueño | Consumidores | Cómo cambia |
|---|---|---|---|
| Pestañas y sesión de shell | `TabManager` en `terminal/tabs.rs` | `AppStore`, `TerminalPane` | IPC `tabs_*`, eventos `tab-closed` y `env-changed` |
| Bytes de salida | PTY y su lector en `terminal/pty.rs` | cola de `App.svelte`, xterm | `pty-data` o `pty-clear` con `tabId` |
| Cursor y edición | shell conectada a la PTY | xterm refleja lo recibido | `onData` → `pty_input` → eco de la shell |
| Geometría visible | `TerminalPane.svelte` | xterm y PTY | `fitAndReport` → `pty_resize`; el host posee el scroll horizontal |
| Preferencias persistentes | `config/preferences.rs` | `AppStore` y componentes | `settings_get/save/reset` |
| Catálogo de instalación | `packages/actions.rs` y `packages/commands.rs` | `DependenciesPanel` | `install_catalog/list/check/refresh` |
| Inventario de entornos | `environments/mod.rs` y `AppState` | selector, dependencias | `env_list/refresh`, evento `envs-updated` |
| Archivos y proyectos | backend `explorer`, `scripts`, `projects` | paneles | comandos de cada dominio; el backend revalida las rutas |

`src/lib/api.ts` es el puente único: encapsula `invoke` y `listen`. El
nombre de cada comando se registra en `src-tauri/src/lib.rs` mediante
`generate_handler!`. Un componente no debe construir un nombre IPC propio.
Las funciones del backend comprueban los datos recibidos: que una tarjeta o
una ruta exista en el frontend no constituye autorización.

---

[Mapa de directorios →](mapa-de-directorios.md)
