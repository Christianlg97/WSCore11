# `src-tauri/src/terminal/semantic_zones.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/semantic_zones.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Separa marcadores semánticos de acciones/progreso de los bytes visibles.

**Lo que dice el propio archivo:**

> Parser pasivo de las zonas semánticas OSC 133.
>
> WezTerm usa estas marcas para distinguir prompt, entrada y salida. WTerminal
> no cambia el texto que recibe xterm ni exige que la shell las emita: este
> módulo solo conserva los escapes partidos entre lecturas y publica los
> metadatos que estén completos. Una shell que no usa OSC 133 sigue teniendo
> exactamente el comportamiento anterior.

*Rust · 174 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SemanticZoneKind` | enumeración | — |
| `SemanticZoneKind::as_str` | función | — |
| `SemanticZoneEvent` | estructura | — |
| `SemanticZoneSplitter` | estructura | — |
| `SemanticZoneSplitter::new` | función | — |
| `SemanticZoneSplitter::reset` | función | — |
| `SemanticZoneSplitter::push` | función | Busca `ESC ] 133 ; <A\|B\|C\|D> [;payload] BEL/ST` sin retirar nada de la salida. El backend puede usar los eventos para seleccionar bloques o mejorar el scrollback, mientras xterm sigue recibiendo los bytes originales y decide cómo representar cualquier escape desconocido. |

## Relaciones

**Lo usan:** [`src-tauri/src/terminal/tabs.rs`](tabs.rs.md)

## Lo que garantizan sus pruebas

4 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Reconoce las cuatro transiciones y conserva payload
- Recompone una marca partida y acepta st
- Conserva tambien el prefijo partido entre lecturas
- Ignora codigos desconocidos y se reinicia
