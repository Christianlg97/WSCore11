# WTerminal · Linux

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 4. Linux

Un AppImage: `chmod +x LTerminal-*.AppImage` y se ejecuta. Lleva
todo dentro, funciona en cualquier distribución con WebKitGTK y se actualiza
solo, como el portable de Windows. Además están preparados tres formatos más,
que saldrán en la misma release que Windows cuando `linux/build.sh` los genere
y valide en Linux nativo (hoy solo genera el AppImage):

| Formato | Para quién | Cómo se instala | Cómo se actualiza |
|---|---|---|---|
| `LTerminal-<versión>-x86_64.AppImage` | Cualquier distribución, sin instalar | `chmod +x` y doble clic | Sola: el AppImage nuevo sustituye al que corre |
| `LTerminal_<versión>_amd64.deb` | Debian, Ubuntu, Mint, Pop!_OS, Kali… | `sudo apt install ./LTerminal_<versión>_amd64.deb` | Desde la app, con `pkexec` + `apt-get` (pide la contraseña con el diálogo del escritorio) |
| `LTerminal-<versión>-1.x86_64.rpm` | Fedora, RHEL, openSUSE… | `sudo dnf install ./LTerminal-<versión>-1.x86_64.rpm` (o `zypper install`) | Desde la app, con `pkexec` + `dnf`, `zypper` o `rpm -U` |
| `LTerminal-Unpacked-<versión>-x86_64.tar.gz` | Quien prefiere una carpeta, como la unpacked de Windows | Descomprimir y ejecutar `lterminal` | Sola, copiando encima, como la carpeta de Windows |

Con `.deb` o `.rpm` la app queda en el menú del escritorio, con su icono y sus
metadatos AppStream (también en los centros de software), y el gestor del
sistema sabe qué versión hay y qué archivos son suyos: se desinstala desde el
gestor de paquetes o el centro de software sin dejar restos. El
AppImage es el formato obligatorio de cada release; los demás son opcionales.
No hay Flatpak ni Snap: su aislamiento impide que una terminal vea las shells,
toolchains y archivos del sistema. AUR queda para más adelante.

### 4.1 Lo de Windows que también tiene Linux (17-11)

La interfaz es la misma en las dos plataformas: avisos, chat de IA, paleta,
marcas de orden, Biblioteca, perfiles portables y casi todos los ajustes. Lo
que en Windows depende del sistema tiene en Linux su equivalente:

| En Windows | En Linux |
|---|---|
| Guardar la clave de API de una IA cifrada con DPAPI | En el llavero del escritorio (Secret Service: GNOME Keyring, KWallet…) con `secret-tool` de libsecret. En `ai-keys.json` solo queda la marca `secret-service`; borrarla en Ajustes la quita también del llavero. Sin `secret-tool` no se ofrece, como antes (`environments/ai_keys.rs`) |
| «Abrir con WTerminal» en el Explorador | «Abrir con LTerminal» en «Abrir con» de las carpetas: una entrada de escritorio del usuario, `~/.local/share/applications/lterminal-open-here.desktop` con `MimeType=inode/directory`, que lanza la AppImage (`APPIMAGE`) y no su montaje temporal. Casilla en Ajustes › Integración (`platform/desktop_entry.rs`) |
| Perfiles portables en `%LOCALAPPDATA%\WTerminal\entornos\configuracion\perfiles` | En `~/.local/share/LTerminal/entornos/configuracion/perfiles`, como `.sh` |
| Acciones en `ui-N.ps1` / `ui-N.cmd` | En `ui-N.sh` (o `.fish`) de la carpeta de sesión, como en Git Bash y WSL |

Lo que no tiene equivalente, porque en Linux no existe el problema: WebView2,
NSudo y gsudo (y su aviso), el ancho visible de Python (es de ConPTY), la
página de componentes del instalador y el informe del desinstalador (la
AppImage no se instala).

Estas dos piezas de Linux están escritas para compilar también en Windows, así
que clippy y las pruebas de Windows revisan su lógica (los argumentos de
`secret-tool` y el texto de la entrada de escritorio). Lo que no se ha podido
comprobar todavía es su funcionamiento en un Linux de verdad: la VM se quedó
sin hipervisor el 17-11 y sin WSL no se puede compilar ni probar la AppImage.

---

[← Instalador modular](instalador-modular.md) · [Carpeta propia: cachés, descargas, modelos, herramientas e historial →](carpeta-propia-caches-descargas-modelos-herramientas.md)
