# `src-tauri/src/config/store_adopt.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/store_adopt.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): «Traer lo ya instalado» a la carpeta propia: vista previa con el espacio de cada cosa, copia sin tocar el original (`copy_tree` + `verify_copy`), diario en `store-journal.json` para confirmar (borra el original) o deshacer, programas con unión y el original en `<carpeta>.wterminal-antes` (los MSI se bloquean: sus actualizaciones fallan en una unión), perfil de Clink propio, y exportar o importar la lista (`wterminal-store-v1`: ajustes de la carpeta propia y acciones «Instalar» ya hechas).

**Lo que dice el propio archivo:**

> «Traer lo ya instalado» a la carpeta propia (`config::toolchain_store`).
>
> La carpeta propia nunca mueve nada por su cuenta: lo que ya estaba
> instalado sigue en su sitio de siempre. Aquí el usuario lo trae a propósito,
> elemento a elemento, con una vista previa del espacio y una vuelta atrás:
>
> 1. **Copia**, sin tocar el original. Las cachés y las herramientas se
>    mezclan con lo que ya hubiera en la carpeta propia; lo demás exige que el
>    destino esté vacío.
> 2. **Cambio**: la entrada queda «traída» en el diario y la carpeta propia
>    la reubica aunque ya existiera en su sitio de siempre (variable de
>    entorno), o, para los programas, el original se renombra a
>    `<carpeta>.wterminal-antes` y en su sitio queda una unión hacia la copia.
> 3. **Confirmar** borra el original. Hasta entonces, **Deshacer** vuelve a
>    dejarlo todo como estaba.
>
> Los programas instalados con MSI no se traen con una unión: sus
> actualizaciones fallan si la carpeta es una unión (mongosh, error 1603 al
> poner permisos; 01-11). Para ellos la salida es desinstalar e instalar de
> nuevo desde Dependencias, que ya los pone en `programas\<id>`.
>
> Con la integración con el PATH activa, las variables de lo traído se
> publican también en el usuario (`toolchain_store::published_variables`):
> así lo traído se sigue viendo fuera de WTerminal tras borrar el original.

