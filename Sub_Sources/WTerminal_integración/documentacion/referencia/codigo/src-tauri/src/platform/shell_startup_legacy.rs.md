# `src-tauri/src/platform/shell_startup_legacy.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/shell_startup_legacy.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Lo que las versiones anteriores añadían al arranque de las shells (AutoRun de cmd, perfiles, `.bashrc`…) para el banner, y cómo se quita.

**Lo que dice el propio archivo:**

> Lo que las versiones anteriores añadían al arranque de las shells para
> pintar el banner en las consolas traspasadas (un bloque entre marcas en sus
> archivos y un paso en el AutoRun de cmd), y cómo se quita. Ahora lo escribe el
> servidor de traspaso (`handoff_banner`) y las shells no se tocan.

*Rust · 351 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `without_block` | función | El texto sin el bloque, como estaba. |
| `autorun_without` | función | El AutoRun sin el paso, como estaba. |
| `undo_at_startup` | función | Al arrancar y al desinstalar. Un archivo al que ahora no se llega (una distribución de WSL que no arranca) se queda apuntado para la próxima. |
| `undo` | función | Quita el paso de cmd y el bloque de cada archivo apuntado. |

## Relaciones

**Usa:** [`src-tauri/src/platform/registry_hive.rs`](registry_hive.rs.md)

**Lo usan:** [`src-tauri/src/app/startup.rs`](../app/startup.rs.md)

## Lo que garantizan sus pruebas

7 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Cada archivo vuelve a como estaba
- Un archivo al que no se llega espera a la proxima vez
- El autorun conserva lo de los demas y su tipo
- Los archivos de wsl se reconocen
- El paso del autorun se quita este donde este
- Un bloque sin final no se toca
- Lo de despues del bloque se conserva
