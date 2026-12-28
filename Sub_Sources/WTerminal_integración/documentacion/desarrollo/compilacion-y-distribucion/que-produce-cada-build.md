# WTerminal · Qué produce cada build

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 12. Qué produce cada build

| Plataforma | Artefacto |
|---|---|
| Windows | `WTerminal-<versión>-x64-setup.exe` (NSIS; WebView2 solo si falta) + `WTerminal-Unpacked-<versión>.zip` + `SHA256SUMS.txt`, `.sig` y `.sshsig` |
| Linux | `LTerminal-<versión>-<arch>.AppImage` (y, cuando `linux/build.sh` los genere, `.deb`, `.rpm` y `LTerminal-Unpacked-<versión>-<arch>.tar.gz`) |

En Windows, `release/` contiene **exactamente lo que se sube a GitHub**: esos
cinco archivos y el informe de la versión. El ZIP no es opcional: la actualización automática de las copias
instaladas o desempaquetadas lo descarga, y el actualizador solo ofrece una
release que publique el manifiesto con sus dos firmas (`.sig` y `.sshsig` son
firmas, no claves: las privadas nunca salen de tu perfil). La carpeta
desempaquetada y todo lo de las builds rápidas (`-dev`) son salidas intermedias
y viven en `src-tauri/target/dist/`. Antes de publicar, la build completa
aparta lo que no sea de esa versión a `src-tauri/target/dist/release-anterior/`
sin borrarlo. Si la build termina con validaciones pendientes (una suite en rojo,
una prueba omitida), deja además `release/NO-PUBLICAR.txt` con la lista: los
artefactos y sus firmas son correctos, pero esa build no se publica ni se
reparte. `target/` sigue siendo la salida interna de Tauri/Cargo. `-NoInstaller` omite explícitamente ese artefacto.

`-SingleFile` (en el menú, una pregunta que de serie es «no») añade
`WTerminal-<versión>-Portable.exe`, la app en un solo archivo, con su recorrido E2E
completo. Es para uso propio: Defender
[lo bloquea recién descargado](../../uso/problemas-conocidos/defender-marca-wterminal-como-troyano.md),
así que ninguna release lo lleva.

Cuando la build prueba, abre cada paquete de `release/` como si se acabara de
descargar (`windows/test-downloaded-packages.ps1`): con la marca de Internet y
Defender activo. Si uno no se abre o desaparece, la build no se da por buena.

### 12.1 La versión «Latest» (21-11)

Además de la versionada, la release se ofrece como **«Latest»**: los mismos
archivos con «Latest» en lugar del número, para enlaces y automatizaciones que
siempre quieren la última:

| Versionada | Latest |
|---|---|
| `WTerminal-1.0.0-x64-setup.exe` | `WTerminal-Latest-x64-setup.exe` |
| `WTerminal-Unpacked-1.0.0.zip` | `WTerminal-Unpacked-Latest.zip` |

`windows\make-latest.ps1` la crea en `release-latest\`:

1. Toma una release ya hecha (`release\` por defecto, o `-From <carpeta>`, por
   ejemplo `E:\WTerminal\releases\77`). Se niega si lleva `NO-PUBLICAR.txt`.
2. Comprueba que cada archivo coincide con su suma de `SHA256SUMS.txt`.
3. Si la Latest que ya hay salió de esos mismos archivos (`LATEST-ORIGEN.txt`),
   no hace nada: **no hay cambios** (`-Force` la rehace).
4. Copia con los nombres nuevos, calcula su `SHA256SUMS.txt` y lo firma igual
   que la build (Ed25519 y SSHSIG, con `-KeysDir` o la última carpeta de claves
   que usó la build; sin claves sale sin firmar, con aviso).
5. Deja en `LATEST-ORIGEN.txt` de qué versión y carpeta salió.

No compila nada. Para una Latest de código nuevo, la build la crea sola al
terminar en verde con **`-Latest`** (en modo interactivo lo pregunta: «Crear
también la versión Latest al terminar en verde»). Si la build acaba con
validaciones pendientes, no se crea.

La comprobación automática solo ofrece una release estable que tenga un
artefacto compatible con `self_update::asset_for_platform`, un manifiesto
SHA-256 y sus firmas verificables. Antes de mostrar el aviso autentica el
manifiesto y comprueba que contiene el hash del artefacto; al instalar vuelve a
validar las firmas y calcula el SHA-256 del paquete descargado.

---

[← Resumen al final de la build](resumen-al-final-de-la-build.md) · [Seguridad de las releases →](seguridad-de-las-releases.md)
