# WTerminal · Cualquier Linux: gestores, permisos y solo lectura

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entorno y dependencias](README.md)

## 3.1. Cualquier Linux: gestores, permisos y solo lectura

El catálogo no tiene una entrada por distribución. Kali, Mint, Arch, Fedora,
Bazzite, SteamOS o una que nadie ha probado se tratan igual: el sistema se
clasifica por lo que se puede comprobar en él, con las mismas reglas en Linux
nativo y dentro de WSL (21-12). Las reglas viven en un solo sitio,
`src-tauri/src/packages/system_profile.rs`.

### El gestor de paquetes

Es una tabla de datos. Cada fila dice el ejecutable que lo delata, qué familias
lo usan y sus órdenes de instalar, actualizar y quitar:

| Gestor | Familias (`ID`/`ID_LIKE`) | Notas |
|---|---|---|
| apt | debian, ubuntu | Refresca los índices antes de instalar dentro de WSL |
| dnf | fedora, rhel, centos | |
| pacman | arch | Con paru o yay, además, el AUR |
| zypper | suse, opensuse | |
| apk | alpine | Refresca los índices antes de instalar dentro de WSL |
| xbps | void | `xbps-install -S` sincroniza en la misma orden |
| emerge | gentoo | `--noreplace`: no recompila lo que ya está |
| eopkg | solus | |
| yum | rhel, centos, fedora | Solo si no hay dnf |
| rpm-ostree | (sistemas ostree) | Solo con `/run/ostree-booted`; lee los nombres de dnf |
| transactional-update | (raíz de solo lectura) | MicroOS, Aeon; lee los nombres de zypper |

El gestor se elige así:

1. En un sistema de imagen, el suyo: `rpm-ostree` si arrancó desde ostree,
   `transactional-update` si la raíz es de solo lectura y lo tiene.
2. Si no, el de la familia que declara `/etc/os-release` en `ID` e `ID_LIKE`.
   Kali y Mint dicen `debian`, Bazzite dice `fedora`, SteamOS y CachyOS dicen
   `arch`. Por eso un Fedora con `apt` instalado a mano sigue con `dnf`.
3. Si la familia no es conocida, el primero de la tabla que exista.

Dentro de WSL la sonda de la distro devuelve también su `ID` e `ID_LIKE`.
Sin os-release se adivina la familia por el nombre de la distro, como antes.
Una distro importada con un nombre propio («Trabajo») se reconoce por lo que
declara, no por cómo se llama.

### Los nombres de los paquetes

Cada herramienta tiene una columna por gestor, otra de respaldo (`default`) y,
desde el 21-12, la de Homebrew. Para un gestor se consulta su columna, la de su
familia (`rpm-ostree` y `yum` leen la de `dnf`; `transactional-update`, la de
`zypper`) y por último `default`. La primera que exista manda, aunque esté
vacía: una entrada vacía dice que ese gestor no lo tiene, y la herramienta no
se ofrece en vez de dar un «paquete no encontrado».

Los nombres de Homebrew se comprobaron uno a uno contra el índice público de
fórmulas (`formulae.brew.sh/api/formula.json`): que existan como fórmula o
alias y que tengan botella para Linux.

### Los permisos

El catálogo escribe `sudo`. Al montar la lista para un Linux concreto se cambia
por lo que haya en él:

| El sistema | Queda |
|---|---|
| Ya se es root (contenedores, muchas distros) | Sin prefijo |
| sudo | `sudo` |
| doas | `doas` |
| run0 (systemd 256 o posterior) | `run0` |
| pkexec | `pkexec` |

El cambio es todo o nada: una orden con opciones de sudo (`sudo -u`,
`sudo -E`), que doas o pkexec no entienden igual, se deja como está.

Los alias de la shell (`install`, `update`, `upgrade`, `uninstall`, `search`)
siguen la misma regla en tiempo de ejecución: root, sudo, doas o run0, el
primero que haya ([Qué va a la shell y qué no](../ordenes-y-alias/que-va-a-la-shell-y-que-no.md)).

**Dentro de WSL** las órdenes del gestor van como root con `wsl.exe -d <distro>
-u root --exec sh -c '…'`. Así no dependen de que la distro tenga sudo (muchas
imágenes mínimas no lo traen) ni piden contraseña. Las del AUR siguen con el
usuario normal, porque paru y yay se niegan a funcionar como root.

### Los sistemas de solo lectura

Se detectan por datos, no por nombre:

- `/run/ostree-booted` existe: Fedora Atomic, Bazzite, Bluefin y demás imágenes
  ostree;
- `ID=nixos`;
- `/usr`, o la raíz si `/usr` no tiene montaje propio, está montado `ro` en
  `/proc/mounts`: SteamOS, MicroOS y cualquier otro sistema de imagen.

Qué cambia:

- **Con Homebrew instalado**, las herramientas van a Homebrew. Instala en el
  usuario, no necesita reiniciar y no se pierde con la siguiente imagen del
  sistema. Lo que Homebrew no tiene (las apps de escritorio, Dart) sigue con
  el gestor del sistema.
- **Sin Homebrew**, cada acción del gestor del sistema explica lo que va a
  pasar. Con un gestor de imagen, el cambio entra en el siguiente arranque.
  Si no lo hay, el gestor puede negarse o perder lo instalado con la próxima
  actualización.
- **En NixOS sin otro gestor** no se ofrece el apt de respaldo, que ahí no
  existe. Queda una acción para ver el perfil de Nix y la explicación de cómo
  se instala allí.

Homebrew también entra en el aviso de actualizaciones de Linux y tiene su
«Actualizar paquetes (brew)». Un Linux normal con Homebrew sigue con su
gestor: Homebrew solo pasa delante cuando la raíz es de solo lectura o no hay
gestor conocido.

### Lo que no hace

- No añade repositorios por su cuenta. Lo que no está en los repositorios
  oficiales sigue el camino de [Solo caminos que existen de
  verdad](solo-caminos-que-existen-de-verdad.md).
- No instala con Nix. Los nombres de nixpkgs no se han comprobado como los de
  Homebrew, y en NixOS lo correcto es declararlo en la configuración.
- La sonda no distingue una distro WSL de solo lectura: dentro de WSL no hay
  sistemas de imagen.

---

[← Solo caminos que existen de verdad](solo-caminos-que-existen-de-verdad.md) · [gsudo en Windows →](gsudo-en-windows.md)
