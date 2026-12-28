# `src-tauri/src/scripts/pins.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/scripts/pins.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Favoritos persistentes de scripts.

**Lo que dice el propio archivo:**

> Scripts anclados al panel.
>
> Módulo nuevo, con el mismo trato que los repositorios anclados de Proyectos:
> una lista de rutas en `settings.json`, fuera de `Preferences` porque no es un
> ajuste con rango que validar sino una colección que crece.
>
> Lo que aporta sobre la lista normal: un script anclado se ve SIEMPRE, esté
> donde esté el panel. La biblioteca puede tener cientos de archivos y el modo
> «Aquí» enseña los de la carpeta de la pestaña; sin anclar, llegar a los
> cuatro que uno usa a diario obliga a filtrar cada vez.
>
> Un anclado conserva su carpeta (`rel_dir`), su tipo y su origen, así que el
> panel puede seguir agrupándolos igual que a los demás.

*Rust · 232 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MAX_PINNED` | constante | Tope de anclados. No es una limitación técnica: un panel con doscientos "anclados" ya no destaca nada, que es justo lo que se busca al anclar. |
| `load` | función | Las rutas ancladas, tal y como están guardadas. No se comprueba aquí que existan: eso lo hace `resolve`, que es quien va a tocar el disco. |
| `toggle` | función | Añade o quita una ruta y devuelve la lista resultante. |
| `same_path` | función | Windows no distingue mayúsculas ni el sentido de las barras en las rutas. Sin esto, el mismo script anclado desde dos vistas distintas se guardaría dos veces y "desanclar" solo quitaría una. |
| `contains` | función | — |
| `patch` | función | El patch que hay que guardar en `settings.json`. |
| `resolve` | función | Convierte las rutas ancladas en entradas completas del panel. |

## Relaciones

**Usa:** [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md), [`src-tauri/src/scripts/types.rs`](types.rs.md)

## Lo que garantizan sus pruebas

9 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Sin nada guardado no hay anclados y no es un error
- Anclar dos veces el mismo script no lo duplica
- Lo ultimo anclado queda al final
- Desanclar quita solo ese
- En windows la misma ruta escrita distinto es la misma
- Al pasarse del tope cae lo mas antiguo
- Un anclado que ya no existe se cae de la lista sin avisar
- Un anclado conserva su carpeta su tipo y su origen
- El patch guarda la lista bajo la clave de ajustes
