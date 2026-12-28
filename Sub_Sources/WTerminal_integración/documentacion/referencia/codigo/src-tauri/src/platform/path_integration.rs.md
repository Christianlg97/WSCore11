# `src-tauri/src/platform/path_integration.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/path_integration.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Integración del ejecutable en PATH (HKCU). Ajustes bloquea la casilla mientras se aplica: dos escrituras cruzadas dejaban entradas sueltas. El E2E guarda y repone una copia exacta de `HKCU\Environment\Path` y `HKCU\Software\WTerminal\PathIntegration`, porque el perfil aislado no cubre el registro.

**Lo que dice el propio archivo:**

> Permite invocar WTerminal como `wterminal` desde shells del usuario.
>
> Windows registra solo el PATH de HKCU y avisa a las aplicaciones del
> cambio. Linux crea un lanzador gestionado en `~/.local/bin` y añade esa
> carpeta a los perfiles de shell más comunes. No necesita permisos root.

*Rust · 1435 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `path_integration_set` | `enabled: bool` | `setPathIntegration` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) |  |
| `path_integration_status` | `—` | `getPathIntegration` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md), [`src/components/StorePanel.svelte`](../../../src/components/StorePanel.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PathIntegrationStatus` | estructura | — |
| `owned_by_other_copy` | función | Lo registrado es de otra copia de WTerminal (un portable junto a la instalada, por ejemplo) si apunta a otro sitio que sigue existiendo: al desinstalar esta copia no se toca, o la otra perdería su integración. Si ya no existe, nadie lo usa y se limpia como propio. |
| `path_with_tool_bins` | función | PATH de usuario con las carpetas `bin` de las herramientas centralizadas. Quita las que WTerminal añadió antes y ya no tocan, añade al final las que faltan (al final: no tapan nada que el usuario ya tuviera) y devuelve también cuáles son suyas: una carpeta que ya estaba en el PATH no se apunta como añadida, así que nunca se quita al desactivarlo. Un `;` final se conserva. |
| `survives_uninstall` | función | Al desinstalar, una carpeta de herramientas (una `bin` del PATH o el valor de una variable como `CARGO_HOME`) se queda si existe y no cae dentro de lo que el desinstalador va a borrar (`going_away`). Antes se quitaba todo aunque la carpeta propia se conservara: Rust dejaba de funcionar fuera de WTerminal hasta volver a abrirlo (29-11, VM nueva). |
| `VariableChange` | enumeración | Qué hacer con una variable de herramientas en el entorno del usuario. |
| `tool_variable_changes` | función | Variables de herramientas del entorno del usuario: las que WTerminal publicó antes (`previous`, con el valor que escribió) frente a las que necesitan ahora sus carpetas `bin` (`desired`). `current` lee el valor actual. Solo se toca lo propio: una variable que el usuario ya tenía (o cambió después a mano) no se pisa ni se borra, y tampoco se apunta como propia. Devuelve los cambios y la nueva lista de variables propias. |
| `sync_tool_bins` | función | Pone en el PATH del usuario las carpetas `bin` de «Herramientas y lenguajes nuevos» mientras la integración con el PATH esté activa, y las quita si se apaga la categoría o la integración: lo que se instala desde WTerminal se ve en cualquier terminal. Con ellas van las variables que esas carpetas necesitan (`PYTHONUSERBASE` para los lanzadores de `pip --user`): sin ella, `ipython` estaba en el PATH pero fallaba con «No module named 'IPython'». Nunca en pruebas (`LTERMINAL_E2E_DISABLE_PATH_AUTO`). |
| `notify_environment_changed` | función | Avisa a Windows (y a las ventanas abiertas) de que cambió una variable de entorno del usuario. Lo usan los ajustes de programas (22-11). |
| `broadcast_environment_change` | función | — |
| `status` | función | — |
| `set_enabled` | función | — |
| `forget_own_directory` | función | Quita del PATH la carpeta de esta copia, conste o no que la añadió WTerminal, y nada más. |
| `uninstall_cleanup` | función | Desinstalación: fuera la carpeta de WTerminal del PATH; las `bin` y las variables de herramientas que puso él, solo si apuntan a algo que el desinstalador va a borrar (`going_away`) o que ya no existe. Lo que se queda sigue apuntado como propio (`ToolBinDirs`, `ToolVariables`): una reinstalación lo reconoce, y una desinstalación posterior que borre la carpeta propia lo quita. Nunca vuelve a poner lo que el usuario quitó. |
| `in_shared_folder` | función | Carpetas del perfil que usa todo el mundo (ver `shared_user_folder`). Esta copia se abrió desde una carpeta donde cae cualquier descarga. |
| `ensure_default_enabled` | función | — |
| `registered_by_other_copy` | función | — |
| `forget_state` | función | Borra todo el estado de la integración (`RegisteredPath`, `AutoAdd`, carpetas y variables propias). Solo tras `set_enabled(false)`, que ya ha usado ese estado para saber qué quitar. |
| `sync_tool_bins` | función | — |
| `same_path` | función | — |
| `status` | función | — |
| `set_enabled` | función | — |
| `ensure_default_enabled` | función | — |
| `sync_tool_bins` | función | En Linux las carpetas de herramientas van, por ahora, solo delante en el PATH de WTerminal: el bloque gestionado de los perfiles de shell solo añade `~/.local/bin`. |
| `registered_by_other_copy` | función | En Linux no hay desinstalador que llame a esto. |
| `forget_state` | función | En Linux no hay desinstalador que llame a esto. |
| `update_block_for_test` | función | — |
| `status` | función | — |
| `set_enabled` | función | — |
| `ensure_default_enabled` | función | — |
| `sync_tool_bins` | función | — |
| `registered_by_other_copy` | función | — |
| `forget_state` | función | — |
| `ensure_default_enabled` | función | Registra WTerminal en el PATH la primera vez. La desactivación explícita en Ajustes se conserva entre inicios; la integración de otras aplicaciones sigue siendo responsabilidad de cada herramienta que las instala. |
| `uninstall_cleanup` | función | Desinstalación: quita su carpeta del PATH y las carpetas `bin` y variables de herramientas que apuntan a lo que el desinstalador borra (`going_away`, vacío si se conserva la carpeta propia), y olvida su estado. Lo que se queda en la carpeta propia (toolchains de Rust, programas…) sigue en el entorno del usuario: antes se quitaba todo y Rust dejaba de funcionar fuera de WTerminal (29-11). No se usa `set_enabled(false)`, que además guarda «el usuario la desactivó» (`AutoAdd = 0`): esa preferencia sobrevivía a la desinstalación y una reinstalación ya no se añadía sola al PATH. Si la integración es de otra copia, se queda como está (desinstalar esta le quitaba el PATH y las herramientas al portable), menos la carpeta de esta, que desaparece: con un portable abierto después, se quedaba (27-12). |

## Relaciones

**Usa:** [`src-tauri/src/config/install_dir.rs`](../config/install_dir.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/toolchain_store.rs`](../config/toolchain_store.rs.md)

**Lo usan:** [`src-tauri/src/config/programs.rs`](../config/programs.rs.md), [`src-tauri/src/config/programs_more.rs`](../config/programs_more.rs.md), [`src-tauri/src/config/settings.rs`](../config/settings.rs.md), [`src-tauri/src/config/store_adopt.rs`](../config/store_adopt.rs.md)

## Lo que garantizan sus pruebas

14 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- No se anade solo desde el escritorio ni descargas
- Una entrada sin wterminal dentro sobra
- Al desinstalar se queda lo que sigue existiendo y no se borra
- Conservar unas bin quita las demas y las sigue apuntando como propias
- Poner y quitar lo propio deja el path identico
- Publica la variable que necesita su bin y la apunta como propia
- Nunca pisa ni borra la variable del usuario
- Retira la propia al apagar y la actualiza si cambia la raiz
- Habilita automaticamente salvo que el usuario lo haya deshabilitado
- Al desinstalar no se toca lo registrado por otra copia
- Las carpetas de herramientas entran al final y solo salen las propias
- Compara rutas de windows sin caso ni separadores finales
- Modifica solo el bloque propio y es idempotente
- Usa la sintaxis de fish y rechaza bloques incompletos
