# `src-tauri/src/updater/commands.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/updater/commands.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Consulta release, manifiesto, estado y aplicación.

**Lo que dice el propio archivo:**

> Los comandos de la actualización de la propia aplicación.
>
> Módulo nuevo. La lógica delicada (comparar versiones, elegir el adjunto,
> intercambiar los archivos) está en `self_update`; aquí está lo que hace
> falta para atenderla desde el frontend y para consultar GitHub.
>
> Todo pasa por el repositorio que declara el catálogo de distribución
> (`selfRepository`). La app no descarga de una URL que le llegue de fuera:
> consulta la release de SU repositorio y elige el adjunto que corresponde a
> esta plataforma, con las mismas comprobaciones de host que el panel de
> Proyectos.

*Rust · 996 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `package_update_sources` | `—` | `packageUpdateSources` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | Los orígenes de programas de este equipo, para elegir en Ajustes de cuáles avisa el aviso de actualizaciones (23-12). Solo mira qué ejecutables hay: no pregunta a ninguno. |
| `package_updates_check` | `—` | `checkPackageUpdatesOnStartup` | [`src/App.svelte`](../../../src/App.svelte.md) | Consulta en segundo plano todos los orígenes de programas del equipo (WinGet, Microsoft Store, Chocolatey, Scoop, npm, pip, rustup, cargo; en Linux el gestor de la distro, AUR, Flatpak y Snap; en macOS Homebrew y la Mac App Store). Solo lista lo pendiente; el aviso ejecuta, si se pide, la misma acción de «Actualizaciones» que se ve en Entorno y dependencias. |
| `update_check` | `—` | `checkForUpdate` | [`src/components/DependenciesPanel.svelte`](../../../src/components/DependenciesPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | `update:check` |
| `update_check_on_startup` | `—` | `checkForUpdateOnStartup` | [`src/App.svelte`](../../../src/App.svelte.md) | Comprobación automática: las copias de desarrollo no consultan la red ni muestran un aviso que no podrían instalar. El panel de Dependencias puede seguir usando `update_check` para informar de una release manualmente. |
| `update_install` | `—` | `installUpdate` | [`src/App.svelte`](../../../src/App.svelte.md), [`src/components/DependenciesPanel.svelte`](../../../src/components/DependenciesPanel.svelte.md), [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | `update:install` |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `check` | función | Consulta la última release, valida su firma y el SHA esperado para esta plataforma, y solo entonces la ofrece como actualización. |
| `UpdateResult` | estructura | — |
| `on_startup` | función | Al arrancar, borrar restos de una actualización anterior. La consulta de red se inicia desde la interfaz una vez montada, y su resultado vuelve por la promesa IPC; así no se pierde un evento emitido antes de que exista el listener del frontend. |

## Eventos

- `update-progress`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`checkPackageUpdatesOnStartup`, `checkUpdatesOnStartup`, `packageUpdateMutedSources`

## Relaciones

**Usa:** [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/install_dir.rs`](../config/install_dir.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md), [`src-tauri/src/terminal/session_files.rs`](../terminal/session_files.rs.md), [`src-tauri/src/updater/self_update.rs`](self_update.rs.md)

## Lo que garantizan sus pruebas

6 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El appimage descargado recibe permisos de ejecucion antes de instalarse
- Un appimage no se extrae porque es un archivo suelto
- Solo considera versiones numericamente mas nuevas
- Solo ofrece tags estables cuyo adjunto nombra esa version
- Los nombres de adjuntos no pueden convertirse en rutas o flujos
- Impide dos aplicaciones concurrentes sobre la misma carpeta temporal

## Textos traducidos

Usa 31 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`update.err.appimageExec` · `update.err.appimagePerms` · `update.err.assetGone` · `update.err.authCancelled` · `update.err.busy` · `update.err.devBuild` · `update.err.extractFailed` · `update.err.installDirUnknown` · `update.err.installFailed` · `update.err.nameMismatch` · `update.err.noPackage` · `update.err.noPkexec` · `update.err.noSums` · `update.err.noSumsSig` · `update.err.noSumsSshsig` · `update.err.notConfigured` · `update.err.notNewer` · `update.err.pmFailed` · `update.err.pmTimeout` · `update.err.prepareExe` · `update.err.prerelease` · `update.err.sigDownload` · `update.err.sshsigDownload` · `update.err.stagingCheck` · `update.err.stagingCleanup` · `update.err.stagingUnsafe` · `update.err.sumsDownload` · `update.err.tarMissing` · `update.err.unsafeName` · `update.err.verification` · `update.noReleases`

</details>
