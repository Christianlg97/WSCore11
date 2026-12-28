# `src-tauri/src/config/settings.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/settings.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Lectura/escritura de configuración de aplicación.

**Lo que dice el propio archivo:**

> Configuración persistente de la app, guardada como JSON simple en
> `<userData>/settings.json`.
>
> Port de `electron/main/settings.js`. Mantiene el mismo formato de archivo y
> la misma estrategia de respaldo, así que una instalación que venga de la
> versión Electron arranca con su configuración intacta.

*Rust · 331 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `settings_path` | función | — |
| `load_settings` | función | Lee la configuración. Un archivo ausente es lo normal en el primer arranque y devuelve un objeto vacío; uno corrupto intenta primero la copia `.bak`. |
| `save_settings` | función | Guarda un parche parcial. Los llamantes guardan solo lo que cambian (por ejemplo, la carpeta de scripts); fusionarlo evita borrar otras preferencias como `autoStartDocker` al modificar una opción distinta. |
| `save_key` | función | Atajo para guardar una sola clave. |
| `string_setting` | función | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`autoStartDocker`, `themeId`

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](paths.rs.md), [`src-tauri/src/config/toolchain_store.rs`](toolchain_store.rs.md), [`src-tauri/src/platform/path_integration.rs`](../platform/path_integration.rs.md)

**Lo usan:** [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/config/preferences.rs`](preferences.rs.md), [`src-tauri/src/config/store_adopt.rs`](store_adopt.rs.md), [`src-tauri/src/platform/first_run.rs`](../platform/first_run.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)

## Lo que garantizan sus pruebas

5 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Guardados simultaneos no se pisan ni pierden claves
- Un parche no borra las claves que no toca
- El archivo final es json reabrible
- No queda ningun temporal ni respaldo tras guardar
- Las rutas derivadas cuelgan del destino
