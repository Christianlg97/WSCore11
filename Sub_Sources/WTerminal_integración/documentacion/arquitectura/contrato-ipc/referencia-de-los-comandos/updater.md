# WTerminal · `updater` (5)

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Arquitectura](../../README.md) › [Contrato IPC](../README.md) › [Referencia de los comandos IPC](README.md)

## `updater` (5)

| Comando | Archivo | Parámetros | Devuelve | En `api.ts` | Qué hace |
|---|---|---|---|---|---|
| `update_check` | `updater/commands.rs` | — | `UpdateStatus` | `checkForUpdate` | Consulta la última release del repositorio de la app y la compara con la versión que está corriendo. |
| `update_check_on_startup` | `updater/commands.rs` | — | `UpdateStatus` | `checkForUpdateOnStartup` | Comprobación automática: las copias de desarrollo no consultan la red ni muestran un aviso que no podrían instalar. |
| `package_updates_check` | `updater/commands.rs` | — | `package_updates::PackageUpdateStatus` | `checkPackageUpdatesOnStartup` | Consulta en segundo plano, en paralelo, todos los orígenes de programas del equipo (WinGet, Store, Chocolatey, Scoop, npm, pip, rustup, cargo; distro, AUR, Flatpak, Snap; Homebrew, mas) y devuelve `sources` (id, nombre, cuántos y la acción que los actualiza) y `allActionId`. |
| `package_update_sources` | `updater/commands.rs` | — | `Vec<package_updates::SourceInfo>` | `packageUpdateSources` | (23-12) Los orígenes de programas de este equipo (su ejecutable está; la Microsoft Store detrás de WinGet), sin preguntarles nada: Ajustes › Aplicación elige de cuáles avisa el aviso de actualizaciones (`packageUpdateMutedSources`). |
| `update_install` | `updater/commands.rs` | — | `UpdateResult` | `installUpdate` | Descarga la release, la deja junto a la instalación, la aplica y reinicia. |

---

[← `terminal` (4)](terminal.md)
