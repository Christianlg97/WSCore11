# WTerminal · Qué herramienta carga cada shell

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entorno y dependencias](../README.md) › [Sugerencias y colores en la línea de órdenes](README.md)

## 5.1 Qué herramienta carga cada shell

Se activa en Ajustes → Terminal (activado de fábrica). Como fish o los plugins de zsh en Konsole, la terminal sugiere en
gris lo que ya escribiste (→ para aceptarlo) y colorea órdenes y argumentos.
No lo reimplementa encima de xterm, que chocaría con lo que redibuja la shell:
carga la herramienta de cada una si está instalada. En cmd es **Clink**
(Shells → Clink), que se inyecta en las pestañas de cmd porque arrancan con
`/d` y no pasan por su AutoRun, con un perfil propio de WTerminal
(`%LOCALAPPDATA%` → WTerminal → clink) cuyos valores de fábrica activan las
sugerencias en línea (Clink las trae en una lista con F2) y sus colores
recomendados, sin cambiar el Clink que uses fuera. En PowerShell 7 ya viene de serie
(PSReadLine); Windows PowerShell 5.1 trae PSReadLine 2.0 sin predicciones y
«PSReadLine con predicciones» lo actualiza para tu usuario. En bash se carga
ble.sh (`~/.local/share/blesh`) y en zsh zsh-autosuggestions y
zsh-syntax-highlighting. fish lo trae de serie. Antes de instalar ble.sh en
una distro WSL se comprueban, además del descargador y del extractor, las 18
órdenes que ble.sh exige al cargarse (`BLESH_REQUIRED_COMMANDS`): sin `awk`,
que falta en FedoraLinux-44 recién instalada, `ble.sh --install` no termina
nunca. Si falta algo, la acción lo instala antes con el gestor de la distro
(`apt-get`, `dnf`, `zypper --non-interactive`, `pacman -Syu --needed` o `apk`),
como root o con `sudo`, que pide la contraseña en la propia pestaña, y vuelve a
comprobar (`blesh_prerequisites`). Antes se detenía diciendo qué instalar, y en
Debian, Fedora y openSUSE de WSL recién instaladas no se llegaba a instalar
(13-11). Sin gestor conocido, sigue deteniéndose con lo que falta. Desactivado, no se añade nada
y cada shell conserva su configuración.

**Si falta, se ofrece** (`offerShellAssist`, encendido; 14-11, Romen): cuando la
pestaña activa es de cmd, PowerShell, bash o zsh y a su shell (en WSL, a su
distro) le falta su ayudante según `shell_assist_status`, sale abajo la misma
barra que la de las actualizaciones de WinGet (desde el 17-11): «Esta pestaña
de … no tiene sugerencias ni colores al escribir: falta …», con **«Instalar
…»** (abre Entorno y dependencias ya filtrado, como en Ajustes, para ver y
confirmar lo que se instala), **«Ahora no»** (por shell y distro) y **«No
volver a mostrar»** (apaga el ajuste; se recupera en su casilla o en Ajustes ›
Aplicación › Avisos). Si coincide con el de gsudo o con el de WinGet, se
apilan: los que ofrecen instalar algo van encima. Nunca sale en las pruebas
E2E (`e2eTesting` en la información de la app).

---

[El `PSModulePath` de Windows PowerShell 5.1 →](el-psmodulepath-de-windows-powershell-5-1.md)
