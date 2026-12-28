# `src-tauri/src/packages/system_profile.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/packages/system_profile.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Cómo se instala en un Linux que no se conoce: la tabla de gestores como datos (`LINUX_MANAGERS`: apt, dnf, pacman, zypper, apk, xbps, emerge, eopkg, yum, rpm-ostree, transactional-update), la elección por la familia de os-release (`choose_manager`), las columnas de nombres que lee cada gestor (`name_keys`), la raíz de solo lectura (`detect_read_only`: ostree, NixOS, `/usr` montado `ro`) y los permisos (`detect_privilege`, `apply_privilege`: sudo se cambia por root, doas, run0 o pkexec). Lo usan el catálogo nativo, el de WSL (`-u root`) y la detección del inventario.

**Lo que dice el propio archivo:**

> Cómo se instala software en un Linux que no se conoce de antemano.
>
> El catálogo no tiene una entrada por distribución (21-12, Romen: «no lo
> pienses por ser kali o bazzite o fedora, piénsalo por stores, repos,
> permisos»). Clasifica el sistema por lo que se puede comprobar en él:
>
> - **Gestor de paquetes**: una tabla de gestores como datos
>   ([`LINUX_MANAGERS`]). Se elige por la familia que declara
>   `/etc/os-release` (`ID` e `ID_LIKE`: Kali y Mint dicen «debian», Bazzite
>   «fedora», SteamOS y CachyOS «arch»), y si no hay familia conocida, por el
>   primero que exista. Un gestor nuevo es una fila más, no código nuevo.
> - **Nombres de paquete**: cada gestor usa su columna del catálogo, la de
>   su familia (`rpm-ostree` y `yum` leen la de `dnf`) y por último
>   `default`.
> - **Permisos**: el catálogo escribe `sudo`; en un sistema sin sudo se
>   cambia por lo que haya (root directo, doas, run0 o pkexec).
> - **Raíz de solo lectura**: en los sistemas de imagen (ostree, raíz
>   montada `ro`) el gestor del sistema no puede instalar o lo pierde en la
>   siguiente actualización. Ahí se prefiere un store de usuario (Homebrew)
>   y, si no lo hay, se avisa de lo que va a pasar.

*Rust · 618 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PkgCommands` | estructura | Las órdenes de un gestor. `remove_core` es el desinstalar SIN respuesta automática, para paquetes de los que cuelga medio sistema (bash): el gestor pregunta y lista lo que se llevaría por delante. |
| `LinuxManager` | estructura | Un gestor de paquetes del sistema. |
| `LINUX_MANAGERS` | estática | Los gestores conocidos, en orden de preferencia cuando la familia no decide. Las órdenes llevan `sudo` y se adaptan con [`apply_privilege`]. |
| `BREW_COMMANDS` | estática | Homebrew no distingue entre paquetes normales y "de sistema": no hay `remove_core` que ofrecer. Instala en el usuario, también en Linux. |
| `manager` | función | — |
| `name_keys` | función | Las columnas de nombres que se consultan para un gestor, en orden: la suya, la de su familia y `default`. |
| `os_family_ids` | función | `ID` e `ID_LIKE` de un os-release, en minúsculas y sin comillas. |
| `ReadOnlySystem` | enumeración | Por qué el gestor del sistema no es la mejor vía para instalar. |
| `detect_read_only` | función | Lo decide con datos, no con el nombre de la distro: la marca de ostree, el `ID` de NixOS y las opciones de montaje de `/usr`. |
| `mount_is_read_only` | función | Mira el montaje que de verdad cubre `path` (`/usr` propio o, si no lo tiene, la raíz). En `/proc/mounts` el último que coincide es el vigente. |
| `choose_manager` | función | El gestor del sistema. Un gestor de imagen solo si el sistema es de imagen; después el de la familia que declara os-release; después el primero que exista. |
| `Privilege` | enumeración | Con qué se piden permisos de administrador. |
| `Privilege::prefix` | función | — |
| `detect_privilege` | función | sudo primero (es lo que escribe el catálogo); sin ninguno se queda en sudo, que al menos da un error que se entiende. |
| `apply_privilege` | función | Cambia cada `sudo ` de una orden por el prefijo de `privilege`. Todo o nada: si la orden usa opciones de sudo (`sudo -u`, `sudo -E`), que doas o pkexec no entienden igual, se deja como está en vez de mezclar. |
| `LocalLinux` | estructura | Lo que se averigua del Linux en el que corre WTerminal. |
| `detect_local` | función | Lee os-release, los montajes y la marca de ostree, y pregunta a `present` qué ejecutables hay. Solo lee archivos: no lanza procesos. |

## Relaciones

**Lo usan:** [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md), [`src-tauri/src/packages/actions.rs`](actions.rs.md), [`src-tauri/src/packages/commands.rs`](commands.rs.md)

## Lo que garantizan sus pruebas

8 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La familia sale de id e id like
- El gestor se elige por familia y no por nombre
- Un gestor de imagen solo se elige en un sistema de imagen
- La solo lectura sale de los montajes
- Los nombres se buscan en el gestor su familia y default
- Los permisos se piden con lo que haya
- Sudo se cambia entero o no se toca
- Cada gestor escribe sudo al principio de cada orden
