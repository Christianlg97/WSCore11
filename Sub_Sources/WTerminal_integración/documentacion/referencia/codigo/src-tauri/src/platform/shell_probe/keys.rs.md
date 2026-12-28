# `src-tauri/src/platform/shell_probe/keys.rs`

[Documentación](../../../../../../README.md) › [Referencia del código](../../../../README.md) › `src-tauri/src/platform/shell_probe/keys.rs`

**Qué es** (del [mapa del código](../../../../../../arquitectura/mapa-del-codigo/README.md)): El turno de las pruebas y las claves que usan, con su limpieza (también lo de una prueba que se cortó).

**Lo que dice el propio archivo:**

> Las claves que las pruebas ponen en el registro de verdad del usuario, que
> es donde mira el Explorador: solo con su propio nombre, y se quitan al
> terminar. Si el proceso muere a mitad, las quita la siguiente pasada, o
> Windows al cerrar la sesión.

*Rust · 234 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Turn` | estructura | — |
| `Turn::take` | función | — |
| `SHOWN_APPS` | constante | Las aplicaciones que Windows ya ha enseñado al usuario para cada extensión. |
| `APP_NAMES` | constante | Los nombres que ha leído de los programas. |
| `leftovers` | función | Las claves de las pruebas que hay en el registro. |
| `Scratch` | estructura | — |
| `Scratch::new` | función | — |
| `Scratch::write` | función | Escribe un valor. La clave o el valor tienen que llevar el nombre de las pruebas: lo demás no se toca. |
| `Scratch::class` | función | Un texto en las clases del usuario. |
| `Scratch::mirror` | función | Pone de verdad lo que el código de WTerminal escribió en un registro de pruebas, con el nombre de las pruebas en vez del suyo. |

## Relaciones

**Usa:** [`src-tauri/src/platform/registry_hive.rs`](../registry_hive.rs.md), [`src-tauri/src/platform/script_associations.rs`](../script_associations.rs.md)
