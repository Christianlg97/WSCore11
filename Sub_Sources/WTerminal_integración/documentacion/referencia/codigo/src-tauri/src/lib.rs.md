# `src-tauri/src/lib.rs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src-tauri/src/lib.rs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Migra datos, prepara PATH/estado, construye Tauri, registra IPC y crea la primera pestaña en `setup`. Antes de todo instala un runtime asíncrono propio (`install_async_runtime`, `async_worker_threads`: 4 hilos por núcleo, entre 16 y 64): Tauri ejecuta los comandos síncronos `#[tauri::command(async)]` dentro de esos hilos, y con los de fábrica (uno por núcleo) ocho comandos esperando dejaban la app sin atender ningún otro comando asíncrono, guardar las preferencias incluido.

**Lo que dice el propio archivo:**

> LTerminal / WTerminal — backend.
>
> Migración de `electron/main.js` (Electron + node-pty) a Tauri 2 + Rust.
> Cada módulo anota de qué archivo de la versión anterior viene, para poder
> cotejarlos mientras dure la migración.

*Rust · 1054 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `run` | función | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`startAsAdmin`

## Relaciones

**Usa:** [`src-tauri/src/app/state.rs`](app/state.rs.md), [`src-tauri/src/config/i18n.rs`](config/i18n.rs.md), [`src-tauri/src/config/preferences.rs`](config/preferences.rs.md), [`src-tauri/src/platform/mod.rs`](platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](platform/traits.rs.md), [`src-tauri/src/platform/windows_integration.rs`](platform/windows_integration.rs.md), [`src-tauri/src/terminal/stream.rs`](terminal/stream.rs.md)

## Lo que garantizan sus pruebas

4 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El runtime asincrono tiene margen para comandos que esperan
- Los comandos de almacenamiento no ocupan hilos del runtime
- Todo comando registrado tiene su puente en api ts
- Api ts no invoca comandos que el backend no registra

## Textos traducidos

Usa 1 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`app.adminTitle`

</details>
