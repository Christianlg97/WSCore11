# `src-tauri/src/platform/windows_shell_legacy.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/windows_shell_legacy.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Lo que registraban las versiones 1 a 6 de lo de fábrica en los tipos de archivo de otras aplicaciones, y cómo se devuelve a como estaba.

**Lo que dice el propio archivo:**

> Lo que registraban las versiones anteriores (hasta la 6 de lo de fábrica)
> para el doble clic, y cómo se deshace.
>
> Cambiaban el verbo predeterminado, el «Abrir» y el icono de los tipos de
> archivo de otras aplicaciones y fijaban la elección de «Abrir con». Al
> actualizar todo eso vuelve a como estaba, y lo que el usuario tenía
> encendido se registra de nuevo con lo que Windows documenta
> (`script_associations`).

*Rust · 387 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `read` | función | Lo que tenía encendido cada extensión. |
| `undo` | función | Deja el registro como estaba antes de esas versiones. Lo que no escribieron ellas no se toca. |

## Relaciones

**Usa:** [`src-tauri/src/platform/registry_hive.rs`](registry_hive.rs.md), [`src-tauri/src/platform/script_associations.rs`](script_associations.rs.md)

**Lo usan:** [`src-tauri/src/platform/windows_shell_extras.rs`](windows_shell_extras.rs.md)

## Lo que garantizan sus pruebas

4 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Lo que habia encendido se lee del registro
- Deshacer deja los tipos de archivo de los demas como estaban
- La eleccion que hizo el usuario despues no se toca
- Al actualizar queda encendido lo mismo sin tocar a los demas
