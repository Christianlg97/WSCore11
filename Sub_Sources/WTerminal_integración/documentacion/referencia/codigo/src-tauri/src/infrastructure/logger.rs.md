# `src-tauri/src/infrastructure/logger.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/infrastructure/logger.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Eventos y métricas estructurados en `main.log`.

**Lo que dice el propio archivo:**

> Logger simple a archivo, sin dependencias externas de logging.
> Escribe en `<userData>/logs/main.log` con rotación por tamaño.
>
> Port de `electron/main/logger.js`. Se conserva el formato de línea exacto
> para que los logs de la versión Electron y los de esta se puedan leer con
> las mismas herramientas.

*Rust · 282 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Level` | enumeración | — |
| `SESSION_ID` | estática | Id corto que identifica esta ejecución de la app dentro del archivo de log (que es acumulativo entre arranques): sirve para distinguir de un vistazo dónde empieza y termina cada sesión. |
| `log_dir` | función | — |
| `write` | función | — |
| `banner` | función | Banner visual (varias líneas separadas por "====") para los eventos que más importa poder ubicar de un vistazo al ojear el archivo: arranque y cierre de la app, sobre todo. No es un nivel de log distinto, es "info" con formato especial. |

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](../config/paths.rs.md)

## Lo que garantizan sus pruebas

3 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El id de sesion son seis caracteres base36
- Base36 coincide con number tostring 36
- Los niveles se ordenan de error a debug
