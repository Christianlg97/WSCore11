# `src-tauri/src/platform/shell_probe/tests.rs`

[Documentación](../../../../../../README.md) › [Referencia del código](../../../../README.md) › `src-tauri/src/platform/shell_probe/tests.rs`

**Qué es** (del [mapa del código](../../../../../../arquitectura/mapa-del-codigo/README.md)): Esas pruebas: cada extensión en su menú y en «Abrir con», doble clic, carpetas, discos, Win+R, direcciones, sin el ejecutable y al quitarla.

**Lo que dice el propio archivo:**

> WTerminal en el Explorador, comprobado con el Explorador.

*Rust · 618 líneas*

## Relaciones

**Usa:** [`src-tauri/src/app/open_contract.rs`](../../app/open_contract.rs.md), [`src-tauri/src/platform/explorer_menus.rs`](../explorer_menus.rs.md), [`src-tauri/src/platform/registry_hive.rs`](../registry_hive.rs.md), [`src-tauri/src/platform/script_associations.rs`](../script_associations.rs.md), [`src-tauri/src/platform/windows_shell_extras.rs`](../windows_shell_extras.rs.md), [`src-tauri/src/scripts/runners.rs`](../../scripts/runners.rs.md)

## Lo que garantizan sus pruebas

14 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Cada extension tiene su entrada y sale en abrir con
- Un archivo llega entero desde el menu abrir con y doble clic
- Varios archivos a la vez se abren todos
- Las carpetas y los discos se abren en su sitio
- Cualquier archivo se abre con wterminal menos los programas
- La extension de otra aplicacion la decide el usuario
- Sin proponerse no abre nada con doble clic
- Los bat y cmd se siguen ejecutando sin preguntar
- Se abre desde win r una direccion y un acceso directo
- Sin su ejecutable lo de los demas sigue funcionando
- Al quitarla el explorador queda como estaba
- Cada tipo de archivo tiene un icono que se dibuja
- Ajustes lee todas las extensiones sin hacer esperar
- Un verbo de la extension tapa al del mismo nombre de cualquier archivo
