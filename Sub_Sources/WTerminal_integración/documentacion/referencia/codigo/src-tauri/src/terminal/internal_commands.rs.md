# `src-tauri/src/terminal/internal_commands.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/internal_commands.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Analiza comandos internos de la aplicación.

**Lo que dice el propio archivo:**

> Parser estricto de comandos de la aplicación. No interpreta sintaxis de la
> shell: acepta líneas completas con `:` y el alias público del desarrollador.

*Rust · 279 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `InternalCommand` | estructura | — |
| `parse` | función | — |

## Relaciones

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md)

## Lo que garantizan sus pruebas

7 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La terminal predeterminada solo se maneja por orden en windows
- Fijar y desfijar chats
- Reconoce el vocabulario y normaliza espacios
- El tamano de la interfaz y los atajos tienen su orden
- No secuestra comandos de shell ni ordenes incompletas
- Reconoce el credito del desarrollador sin distinguir mayusculas ni arroba
- El credito de colaborador solo se acepta en windows
