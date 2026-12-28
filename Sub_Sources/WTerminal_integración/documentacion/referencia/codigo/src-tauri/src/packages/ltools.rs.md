# `src-tauri/src/packages/ltools.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/packages/ltools.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Catálogo y ejecución de acciones LTools (`ltools-actions-v1` de `wtools-cli.exe actions list --format json`). Tolerante a versiones nuevas de Tools: ignora campos desconocidos, descarta solo las acciones mal formadas o inseguras y recorta (no rechaza) por encima de `MAX_ACTIONS` (1000); hasta 4 MB y 15 s (`CATALOG_TIMEOUT`). `order_candidates`: `LTOOLS_PATH`, después el PATH y, entre las copias descubiertas, primero los CLI y después la más reciente por fecha de modificación.

**Lo que dice el propio archivo:**

> Integración opcional con LTools / WTools.
>
> LTools publica un catálogo declarativo (`ltools-actions-v1`) para que los
> hosts no tengan que duplicar sus botones ni construir comandos de shell.
> Este módulo solo consume la lista de acciones del ejecutable encontrado en
> el PATH. No descarga nada, no instala nada y nunca ejecuta una cadena
> recibida del frontend: al ejecutar se vuelve a consultar el catálogo y se
> reconstruye el comando canónico `actions run <id>` a partir del catálogo
> validado.

*Rust · 1320 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `ltools_action_run` | `tab_id: String, action_id: String` | `runLToolsAction` | [`src/App.svelte`](../../../src/App.svelte.md), [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md) |  |
| `ltools_actions_list` | `language: Option<String>` | `listLToolsActions` | [`src/components/CommandPalette.svelte`](../../../src/components/CommandPalette.svelte.md), [`src/components/ScriptsPanel.svelte`](../../../src/components/ScriptsPanel.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `LToolsAction` | estructura | — |
| `LToolsActionList` | estructura | — |
| `LToolsRunResult` | estructura | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`ltoolsEnabled`

## Relaciones

**Usa:** [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/packages/commands.rs`](commands.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md), [`src-tauri/src/terminal/console_ui.rs`](../terminal/console_ui.rs.md)

## Lo que garantizan sus pruebas

22 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Solo acepta el esquema y el ejecutable conocidos
- Conserva metadatos de presentacion y preferencia del catalogo
- El fallback de etiqueta conserva el ambito para evitar duplicados
- Usa fallbacks si los metadatos opcionales no son utilizables
- Descarta acciones que podrian inyectar otra shell
- Descarta acciones que requieren un objetivo
- Construye la orden canonica sin reutilizar los argumentos del catalogo
- Ejecuta appimage sin requerir fuse en shell posix
- Cita rutas con espacios sin construir un shell interno
- Una accion mal formada no deja sin las demas
- Un catalogo mas largo que el tope se recorta en vez de rechazarse
- Los campos nuevos del catalogo se ignoran
- Prefiere la eleccion explicita el path y luego la copia mas reciente
- Rechaza un catalogo de otra plataforma
- Reconoce nombres de releases locales sin aceptar archivos ajenos
- Acepta el ejecutable versionado que se ha encontrado en disco
- Reconoce los ejecutables publicados de wtools
- Las rutas de tools se expanden sin recurrir al home completo
- Encuentra releases bajo la carpeta de proyectos personalizada
- Reconoce el directorio de tag de una release descargada
- Acepta tags de release con v mayuscula
- Solo activa extraccion para un appimage

## Textos traducidos

Usa 1 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`verb.run`

</details>
