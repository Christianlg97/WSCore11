# `src-tauri/src/updater/security.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/updater/security.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Verificación de firma Ed25519/OpenSSH y checksum.

**Lo que dice el propio archivo:**

> Verificación de releases antes de tocar la instalación.
>
> La release publica un manifiesto `SHA256SUMS.txt` y una firma Ed25519
> detached del manifiesto (`SHA256SUMS.txt.sig`). La firma autentica qué hash
> es el oficial; el hash autentica los bytes del paquete descargado.

*Rust · 615 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `archive_tool` | función | `tar.exe` de Windows es bsdtar y lee los ZIP de distribución. En Linux, el binario `tar` suele ser GNU tar y no abre ZIP; si hay bsdtar disponible se prefiere para poder auditar el mismo formato sin cambiar la release. |
| `signing_key_configured` | función | — |
| `release_signing_configured` | función | — |
| `release_signing_problem` | función | Por qué no se puede comprobar una release, con el motivo de verdad. Antes todo salía como «no incluye las claves de confianza», también cuando las claves sí venían dentro y lo que faltaba en el equipo era `ssh-keygen` (Windows LTSC no trae el cliente OpenSSH, 17-11, Romen con la 63). |
| `SSH_KEYGEN_MISSING` | constante | Las claves vienen dentro, pero falta el programa que comprueba la firma SSH. Dónde se consigue depende del sistema (18-11). |
| `SSH_KEYGEN_MISSING` | constante | — |
| `verify_ssh_signature` | función | Comprueba una firma SSHSIG del mismo `SHA256SUMS.txt` que ya autentica la firma Ed25519. La clave pública e identidad vienen de la build, nunca de preferencias ni de la red. Si `ssh-keygen` no está disponible, se rechaza. |
| `verify_signature` | función | — |
| `verify_checksum` | función | Comprueba que el manifiesto firmado contiene exactamente un hash válido para el archivo que se va a instalar y que sus bytes coinciden. |
| `manifest_checksum` | función | Lee y valida el hash que una firma Ed25519 autentica para un adjunto. Separarlo de `verify_checksum` permite comprobar la autenticidad del manifiesto durante la búsqueda de actualizaciones, antes de descargar el paquete potencialmente grande. La descarga se vuelve a verificar después. |
| `validate_tar_entries` | función | Inspecciona los nombres de un tar/zip antes de extraerlo. La extracción se hace en staging aislado y el árbol resultante se vuelve a comprobar en `self_update`, de modo que ni `../`, rutas absolutas ni enlaces simbólicos pueden entrar en la instalación. |

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md)

## Lo que garantizan sus pruebas

7 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Rechaza rutas de archivo comprimido que salen de la raiz
- Rechaza variantes de traversal y nombres excesivos
- Rechaza enlaces y archivos especiales antes de extraer
- Verifica el hash exacto del archivo y rechaza duplicados
- Puede validar el hash firmado sin descargar el paquete
- El manifiesto con cabecera de cobertura e informes sigue valiendo
- Verifica firma ed25519 real y rechaza cambios en manifiesto

## Textos traducidos

Usa 3 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`update.noTrustedKeys` · `update.sshKeygenMissingUnix` · `update.sshKeygenMissingWindows`

</details>
