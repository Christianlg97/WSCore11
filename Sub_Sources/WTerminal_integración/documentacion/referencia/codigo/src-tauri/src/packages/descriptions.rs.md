# `src-tauri/src/packages/descriptions.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/packages/descriptions.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Descripciones legibles de acciones.

**Lo que dice el propio archivo:**

> Finalidad de las herramientas del catálogo.
>
> Este módulo no sabe cómo se instala nada. Esa separación es deliberada:
> una descripción debe ayudar a decidir si el programa sirve para el trabajo
> del usuario; requisitos, permisos, repositorios y avisos pertenecen a
> `InstallAction::hint`.

*Rust · 414 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `action_description` | función | Texto breve, específico y estable para la finalidad de una herramienta. Los alias de Windows y Linux comparten descripción para que las dos builds presenten el mismo producto aunque cambie el instalador. |

## Lo que garantizan sus pruebas

1 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Los ciclos comparten descripcion
