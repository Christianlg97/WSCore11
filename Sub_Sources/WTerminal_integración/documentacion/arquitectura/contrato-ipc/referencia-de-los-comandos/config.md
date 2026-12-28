# WTerminal · `config` (22)

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Arquitectura](../../README.md) › [Contrato IPC](../README.md) › [Referencia de los comandos IPC](README.md)

## `config` (22)

| Comando | Archivo | Parámetros | Devuelve | En `api.ts` | Qué hace |
|---|---|---|---|---|---|
| `plugins_list` | `config/plugins.rs` | — | `Vec<PluginInfo>` | `listPlugins` | Lista los plugins instalados (`plugin.json` de cada carpeta) con su estado. |
| `plugins_set_enabled` | `config/plugins.rs` | `id: String`<br>`enabled: bool` | `Result<Vec<PluginInfo>, String>` | `setPluginEnabled` | Activa o desactiva un plugin por su id. |
| `plugins_install` | `config/plugins.rs` | `manifest_path: String` | `Result<Vec<PluginInfo>, String>` | `installPlugin` | Copia un `plugin.json` elegido a la carpeta de plugins; rechaza otro nombre de archivo o un id repetido. |
| `plugins_remove` | `config/plugins.rs` | `id: String` | `Result<Vec<PluginInfo>, String>` | `removePlugin` | Borra la carpeta de un plugin. |
| `skins_install` | `config/skins.rs` | `path: String` | `Result<(String, Vec<SkinEntry>), String>` | `installSkin` | Valida el `.wterminal-theme` elegido y lo guarda en `themes`; devuelve su id y la lista. Un id ya instalado se actualiza; el de uno de fábrica se rechaza. |
| `skins_save` | `config/skins.rs` | `skin: Value, replace: bool` | `Result<(String, Vec<SkinEntry>), String>` | `saveSkin` | Guarda el tema del editor de Ajustes con las mismas comprobaciones que al instalarlo; sin `replace`, un id repetido no pisa el que ya hay. |
| `skins_remove` | `config/skins.rs` | `id: String` | `Result<Vec<SkinEntry>, String>` | `removeSkin` | Retira un tema instalado; su archivo queda al lado como `.bak`. |
| `skins_export` | `config/skins.rs` | `id: String` | `Result<Option<String>, String>` | `exportSkin` | Guarda el archivo de un tema donde elija el usuario; `null` si cancela. |
| `toolchain_store_status` | `config/toolchain_store.rs` | — | `StoreStatus` | `getToolchainStore` | Estado y espacio de la carpeta propia. |
| `programs_cached` | `config/programs.rs` | — | `Vec<ProgramSection>` | `cachedProgramSettings` | Lo último leído, al momento (caché en disco). |
| `programs_list` | `config/programs.rs` | — | `Vec<ProgramSection>` | `listProgramSettings` | Ajustes de los programas de la terminal: cmd, PowerShell y Git (22-11). |
| `programs_set` | `config/programs.rs` | `program: String`<br>`id: String`<br>`value: String` | `Result<Vec<ProgramSection>, String>` | `setProgramSetting` | Cambia un ajuste de un programa de la terminal (cmd, PowerShell, Git, npm, pip…) en el sitio del propio programa (registro, perfil, `git config --global`) y guarda el valor anterior para deshacer. |
| `programs_undo` | `config/programs.rs` | `program: String` | `Result<Vec<ProgramSection>, String>` | `undoProgramSetting` | Deshace los cambios hechos a un programa desde Ajustes › Programas. |
| `toolchain_store_external_sizes` | `config/toolchain_store.rs` | `refresh: Option<bool>` | `Vec<ExternalLocation>` | `getToolchainExternalSizes` | Espacio de las ubicaciones conocidas fuera de la carpeta propia. |
| `toolchain_store_clear_caches` | `config/toolchain_store.rs` | — | `u64` | `clearToolchainCaches` | Vacía las cachés propias y devuelve los bytes liberados. |
| `regenerable_sizes` | `config/regenerable.rs` | — | `Vec<RegenerableSize>` | `regenerableSizes` | Lo que ocupa cada parte regenerable (cachés, descargas, detección y registros) para Ajustes. |
| `regenerable_clean` | `config/regenerable.rs` | `kinds: Vec<Regenerable>` | `u64` | `regenerableClean` | Limpia las partes elegidas; devuelve los bytes liberados. |
| `store_adopt_candidates` | `config/store_adopt.rs` | — | `Result<Vec<AdoptItem>, String>` | `getStoreAdoptCandidates` | La vista previa de «Traer lo ya instalado». |
| `store_adopt_run` | `config/store_adopt.rs` | `ids: Vec<String>` | `Result<(), String>` | `runStoreAdopt` | Copia y cambia en segundo plano; el progreso se lee con la lista. |
| `store_adopt_confirm` | `config/store_adopt.rs` | `id: String` | `Result<(), String>` | `confirmStoreAdopt` | Borra el original de algo ya traído (sin vuelta atrás). |
| `store_adopt_undo` | `config/store_adopt.rs` | `id: String` | `Result<(), String>` | `undoStoreAdopt` | Lo deja como estaba antes de traerlo (solo antes de confirmar). |
| `store_export` | `config/store_adopt.rs` | `path: String` | `Result<(), String>` | `exportStoreList` | Escribe la lista en `path` (elegido con el diálogo de guardar). |
| `store_import` | `config/store_adopt.rs` | `path: String` | `Result<StoreImportResult, String>` | `importStoreList` | Lee una lista exportada, guarda sus ajustes de la carpeta propia y dice qué acciones del catálogo faltan aquí para instalarlas desde la vista. |

---

[← `app` (53)](app.md) · [`environments` (21) →](environments.md)
