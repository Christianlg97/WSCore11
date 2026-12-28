# WTerminal · Cómo se actualiza cada forma de distribución

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 7. Cómo se actualiza cada forma de distribución

### 7.1 Cuándo busca actualizaciones

La aplicación consulta sus actualizaciones en su repositorio propio, que se
mantiene separado de los proyectos anclados: no aparece en la biblioteca ni se
puede clonar desde el panel como proyecto. El porqué de cada paso está en
`src-tauri/src/updater/self_update.rs`.

La comprobación se inicia en segundo plano después de montar la interfaz. Si
encuentra una release estable, el aviso inferior solo aparece tras autenticar
con Ed25519 el manifiesto y confirmar que este declara el SHA-256 del artefacto
de la plataforma. El paquete completo se descarga y vuelve a verificarse solo
si se pulsa «Actualizar y reiniciar». También se consulta el gestor nativo de
paquetes (WinGet en Windows; en Linux, el gestor del sistema y Homebrew si está); ese aviso
solo informa y abre Entorno y dependencias. No instala aplicaciones en segundo
plano. El gestor puede refrescar su propia caché durante la consulta, que tiene
un timeout y nunca bloquea la interfaz. Las dos consultas al arrancar se pueden
apagar por separado en Ajustes › Aplicación (ver
[Privacidad y red](../configuracion/privacidad-y-red.md#11-privacidad-y-red)); el panel de Dependencias sigue pudiendo
buscar actualizaciones a mano.

### 7.2 Cómo se aplica en cada forma de distribución

Cada copia sabe cómo se instaló (`self_update::PackageKind`) y solo acepta su
propio adjunto de la release (`asset_for_package`, por el final del nombre y,
en Linux, descartando otras arquitecturas):

| Copia | Cómo se reconoce | Adjunto | Cómo se aplica |
|---|---|---|---|
| Un solo `.exe` (`-SingleFile`; las releases no lo traen, así que se le ofrece solo si alguna lo publica) | Lleva la cola `WTPORT01` | `-Portable.exe` | El archivo nuevo sustituye al que corre (renombrado a `.old`) y la app se reinicia |
| Carpeta desempaquetada | Ni portable ni `uninstall.exe` | `.zip` | Se extrae, se copia a `<nombre>.new` y, solo si todo copió bien, se renombra; si algo falla se deshace |
| Instalada con el NSIS | `uninstall.exe` junto al ejecutable | `-setup.exe` | Se baja a `%LOCALAPPDATA%\WTerminal\update`, un aviso de UAC y el instalador en modo pasivo (`/P /UPDATE /R`), que mantiene desinstalador, registro y accesos directos |
| AppImage | `$APPIMAGE`, que exporta su runtime | `.AppImage` | Como el portable: el archivo nuevo, con permiso de ejecución, sustituye al que corre |
| `.deb` | Binario bajo `/usr` que `dpkg-query -S` reclama | `.deb` | Se baja a `~/.cache/lterminal/update` y se instala con `pkexec apt-get install -y` (o `dpkg -i`); cancelar la contraseña no cambia nada |
| `.rpm` | Binario bajo `/usr` que `rpm -qf` reclama | `.rpm` (nunca el `.src.rpm`) | Igual, con `pkexec` y `dnf`, `zypper` o `rpm -U` |
| Carpeta del `.tar.gz` | Lo demás (home, `/opt`, `/usr/local`) | `.tar.gz` | Como la carpeta de Windows, con el binario comprobado como ELF |

A `dpkg` y `rpm` solo se les pregunta por un binario bajo `/usr` (y no
`/usr/local`), una vez por arranque. En todos los casos el paquete se verifica
contra el `SHA256SUMS.txt` firmado antes de tocar nada. Sin `pkexec` o sin
gestor, la app dice dónde dejó el paquete verificado para instalarlo a mano.

---

[← Gestionar la carpeta propia](gestionar-la-carpeta-propia.md) · [WebView2: si falta el runtime →](webview2-si-falta-el-runtime.md)
