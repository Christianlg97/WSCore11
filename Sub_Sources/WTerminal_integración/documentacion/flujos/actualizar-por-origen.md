# WTerminal · Flujo: actualizar por origen y «Actualizar todo (todos los orígenes)»

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Actualizar por origen

> En «Actualizaciones» hay un botón por cada sitio del que vienen los
> programas, y uno que los encadena todos. Los repositorios clonados (`git
> pull`) van aparte, porque actualizan tu código, no programas.

## Lo que ve el usuario

1. En Entorno y dependencias › Actualizaciones, cada origen que hay en el
   equipo tiene su botón:

   | Windows | Linux | macOS |
   |---|---|---|
   | «Actualizar todo con winget» | «Actualizar paquetes del sistema» (apt, dnf, pacman, zypper, apk, xbps, emerge, eopkg, yum, rpm-ostree o transactional-update) | «Actualizar paquetes (brew)» |
   | «Actualizar las apps de Microsoft Store» | «Actualizar los paquetes del AUR» (con paru o yay) | «Actualizar las apps de la Mac App Store» (con `mas`) |
   | «Actualizar todo con Chocolatey» | «Actualizar las apps de Flatpak» | |
   | «Actualizar lo descargado de GitHub y webs oficiales» | «Actualizar los snaps» | |
   | «Actualizar todo con pip», «Actualizar los paquetes globales de npm», «Actualizar Rust (rustup)», «Actualizar lo instalado con cargo install», pipx, .NET, Composer, GHCup y MSYS2 (23-12: uno por origen del aviso) | los mismos, sin MSYS2 | los mismos, sin MSYS2 |

   Un botón solo sale si su gestor está: sin Chocolatey no hay «Actualizar
   todo con Chocolatey».
2. **«Actualizar todo (todos los orígenes)»**, siempre el segundo de la lista
   (tras «Actualizar WTerminal»), los ejecuta uno detrás de otro
   en la misma pestaña, con un título por parte (`=== WinGet ===`…). Lo que no
   está en el equipo se salta y lo dice. También se salta los orígenes que
   desmarques en Ajustes › Aplicación › «Incluir en «Actualizar todo»»
   (`packageUpdateAllSkip`, 23-12). La orden se construye al pulsar, con los
   ajustes de ese momento (`action_to_run`): también vale lo que acabe de
   cambiar un perfil importado.
3. Al final, un resumen con una línea por origen: «al día», «no terminó bien»
   (su parte de arriba dice qué quedó y por qué) , «no está en este equipo» o «quitado en Ajustes».

## La cadena, paso a paso

Las órdenes están en [`packages/actions/updates.rs`](../referencia/codigo/src-tauri/src/packages/actions/updates.rs.md); la de WinGet es la de siempre ([«Actualizar todo con winget»](actualizar-todo-con-winget.md)).

| Origen | Qué ejecuta | Detalle |
|---|---|---|
| WinGet | `WINGET_UPGRADE_ALL` | Reintenta elevado solo lo que pide administrador y da su veredicto. |
| Microsoft Store | `winget upgrade --all --source msstore` | «No hay actualización aplicable» no es un fallo. |
| Chocolatey | `choco upgrade all -y` | Necesita administrador. En la conjunta **solo esta parte** se eleva: con gsudo, el sudo de Windows en línea o una ventana de administrador cuya salida se copia en la pestaña. Lo demás sigue siendo del usuario. 1641 y 3010 son «hecho, falta reiniciar». |
| GitHub y webs oficiales | Kotlin (releases de JetBrains), ADB (Google), Composer (`composer self-update`), Racket (download.racket-lang.org) | Solo lo que instaló WTerminal, donde lo dejó su acción. Compara la versión instalada con la publicada y solo descarga si cambió (ADB se descarga igual si Google no dice cuál es la última). Si WinGet tiene registrado Racket, lo actualiza WinGet. |
| Herramientas de los lenguajes | `rustup update`, `npm update --global`, `pipx upgrade-all`, `dotnet tool update --global --all`, `composer global update`, `cargo install-update -a`, `ghcup upgrade` y, en Windows, el `pacman` de MSYS2 | Cada paso mira antes si su gestor está y si tiene algo (.NET sin herramientas globales o Composer sin paquetes globales se saltan). pip va en su propia fila (23-12), con red para no romper dependencias. En Linux, `npm update --global` usa `sudo` si la carpeta global de npm no es tuya. |
| pip (23-12) | `python -m pip` (en Linux y macOS, `python3`) | pip primero; luego cada paquete por separado con `pip check` antes y después: si rompe algo que antes no estaba, vuelve a su versión («retenido»). Con el Python del sistema (`EXTERNALLY-MANAGED`) no toca nada. |
| Linux: sistema, AUR, Flatpak, Snap | La orden de actualizar del gestor; `paru -Sua` o `yay -Sua`; `flatpak update -y`; `sudo snap refresh` | En `sh -c '…'`: funciona igual si la pestaña es fish. |
| macOS: Homebrew, Mac App Store | `brew update && brew upgrade`; `mas upgrade` | |

## Diagrama

[Diagrama: actualizar por origen](../arquitectura/diagramas/actualizar-por-origen.md).

## Si algo falla

| Mensaje | Qué hacer |
|---|---|
| «X: no terminó bien» en el resumen | Lee la parte de X más arriba: dice qué quedó y por qué. Puedes repetir solo esa parte con su botón. |
| «No se concedieron los permisos de administrador.» (Chocolatey) | Se canceló el UAC; vuelve a pulsar y acepta. |
| «Solo quedan N GB libres…» antes de empezar | Actualizar mucho de golpe puede llenar el disco del sistema; libera espacio o confirma. El límite es `lowDiskWarnGb` (5 GB de fábrica; 0 no pregunta). |

## Qué lo prueba

- Rust (`updates.rs`): la conjunta de Windows contiene cada origen y ningún `git pull`, no pide administrador entera y Chocolatey sí; cada parte de Windows es PowerShell que el analizador acepta; las de Linux y macOS van en `sh -c` sin comillas simples dentro y `sh -n` las acepta. Lo quitado en Ajustes se salta en la conjunta. Ninguna lista repite el botón de rustup con otro nombre.
- E2E: `admin-actions` pulsa todas las actualizaciones que piden administrador (también «Actualizar todo con Chocolatey»), y la instalación real del catálogo, las de «Actualizaciones».
