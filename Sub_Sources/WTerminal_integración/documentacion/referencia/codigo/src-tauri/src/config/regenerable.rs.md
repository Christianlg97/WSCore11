# `src-tauri/src/config/regenerable.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/regenerable.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Limpieza de lo que se puede volver a generar (24-11): cachés de la carpeta propia (`clearable_cache_paths`), descargas del panel (`clearable_category_dir`, solo si la carpeta no es peligrosa), caché de detección y copia rotada del registro. **`regenerable_sizes`** y **`regenerable_clean`** (en `spawn_blocking`) y **`auto_clean_if_due`**, que con `regenerableAutoClean` limpia al arrancar cada `regenerableAutoCleanDays` días (apunta la última vez en `regenerable-last-clean.txt`).

**Lo que dice el propio archivo:**

> Limpieza de lo que WTerminal puede volver a generar (24-11, Romen:
> «centralizar todo, de forma opcional, pero hacerlo por default […]
> limpiar cachés y archivos regenerables»).
>
> La carpeta propia (`toolchain_store`) ya reúne lo que descargan y crean
> las herramientas, y «Vaciar cachés» vacía su parte de cachés. Esto suma, en
> una sola limpieza que se elige por partes:
>
> | Parte | Qué borra | Qué pasa después |
> |---|---|---|
> | `caches` | Las cachés de la carpeta propia (npm, pip, Go…) | Se vuelven a descargar al hacer falta |
> | `downloads` | Lo que bajan las acciones del panel (instaladores, zips) | Se vuelve a bajar si se repite la acción |
> | `detection` | La caché de detección (entornos, discos, hardware, programas) | La próxima detección tarda un poco más |
> | `logs` | La copia rotada del registro (`main.log.1`) | Nada: el registro actual se queda |
>
> Los temporales de sesión ya se borran solos al arrancar
> (`session_files::prune_orphaned_sessions`). Nada de esto toca programas
> instalados, ajustes, chats ni proyectos. Con `regenerableAutoClean`
> (apagado de fábrica) se hace sola al arrancar cada
> `regenerableAutoCleanDays` días, con las partes que marcan sus ajustes.

*Rust · 274 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `regenerable_clean` | `kinds: Vec<Regenerable>` | `regenerableClean` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | Limpia las partes elegidas; devuelve los bytes liberados. |
| `regenerable_sizes` | `—` | `regenerableSizes` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | Lo que ocupa cada parte. |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Regenerable` | enumeración | Una parte de la limpieza. |
| `RegenerableSize` | estructura | Lo que ocupa cada parte (para enseñarlo antes de limpiar). |
| `sizes` | función | — |
| `clean` | función | Limpia las partes pedidas y devuelve los bytes liberados. |
| `auto_clean_if_due` | función | Al arrancar, en segundo plano: con `regenerableAutoClean` (apagado de fábrica), limpia lo marcado si ya pasaron los días. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`regenerableAutoClean`, `regenerableAutoCleanDays`, `regenerableCleanCaches`, `regenerableCleanDetection`, `regenerableCleanDownloads`, `regenerableCleanLogs`

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](paths.rs.md), [`src-tauri/src/config/preferences.rs`](preferences.rs.md), [`src-tauri/src/config/toolchain_store.rs`](toolchain_store.rs.md)

## Lo que garantizan sus pruebas

4 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La limpieza automatica espera sus dias
- Cada casilla de la limpieza automatica es la de su parte
- La deteccion y el registro son archivos concretos
- Borrar dice lo liberado
