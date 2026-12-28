# `src-tauri/src/packages/actions/updates.rs`

[Documentación](../../../../../../README.md) › [Referencia del código](../../../../README.md) › `src-tauri/src/packages/actions/updates.rs`

**Qué es** (del [mapa del código](../../../../../../arquitectura/mapa-del-codigo/README.md)): «Actualizaciones» por origen (WinGet, Microsoft Store, Chocolatey, GitHub y webs oficiales, lenguajes; en Linux y macOS el sistema, AUR, Flatpak, Snap, Mac App Store) y «Actualizar todo (todos los orígenes)», sin git.

**Lo que dice el propio archivo:**

> «Actualizaciones» por origen, y todas juntas (15-12, Romen: «¿por qué esto
> solo actualiza con winget? ¿Y los paquetes de Chocolatey, otros
> repositorios, stores, releases de GitHub? Entiendo separarlo de git, pero lo
> demás debería ir junto, o tener sus opciones y una conjunta»).
>
> Cada origen tiene su acción y «Actualizar todo (todos los orígenes)» los
> encadena; los repositorios clonados (`git pull`) van aparte a propósito,
> porque actualizan código del usuario, no programas. Cada parte mira primero
> si su gestor está y, si no, lo dice y sigue: nada se instala para poder
> actualizarlo.
>
> - Windows: WinGet (`WINGET_UPGRADE_ALL`), Microsoft Store (WinGet con la
>   fuente `msstore`), Chocolatey (como administrador, como el resto de sus
>   acciones), Scoop, lo que WTerminal descargó de GitHub y de webs oficiales
>   (Kotlin, ADB, Composer, Racket) y las herramientas de los lenguajes
>   (rustup, npm, pipx, .NET, Composer, cargo-install-update, GHCup, MSYS2).
> - Linux: el gestor de la distro, AUR, Flatpak, Snap y los lenguajes.
> - macOS: Homebrew, la Mac App Store (`mas`) y los lenguajes.

*Rust · 759 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `skipped_sources` | función | Lo que el usuario ha quitado de «Actualizar todo» (`packageUpdateAllSkip`), solo con ids que se pueden escribir en una orden. |
| `windows_update_actions` | función | Las de Windows; «Actualizar todo con winget» ya está en el catálogo. |
| `posix_update_actions` | función | Linux o macOS. `system` es la orden de actualizar del gestor del sistema (`None` si no se conoce) y `aur_helper`, paru o yay en Arch. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`packageUpdateAllSkip`

## Relaciones

**Usa:** [`src-tauri/src/config/preferences.rs`](../../config/preferences.rs.md), [`src-tauri/src/updater/package_updates.rs`](../../updater/package_updates.rs.md)

## Lo que garantizan sus pruebas

5 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Windows tiene un actualizar por origen y uno conjunto sin git
- Actualizar todo salta lo quitado en ajustes
- Las partes de windows son powershell valido
- Las partes posix van en sh sin comillas simples dentro
- Las partes posix son sh valido
