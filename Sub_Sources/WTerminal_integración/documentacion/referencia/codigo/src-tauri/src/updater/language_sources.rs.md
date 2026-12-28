# `src-tauri/src/updater/language_sources.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/updater/language_sources.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Los orígenes sin una orden que liste lo pendiente (23-12): pipx, herramientas globales de .NET, Composer, GHCup, MSYS2 y las descargas oficiales (Kotlin, ADB, Composer). Lee la versión instalada y la compara con la publicada (`probes`); `package_updates` los consulta en paralelo con los demás.

**Lo que dice el propio archivo:**

> Orígenes de actualizaciones que no tienen una sola orden que liste lo
> pendiente (23-12, ESTANDARIZAR: todos los orígenes avisan y se actualizan
> igual): pipx, las herramientas globales de .NET, Composer, GHCup, MSYS2 y
> lo que WTerminal descarga de webs oficiales (Kotlin, ADB, Composer).
>
> Como en `package_updates`, todo es de solo lectura: se lee la versión
> instalada y se compara con la publicada. Lo que no se puede saber no
> avisa (`None`), y un origen roto no afecta a los demás.

*Rust · 648 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `probes` | función | — |

## Relaciones

**Usa:** [`src-tauri/src/config/identity.rs`](../config/identity.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md)

## Lo que garantizan sus pruebas

7 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Pipx deja fuera lo fijado y lo que no es de pypi
- Dotnet lee la tabla en cualquier idioma y la ultima estable
- Composer cuenta solo lo que su boton puede subir
- Ghcup msys2 y adb leen sus formatos
- Los nombres raros no llegan a una url
- Sin respuesta de nadie no se dice que esta al dia
- Los origenes de este equipo
