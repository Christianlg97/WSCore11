# WTerminal · `terminal` (4)

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Arquitectura](../../README.md) › [Contrato IPC](../README.md) › [Referencia de los comandos IPC](README.md)

## `terminal` (4)

| Comando | Archivo | Parámetros | Devuelve | En `api.ts` | Qué hace |
|---|---|---|---|---|---|
| `banner_image_read` | `terminal/banner_image.rs` | `path: String` | `Result<String, String>` | `readBannerImage` | la imagen propia del banner como `data:`. |
| `shell_assist_status` | `terminal/shell_assist.rs` | `refresh: Option<bool>` | `ShellAssistStatus` | `getShellAssistStatus` | Estado de las ayudas de línea de órdenes de cada shell: Clink, PSReadLine y ble.sh. |
| `terminal_open_link` | `terminal/links.rs` | `url: String` | `LinkOpenResult` | `openTerminalLink` | Abre un enlace que el usuario pulsó con Ctrl+clic en la salida de la terminal. |
| `cmd_not_found_text` | `terminal/cmd_failure.rs` | — | `Option<String>` | `cmdNotFoundText` | La parte fija del mensaje de cmd para una orden que no existe, sin el nombre de la orden; en español, `" no se reconoce como un comando interno o externo,`. |

---

[← `projects` (63)](projects.md) · [`updater` (5) →](updater.md)
