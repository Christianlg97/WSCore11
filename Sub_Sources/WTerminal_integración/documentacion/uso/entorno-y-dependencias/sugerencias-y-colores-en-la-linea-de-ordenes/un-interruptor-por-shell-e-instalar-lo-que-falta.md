# WTerminal · Un interruptor por shell, e instalar lo que falta

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entorno y dependencias](../README.md) › [Sugerencias y colores en la línea de órdenes](README.md)

## 5.4 Un interruptor por shell, e instalar lo que falta

Bajo esa opción hay un interruptor por shell (cmd, PowerShell, bash y zsh) con
el estado de su herramienta: instalada, no instalada o sin comprobar, en este
sistema o en cada distro WSL. «Instalar» abre Entorno y dependencias ya
filtrado por esa herramienta y «Comprobar de nuevo» repite la detección
(incluido el inventario de WSL). Todo se instala desde el panel:

- **ble.sh** (bash): no está en los repositorios de las distribuciones, así que
  se instala para tu usuario, sin sudo, en `~/.local/share/blesh`, desde una
  versión fijada de su repositorio oficial y comprobando su SHA-256. En Linux
  está en Shells → ble.sh; en Windows, en WSL → ble.sh, una entrada por distro.
  «Actualizar» reinstala la versión verificada de esta versión de WTerminal y
  «Desinstalar» borra la instalación, su caché y su estado. Necesita curl o
  wget y tar con xz, o Python 3: el tar de Ubuntu no puede crear carpetas en
  WSL 1 y entonces se extrae con Python. Dentro de bash, `ble-update` sigue
  disponible para pasar a la última versión nocturna.
- **zsh-autosuggestions** y **zsh-syntax-highlighting** (zsh): con el gestor de
  paquetes de la distribución. Dentro de WSL solo se ofrecen en las distros que
  tienen zsh.

WTerminal los carga desde sus pestañas: no toca tu `.bashrc` ni tu `.zshrc`, y
si ya los cargas tú no se cargan dos veces. La detección del panel, la de
Ajustes y la línea que los carga leen la misma lista de rutas (las de Debian,
Ubuntu, Fedora y openSUSE; las de Arch y Alpine; Homebrew; y `~/.zsh` si los
clonaste a mano), así que lo que se instala es lo que se detecta y lo que se
carga.

---

[← Aspecto de las sugerencias](aspecto-de-las-sugerencias.md)
