# `src-tauri/src/platform/linux/path.rs`

[Documentación](../../../../../../README.md) › [Referencia del código](../../../../README.md) › `src-tauri/src/platform/linux/path.rs`

**Qué es** (del [mapa del código](../../../../../../arquitectura/mapa-del-codigo/README.md)): Rutas y herramientas en Linux.

*Rust · 46 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `find_executable` | función | — |

## Lo que garantizan sus pruebas

2 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Rechaza comandos con caracteres de control
- Encuentra un archivo ejecutable
