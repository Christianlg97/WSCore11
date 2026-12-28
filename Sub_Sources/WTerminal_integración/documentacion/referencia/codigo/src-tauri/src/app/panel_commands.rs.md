# `src-tauri/src/app/panel_commands.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/app/panel_commands.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): IPC de Biblioteca y Explorador; valida rutas visibles y escribe comandos en la pestaña.

**Lo que dice el propio archivo:**

> Los comandos de los dos paneles laterales: Scripts y Explorador.
>
> Port de los canales `scripts:*` y `explorer:*` de `electron/main.js`.
>
> Regla que atraviesa todo el módulo: el frontend nunca manda una ruta que el
> backend no le haya dado antes. Lo que se ejecuta, se abre o se borra tiene
> que estar en la lista blanca del último escaneo (`visible_item`), dentro de
> la carpeta que el explorador está enseñando o ser una ruta que el panel
> acaba de mostrar. Una ruta suelta se rechaza.

*Rust · 1417 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `explorer_cd` | `tab_id: String` | `cdToExplorerDir` | [`src/components/ExplorerSidebar.svelte`](../../../src/components/ExplorerSidebar.svelte.md) | `explorer:cd`: lleva la terminal a la carpeta que el explorador enseña. |
| `explorer_clip` | `tab_id: String, item_path: String, mode: String` | `clipEntry` | [`src/components/ExplorerSidebar.svelte`](../../../src/components/ExplorerSidebar.svelte.md) | `explorer:clip`: recuerda qué se ha copiado o cortado. |
| `explorer_create` | `tab_id: String, name: String, kind: String` | `createEntry` | [`src/components/ExplorerSidebar.svelte`](../../../src/components/ExplorerSidebar.svelte.md) | `explorer:create` |
| `explorer_follow` | `tab_id: String` | `followTab` | [`src/components/ExplorerSidebar.svelte`](../../../src/components/ExplorerSidebar.svelte.md) | `explorer:follow`: vuelve a seguir al directorio de la shell. |
| `explorer_list` | `tab_id: String, dir: Option<String>` | `listDirectory` | [`src/components/ExplorerSidebar.svelte`](../../../src/components/ExplorerSidebar.svelte.md) | `explorer:list` |
| `explorer_open` | `tab_id: String, item_path: String` | `openEntry` | [`src/components/ExplorerSidebar.svelte`](../../../src/components/ExplorerSidebar.svelte.md) | `explorer:open`: abre un archivo del explorador con la app del sistema, o entra en la carpeta si es un directorio. |
| `explorer_open_directory` | `tab_id: String, item_path: Option<String>, current_dir: Option<bool>` | `openDirectory` | [`src/components/ExplorerSidebar.svelte`](../../../src/components/ExplorerSidebar.svelte.md), [`src/components/ProjectsPanel.svelte`](../../../src/components/ProjectsPanel.svelte.md), [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md), [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md) | `explorer:openDirectory`: abre una CARPETA en el gestor de archivos del sistema. `current_dir=true` fuerza la carpeta cwd de la shell e ignora una navegación manual del panel lateral. Si no hay ningún gestor, se devuelve con qué se puede abrir o instalar, y la elección vuelve por `explorer_open_directory_with` con el identificador de la tabla, nunca con una ruta a un ejecutable. |
| `explorer_open_directory_with` | `tab_id: String, item_path: Option<String>, manager_id: String, remember: Option<bool>` | `openDirectoryWith` | [`src/components/ExplorerSidebar.svelte`](../../../src/components/ExplorerSidebar.svelte.md) | `explorer:openDirectoryWith`: abre la carpeta con el gestor que el usuario eligió de la lista. Llega el identificador de la tabla, no una ruta. |
| `explorer_paste` | `tab_id: String` | `pasteEntry` | [`src/components/ExplorerSidebar.svelte`](../../../src/components/ExplorerSidebar.svelte.md) | `explorer:paste` |
| `explorer_rename` | `tab_id: String, item_path: String, new_name: String` | `renameEntry` | [`src/components/ExplorerSidebar.svelte`](../../../src/components/ExplorerSidebar.svelte.md) | `explorer:rename` |
| `explorer_size` | `tab_id: String, item_path: String` | `folderSize` | [`src/components/ExplorerSidebar.svelte`](../../../src/components/ExplorerSidebar.svelte.md) | `explorer:size`: lo que ocupa una carpeta de la vista, cuando se pide. Como abrir o borrar, solo vale para una entrada de la carpeta que se enseña. |
| `explorer_trash` | `tab_id: String, item_path: String` | `trashEntry` | [`src/components/ExplorerSidebar.svelte`](../../../src/components/ExplorerSidebar.svelte.md) | `explorer:trash`: manda a la papelera, no borra. Es reversible desde el propio sistema, que es lo que el usuario espera de un explorador. |
| `scripts_cd` | `tab_id: String, item_path: String` | `cdToScript` | [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md) | `scripts:cd` |
| `scripts_cd_directory` | `tab_id: String, directory: String` | `cdToDirectory` | [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md) | `scripts:cdDirectory`: lleva la terminal a la carpeta que el panel está mostrando. La ruta se valida en backend antes de escribir el comando para que el panel no pueda convertir una entrada arbitraria en una orden. |
| `scripts_list` | `categories: Option<Vec<String>>` | `listScripts` | [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md) | `scripts:list` |
| `scripts_list_here` | `tab_id: String, categories: Option<Vec<String>>, depth: Option<i64>` | `listScriptsHere` | [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md) | `scripts:listHere` |
| `scripts_open` | `item_path: String` | `openScript` | [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md) | `scripts:open` |
| `scripts_pick_target` | `mode: String` | `pickTarget` | — | `scripts:pickTarget`. Elegir el archivo o la carpeta sobre la que actuará un script: muchas de las utilidades importadas esperan una ruta como argumento y sin ella no hacen nada útil. |
| `scripts_pin` | `item_path: String, pinned: bool` | `pinScript` | [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md) | `scripts:pin` |
| `scripts_run` | `tab_id: String, path: String, as_admin: Option<bool>, args: Option<String>` | `runScript` | [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md) | `scripts:run` |
| `system_drive_free_bytes` | `—` | `systemDriveFreeBytes` | [`src/lib/low-disk.ts`](../../../src/lib/low-disk.ts.md) | Bytes libres en la unidad del sistema, o `None` si no se puede medir. |
| `terminal_save_output` | `file_name: String, text: String` | `saveTerminalOutput` | [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md) | Guarda el historial de una terminal. La ruta sale del diálogo nativo y no de la interfaz: así un comando IPC no puede escribir en una ruta sin que nadie la haya elegido. El E2E, que no puede pulsar el diálogo, usa su propia ruta. |
| `window_request_attention` | `—` | `requestWindowAttention` | [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md) | Una orden larga terminó con la ventana en segundo plano: la barra de tareas avisa sin robar el foco. |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `launch_context` | función | — |
| `ScriptsPanel` | estructura | — |
| `e2e_save_output_path` | función | — |
| `ActionResult` | estructura | — |
| `ActionResult::ok` | función | — |
| `ActionResult::failed` | función | — |
| `ActionResult::failed_t` | función | Errores fijos que se muestran directamente en los paneles. Se resuelven antes de cruzar IPC; los diagnósticos de procesos externos siguen viajando tal cual porque no son frases del catálogo. |
| `preferred_script_environment` | función | Entorno preferido para ejecutar un script shell cuando hay que abrir una pestaña nueva. Si el usuario eligió uno en Ajustes, se respeta. Si no, y el script pide una familia unix (bash/sh/zsh), se prefieren las distribuciones WSL sobre Git Bash (Msys): así Git Bash no es el por defecto en Windows y el usuario trabaja en la distro que usa de verdad. Wine queda excluido: su aislamiento de filesystem lo hace inadecuado como opción por defecto. |
| `program_environment` | función | El entorno para lo que se ejecuta con un programa y no con una shell concreta (`scripts/runners.rs`): el que el usuario eligió para los scripts; si no, el suyo de siempre, y si ese es una distro o un REPL, PowerShell o cmd: los programas que instala WTerminal están en Windows. |
| `OpenDirectoryResult` | estructura | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`defaultScriptEnvironmentId`, `fileManagerId`, `scriptsHereDepth`

