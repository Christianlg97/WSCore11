# `src-tauri/src/config/skins.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/skins.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Temas instalables (`.wterminal-theme`): valida el archivo entero, lo guarda, retira y exporta, y lleva los de ejemplo.

**Lo que dice el propio archivo:**

> Temas instalables: cambian la interfaz entera (colores, colocación y CSS).
>
> Un tema es un solo archivo `.wterminal-theme` (JSON). Es declarativo como
> los plugins: no lleva código, y aquí se valida entero antes de guardarlo.
> El CSS lo acota además la ventana (`src/lib/skin.ts`), que no deja tapar los
> avisos de permiso.

*Rust · 1084 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `skins_export` | `id: String` | `exportSkin` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | El archivo de un tema, para usarlo de plantilla o compartirlo. Devuelve la ruta elegida en el diálogo del sistema, o nada si se cancela. |
| `skins_install` | `path: String` | `installSkin` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | Instala el archivo elegido y devuelve su id con la lista nueva. |
| `skins_remove` | `id: String` | `removeSkin` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) |  |
| `skins_save` | `skin: serde_json::Value, replace: bool` | `saveSkin` | [`src/lib/appState.svelte.ts`](../../../src/lib/appState.svelte.ts.md) | Guarda el tema que se hace en el editor de Ajustes. `replace`: es uno que ya se estaba retocando; sin él, un id repetido no pisa el de otro. |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SkinLayout` | estructura | Dónde va cada parte de la ventana. Lo que no se diga queda como de fábrica. |
| `SkinBar` | estructura | Qué va en cada lado de una barra: sus botones o `menu:<id>`. |
| `SkinMenu` | estructura | Varios botones de una barra recogidos en uno que los despliega. |
| `SkinStyle` | estructura | Un recolor del tema, con nombre: otros colores para la misma ventana. Es opcional y se elige aparte; lo que no diga sale de los colores del tema. |
| `SkinShell` | estructura | Los colores de la terminal en las pestañas de una clase de shell. Lo que no diga es como en todas. |
| `Skin` | estructura | — |
| `SkinEntry` | estructura | — |
| `banner_accent` | función | El acento con el que se imprime el banner: el del tema instalable y su estilo, si hay, y aclarado con el alto contraste. Es la misma cadena que pinta la ventana (`skinPreferences` y `highContrastPreferences`). |
| `parse` | función | Lee y valida un tema. Los errores los lee quien lo escribe: dicen qué campo. |
| `list` | función | Los de ejemplo y los instalados. Van con las preferencias, para que la ventana salga ya con su tema, sin un primer dibujo con el de siempre. |
| `export_bundle` | función | Los instalados, para un perfil; los de ejemplo ya están en todas partes. |
| `import_bundle` | función | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`accentColor`, `fastfetchColor`, `skinId`, `skinStyle`, `themeHighContrast`

## Relaciones

**Usa:** [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/config/paths.rs`](paths.rs.md), [`src-tauri/src/config/preferences.rs`](preferences.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/platform/system_info.rs`](../platform/system_info.rs.md)

## Lo que garantizan sus pruebas

16 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Los de ejemplo son validos y distintos
- Los de ejemplo estan completos
- Las plantillas de la guia son validas
- Los estilos son opcionales y se validan
- El banner lleva el acento del tema su estilo y el alto contraste
- Un tema minimo deja todo como de fabrica
- Lo que no vale se rechaza diciendo el campo
- Los botones no salen de su barra ni se repiten
- Cada propiedad de una ficha tiene su tipo y su limite
- Los menus y cada clase de terminal se validan
- El vocabulario no se contradice
- Guardar desde el editor no pisa otro sin decirlo
- Instalar actualizar y quitar
- Un tema exportado se vuelve a instalar igual
- Un archivo enorme o que no es archivo no se lee
- Los colores admitidos son ajustes que existen
