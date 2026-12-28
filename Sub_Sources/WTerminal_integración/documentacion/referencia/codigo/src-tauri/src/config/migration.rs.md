# `src-tauri/src/config/migration.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/migration.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Traslada datos de ubicaciones anteriores al slug estable.

**Lo que dice el propio archivo:**

> Unifica los datos creados bajo el nombre visible de la app con la ruta
> estable basada en su slug. Solo migra configuración y la biblioteca de
> scripts; cachés del motor web y logs antiguos no se duplican.
>
> Port de `electron/main/userDataMigration.js`. Sigue haciendo falta después
> de dejar Electron: la instalación existente de un usuario puede tener sus
> ajustes en `%APPDATA%\WinSlim Terminal` en vez de en el slug. Esa carpeta
> antigua se conserva como origen de migración aunque la marca actual sea WTerminal.

*Rust · 227 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MigrationReport` | estructura | — |
| `migrate_user_data` | función | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`autoStartDocker`, `themeId`

## Lo que garantizan sus pruebas

5 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- No migra cuando las dos rutas son la misma
- Conserva las claves que solo estan en una de las dos
- No reescribe si el resultado es identico
- Copia los scripts que faltan sin pisar los existentes
- Una migracion completada no vuelve a recorrer el origen
