# WTerminal · `packages` (8)

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Arquitectura](../../README.md) › [Contrato IPC](../README.md) › [Referencia de los comandos IPC](README.md)

## `packages` (8)

| Comando | Archivo | Parámetros | Devuelve | En `api.ts` | Qué hace |
|---|---|---|---|---|---|
| `install_list` | `packages/commands.rs` | — | `InstallList` | `listInstallActions` | compatibilidad histórica para el frontend. |
| `install_catalog` | `packages/commands.rs` | — | `InstallList` | `loadInstallCatalog` | Catálogo navegable sin sondas. |
| `install_check` | `packages/commands.rs` | `action_id: String` | `InstallList` | `checkInstallAction` | Comprueba solamente la herramienta que acaba de abrirse. |
| `install_detection_stage` | `packages/commands.rs` | — | `Option<String>` | `installDetectionStage` | La fase de la detección de Dependencias en curso, como clave de traducción. |
| `install_refresh` | `packages/commands.rs` | — | `InstallList` | `refreshInstallActions` | vuelve a detectarlo todo y devuelve la lista al día. |
| `install_run` | `packages/commands.rs` | `tab_id: String`<br>`action_id: String` | `InstallRunResult` | `runInstallAction` | Escribe la acción en la terminal. |
| `ltools_actions_list` | `packages/ltools.rs` | `language: Option<String>` | `LToolsActionList` | `listLToolsActions` | Lee el catálogo ltools-actions-v1 del CLI instalado, sin instalar ni ejecutar nada. |
| `ltools_action_run` | `packages/ltools.rs` | `tab_id: String`<br>`action_id: String` | `LToolsRunResult` | `runLToolsAction` | Revalida el catálogo y escribe la acción elegida en una shell visible. |

---

[← `environments` (21)](environments.md) · [`platform` (17) →](platform.md)
