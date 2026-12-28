# WTerminal · Seguridad de las releases

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 13. Seguridad de las releases

Las actualizaciones exigen `SHA256SUMS.txt`, la firma Ed25519 detached
`SHA256SUMS.txt.sig` y una segunda firma OpenSSH/SSHSIG
`SHA256SUMS.txt.sshsig`. El binario se compila con
`LTERMINAL_UPDATE_PUBLIC_KEY` (clave pública Ed25519 en hexadecimal),
`LTERMINAL_SSH_UPDATE_PUBLIC_KEY` y `LTERMINAL_SSH_UPDATE_IDENTITY`; la
comprobación automática verifica las dos firmas y el hash declarado antes de
mostrar el aviso, y la instalación vuelve a comprobarlas, descarga el paquete
y exige una coincidencia exacta de SHA-256 antes de extraer o aplicar el
payload. Si una build no fue autorizada con ambas claves, queda bloqueada para
autoactualizaciones.
Una release oficial falla si no recibe
`LTERMINAL_SIGNING_PRIVATE_KEY` en el entorno de CI. La clave privada nunca se
guarda en el repositorio ni se entrega a los jobs que compilan los binarios.

El workflow de publicación (`.github/workflows/release.yml`) solo se lanza a
mano, con el tag como parámetro: antes también saltaba al subir una etiqueta,
compilaba otros binarios (sin la validación larga ni el vídeo) y reemplazaba
los validados que ya estuvieran subidos. Compila Linux y Windows sin permisos
de escritura ni acceso a la clave privada. Después de que ambos builds suban
sus artefactos, un único job reúne los archivos, genera un manifiesto SHA-256
común y lo firma con Ed25519 y OpenSSH. Así se evita que dos jobs
reemplacen entre sí el manifiesto o su firma; solo el job final recibe
`contents: write` y la clave privada. Si la release de ese tag ya tiene
adjuntos, se detiene sin tocarlos; si no existe, la crea como **borrador**
(`--draft`) y sube sin `--clobber`, para revisarla antes de publicarla. La
clave pública se pasa también a los builds para incrustarlas en el
actualizador. Los builders locales aceptan
`LTERMINAL_SSH_SIGNING_KEY_FILE`, `LTERMINAL_SSH_SIGNING_PUBLIC_KEY_FILE` y
`LTERMINAL_SSH_SIGNING_IDENTITY`; también reutilizan
`~/.ssh/lterminal-release-signing` y, por compatibilidad con `Tools`,
`~/.ssh/ltools-release-signing`.

Ese job corre en el entorno `release` de GitHub, donde se puede exigir una
aprobación y donde van las dos claves privadas. Las claves públicas y la
identidad van en variables del repositorio. Al terminar certifica de qué commit
y de qué ejecución salió cada archivo; cualquiera lo comprueba con
`gh attestation verify <archivo> --repo Darkeiser003/Terminal`. Solo vale para
lo compilado en GitHub, no para una release subida desde el PC. La lista de
nombres está en [La suite GitHub](../pruebas/la-suite-github.md).

En Windows las claves de una build local están en **una sola carpeta**, que
se indica en cada build: `windows/build.ps1 -KeysDir <carpeta>` o, sin él,
la pregunta del principio (Enter acepta la última usada, guardada en
`%LOCALAPPDATA%\WTerminalBuild\keys-dir.txt`, fuera de la carpeta que borra el desinstalador, o `Escritorio\Claves SSH`; `-`
genera la release sin firmar). Como el menú `build-tools/build.ps1` lanza el
builder con `-NonInteractive`, la pregunta la hace el menú y le pasa
`-KeysDir`. Dentro de la carpeta, y de su subcarpeta `.ssh`, se buscan
`release-signing-private.pem`, `release-signing-public.hex` y
`lterminal-release-signing` / `ltools-release-signing` (con su `.pub`), y la
build dice cuáles encontró. El builder ya no rebusca claves por su cuenta en
el perfil, el Escritorio o Documentos, donde podía recoger una clave antigua
sin avisar. Con `-NonInteractive` y sin `-KeysDir` la release sale sin firmar
(o falla si `LTERMINAL_REQUIRE_SIGNING=1`). `npm run dev:test` busca las
mismas claves con los mismos nombres, en `--keys-dir <carpeta>` o en la que
recuerda ese archivo, y firma lo que compila. `linux/build.sh` acepta igual
`--keys-dir <carpeta>`; sin él sigue cargando las claves desde
`~/.config/lterminal/` y `~/.ssh/`. Las variables
`LTERMINAL_SIGNING_PRIVATE_KEY_FILE`, `LTERMINAL_UPDATE_PUBLIC_KEY_FILE` y
`LTERMINAL_SSH_SIGNING_*` mandan siempre sobre la carpeta. En CI no se usa este fallback local: el
workflow debe entregar los secretos mediante Actions. La build no afirma que
una firma es válida hasta verificarla con la clave pública, y elimina una firma
antigua si se intenta generar una build sin material de firma.

Los payloads comprimidos se inspeccionan antes de extraerse: se rechazan rutas
absolutas, `..`, `./`, separadores Windows, enlaces simbólicos, archivos especiales,
archivos excesivos y expansiones superiores a 512 MiB. Por eso el `.tar.gz` de
Linux tiene que empaquetarse con los nombres sin `./` delante (`tar -czf
<salida> -C <padre> LTerminal-<versión>/`) y con el binario `lterminal` en la
raíz de esa carpeta. El bootstrap de perfil
también exige el checksum del ZIP y limita sus hosts de descarga a GitHub.

---

[← Qué produce cada build](que-produce-cada-build.md) · [Publicar una release →](publicar-una-release.md)