## Relaciones

**Usa:** [`src-tauri/src/app/state.rs`](state.rs.md), [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/config/settings.rs`](../config/settings.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/explorer/files.rs`](../explorer/files.rs.md), [`src-tauri/src/explorer/mod.rs`](../explorer/mod.rs.md), [`src-tauri/src/explorer/viewers.rs`](../explorer/viewers.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/scripts/mod.rs`](../scripts/mod.rs.md), [`src-tauri/src/terminal/console_ui.rs`](../terminal/console_ui.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)

**Lo usan:** [`src-tauri/src/app/external_open.rs`](external_open.rs.md), [`src-tauri/src/config/skins.rs`](../config/skins.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)

## Lo que garantizan sus pruebas

6 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La profundidad pedida manda sobre la preferencia
- El entorno de scripts no elige wine ni entornos no automaticos
- Un programa se abre en la shell elegida la de siempre o una del equipo
- Un panel vacio lleva los topes de profundidad
- El resultado de una accion viaja con los nombres esperados
- La biblioteca no inyecta operaciones de la release

## Textos traducidos

Usa 13 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`console.asAdmin` · `error.folderNotInView` · `error.noFolderOpen` · `error.noShell` · `error.noTab` · `error.notAuthorised` · `error.notInView` · `error.nothingCopied` · `error.replNotShell` · `error.writeFailed` · `explorer.unknownManager` · `scripts.openFailed` · `verb.run`

</details>