*Rust · 1916 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `store_adopt_candidates` | `—` | `getStoreAdoptCandidates` | [`src/components/StorePanel.svelte`](../../../src/components/StorePanel.svelte.md) | La vista previa de «Traer lo ya instalado». |
| `store_adopt_confirm` | `id: String` | `confirmStoreAdopt` | [`src/components/StorePanel.svelte`](../../../src/components/StorePanel.svelte.md) |  |
| `store_adopt_run` | `ids: Vec<String>` | `runStoreAdopt` | [`src/components/StorePanel.svelte`](../../../src/components/StorePanel.svelte.md) |  |
| `store_adopt_undo` | `id: String` | `undoStoreAdopt` | [`src/components/StorePanel.svelte`](../../../src/components/StorePanel.svelte.md) |  |
| `store_export` | `path: String` | `exportStoreList` | [`src/components/StorePanel.svelte`](../../../src/components/StorePanel.svelte.md) | Escribe la lista en `path` (elegido con el diálogo de guardar). |
| `store_import` | `path: String` | `importStoreList` | [`src/components/StorePanel.svelte`](../../../src/components/StorePanel.svelte.md) | Lee una lista exportada, guarda sus ajustes de la carpeta propia y dice qué acciones del catálogo faltan aquí para instalarlas desde la vista. |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Method` | enumeración | Cómo se trae cada cosa. |
| `State` | enumeración | — |
| `AdoptItem` | estructura | Un elemento de la vista previa. |
| `JournalEntry` | estructura | Lo que queda apuntado de cada elemento traído. |
| `adopted_variable_ids` | función | Ids traídos con variable o perfil (copiados y en uso): la carpeta propia los reubica aunque existieran en su sitio de siempre. Con el diario estropeado se usa su versión anterior: dejar de reubicar lo ya confirmado (con el original borrado) lo haría desaparecer. |
| `candidates` | función | Lo que se puede traer ahora mismo, con su espacio y su estado. Mide carpetas grandes (decenas de segundos la primera vez): se llama fuera del hilo de la interfaz. |
| `adopt` | función | Trae los elementos pedidos, uno detrás de otro, en segundo plano. El progreso se lee con [`candidates`]. |
| `copy_tree` | función | Copia `source` en `destination` sin pisar lo que ya hubiera (mezcla). Los enlaces y las uniones no se siguen: se vuelven a crear ([`copy_link`]). Cada archivo se copia con otro nombre y se renombra al terminar ([`partial_path`]). `on_bytes` recibe lo copiado. |
| `verify_copy` | función | Cada archivo y cada enlace del original están en la copia. Con `strict` (las categorías que no mezclan) cada archivo tiene además su mismo tamaño; al mezclar, un archivo que ya estaba en la carpeta propia vale aunque sea de otra versión. Lo copiado ahora nunca queda a medias con su nombre ([`partial_path`]). |
| `confirm` | función | Borra el original de algo ya traído. Desde aquí no hay vuelta atrás. |
| `undo` | función | Vuelve a dejarlo como estaba: la variable deja de apuntar a la copia (o se quita la unión y el original recupera su nombre) y se borra la copia si su carpeta no existía antes. Solo antes de confirmar. |
| `StoreExport` | estructura | — |
| `MissingAction` | estructura | — |
| `StoreImportResult` | estructura | — |
| `installed_catalog_ids` | función | Lo instalado del catálogo. La lista completa (`visible`, la que guardó la comprobación de Dependencias) QUITA las instalaciones que su sonda da por hechas: lo instalado son las acciones «Instalar» con sonda del catálogo sin filtrar (`probed`, `commands_install::probed_install_ids`) que no salen en ella. |
| `export_text` | función | — |
| `import_plan` | función | Lee una lista exportada: devuelve el cambio de preferencias que hay que guardar (JSON con las mismas claves que Ajustes) y qué falta instalar. `actions` es la lista completa de este equipo y `probed` el catálogo sin filtrar (ver [`installed_catalog_ids`]): una acción que está en el catálogo pero no en la lista ya está instalada aquí. |
| `missing_actions` | función | De `installed` (ids de acciones «Instalar» de otro equipo), las que aquí faltan, con su nombre, y las que este catálogo no conoce. Lo usan la lista de la carpeta propia y la parte «Programas» de un perfil (20-12). |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`toolchainStoreCategoryDirs`, `toolchainStoreDir`, `toolchainStoreDisabled`, `toolchainStoreEnabled`

## Relaciones

**Usa:** [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/config/paths.rs`](paths.rs.md), [`src-tauri/src/config/preferences.rs`](preferences.rs.md), [`src-tauri/src/config/settings.rs`](settings.rs.md), [`src-tauri/src/config/toolchain_store.rs`](toolchain_store.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/packages/actions.rs`](../packages/actions.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/platform/path_integration.rs`](../platform/path_integration.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/config/toolchain_store.rs`](toolchain_store.rs.md), [`src-tauri/src/platform/first_run.rs`](../platform/first_run.rs.md)

## Lo que garantizan sus pruebas

12 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Las acl de un programa solo se copian elevando
- Ghcup y cabal se buscan donde dicen sus variables
- Copiar mezcla sin pisar y comprueba cada archivo
- Una copia cortada no pasa la comprobacion
- Los enlaces del original se vuelven a crear en la copia
- Un archivo suelto se copia como archivo
- El id de un programa no depende de mayusculas ni de la barra final
- El original de un programa se guarda al lado con otro nombre
- Las comillas simples no rompen el script
- Solo se mezcla lo que se puede regenerar y las herramientas
- Exportar lleva lo que la lista quito por instalado
- Importar dice que falta y que no conoce este catalogo
