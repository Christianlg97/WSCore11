# `src-tauri/src/config/plugins.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/plugins.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Inventario y operaciones del sistema de plugins.

**Lo que dice el propio archivo:**

> Extensiones declarativas instaladas por el usuario.
>
> Los plugins no cargan DLL ni ejecutan código dentro del proceso. Un
> `plugin.json` puede aportar tecnologías/REPL; LTerminal valida todos sus
> campos y sigue aplicando la detección de PATH habitual. Esto mantiene una
> frontera de seguridad clara y permite deshabilitar o eliminar un plugin sin
> dejar binarios enganchados a la aplicación.

*Rust · 350 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `plugins_install` | `manifest_path: String` | `installPlugin` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) |  |
| `plugins_list` | `—` | `listPlugins` | — |  |
| `plugins_remove` | `id: String` | `removePlugin` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) |  |
| `plugins_set_enabled` | `id: String, enabled: bool` | `setPluginEnabled` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PluginTechnology` | estructura | — |
| `PluginTransfer` | estructura | Parte portable de un plugin. Se guarda el manifest, nunca los ejecutables del usuario: al restaurar se vuelve a comprobar que cada tecnología siga siendo declarativa y que sus binarios estén en el PATH. |
| `PluginInfo` | estructura | — |
| `valid_id` | función | — |
| `export_bundle` | función | — |
| `import_bundle` | función | — |
| `enabled_technologies` | función | — |

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](paths.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/environments/languages.rs`](../environments/languages.rs.md)

## Lo que garantizan sus pruebas

2 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Los ids de plugin son portables y acotados
- Un manifest declarativo se puede validar y transportar
