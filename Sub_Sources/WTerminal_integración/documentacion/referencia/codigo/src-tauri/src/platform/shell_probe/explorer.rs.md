# `src-tauri/src/platform/shell_probe/explorer.rs`

[Documentación](../../../../../../README.md) › [Referencia del código](../../../../README.md) › `src-tauri/src/platform/shell_probe/explorer.rs`

**Qué es** (del [mapa del código](../../../../../../arquitectura/mapa-del-codigo/README.md)): Lo que se le pide a la shell de Windows: el menú de un archivo, «Abrir con», abrirlo, su icono y su tipo, y si sale la pregunta.

**Lo que dice el propio archivo:**

> Lo que hace el Explorador, con su misma API.

*Rust · 434 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MenuItem` | estructura | Una entrada de un menú: lo que se lee, su verbo y si lleva dibujo. |
| `Handler` | estructura | «Abrir con»: una aplicación que Windows recomienda para un tipo. |
| `Target` | enumeración | Dónde se pulsa con el botón derecho. |
| `menu_of` | función | El menú del botón derecho. |
| `click` | función | Pulsa una entrada del menú del botón derecho. |
| `open_with` | función | Lo que ofrece «Abrir con» para una extensión, en su orden. |
| `choose_in_open_with` | función | Elige una aplicación en «Abrir con» para unos archivos. |
| `open` | función | Abre algo como el doble clic y como Win+R: un archivo, un programa o una dirección. |
| `Outcome` | enumeración | Lo que hace Windows al abrir un archivo. |
| `double_click` | función | Doble clic en un archivo. |
| `choose` | función | Una aplicación de «Abrir con» para un archivo. |
| `looks` | función | Cómo enseña el Explorador un archivo: su tipo y su icono. |
| `draws` | función | Si Windows saca un dibujo de un icono del registro (`archivo,número`). |
| `split_command_line` | función | Una línea de órdenes, partida como la parte Windows. |

## Relaciones

**Usa:** [`src-tauri/src/infrastructure/process.rs`](../../infrastructure/process.rs.md), [`src-tauri/src/platform/script_associations.rs`](../script_associations.rs.md)

**Lo usan:** [`src-tauri/src/platform/explorer_menus.rs`](../explorer_menus.rs.md)
