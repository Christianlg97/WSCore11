# WTerminal · Flujo: actualizar WTerminal

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Actualizar WTerminal

> Cómo se entera WTerminal de que hay una versión nueva, cómo comprueba que es
> auténtica y cómo se instala sin romper la que está corriendo.

## Lo que ve el usuario

1. Al arrancar, si hay una versión nueva, sale un aviso con «Actualizar».
2. Al pulsarlo, WTerminal descarga la versión nueva, la comprueba, la instala y
   se reinicia sola.
3. También se puede mirar a mano: Entorno y dependencias o Ajustes ›
   Información › «Buscar actualizaciones».

## La cadena, paso a paso

| # | Dónde | Qué pasa |
|---|---|---|
| 1 | [`App.svelte`](../referencia/codigo/src/App.svelte.md) | Tras montar la interfaz, `api.checkForUpdateOnStartup` → `update_check_on_startup`. |
| 2 | [`updater/commands.rs`](../referencia/codigo/src-tauri/src/updater/commands.rs.md) › `update_check_on_startup` | Una copia de desarrollo vuelve sin consultar la red (no podría instalar nada). |
| 3 | `updater/commands.rs` › `check` | Consulta la última release del repositorio. Solo acepta **etiquetas SemVer estables** (una `1.2.3-beta` no se ofrece aunque GitHub la marque como estable) y que la versión de los adjuntos coincida con la de la etiqueta. Baja **solo los dos archivos pequeños de metadatos**: el manifiesto y su firma. |
| 4 | [`updater/security.rs`](../referencia/codigo/src-tauri/src/updater/security.rs.md) › `verify_signature` y `verify_ssh_signature` | Comprueba la **doble firma** del manifiesto: Ed25519 con la clave de confianza que va dentro de la app, y OpenSSH. Sin firma válida no se ofrece nada. |
| 5 | `security.rs` › `manifest_checksum` | Saca del manifiesto el SHA-256 esperado del paquete de **esta plataforma y esta forma de instalación** ([`self_update.rs`](../referencia/codigo/src-tauri/src/updater/self_update.rs.md) › `asset_for_platform`, `asset_for_package`). |
| 6 | Vuelta a la ventana | Un fallo de red no es un error: se devuelve el estado con el motivo dentro y simplemente no se ofrece nada. Si hay versión nueva válida, el aviso. |
| 7 | «Actualizar» › `api.installUpdate` → `update_install` | Descarga el paquete **donde está instalada la app**, en una carpeta de espera; los nombres de los adjuntos no se usan tal cual como rutas (un separador, un nombre reservado o un flujo ADS de Windows no pueden escaparse). |
| 8 | `security.rs` › `verify_checksum`, `validate_tar_entries`; `self_update.rs` › `validate_payload_tree`, `verify_payload` | Vuelve a comprobar el SHA-256 del paquete, que el archivo comprimido no tenga rutas que se salgan, y que dentro esté el ejecutable correcto. |
| 9 | `self_update.rs` › `apply` (portable) o `installer_launch_script` (instalada) | La portable se reemplaza en su carpeta; la instalada lanza el instalador nuevo cuando este proceso ha terminado. En Linux, el gestor nativo (`linux_package_command`). |
| 10 | Reinicio | El proceso actual sale durante la llamada; la versión nueva arranca y limpia los restos (`cleanup`). |

## Diagrama

[Diagrama: actualizador](../arquitectura/diagramas/actualizador.md).

## Qué lo prueba

- Rust: las de `security.rs` (firmas válidas e inválidas, checksum, tar con rutas peligrosas) y `self_update.rs` (elección del paquete, aplicar, limpiar).
- Scripts: `test:release-signature`, `test:release-ssh-signature`, `test:release-manifest`, `test:release-hash`.
- La suite `installer` de cada build instala, abre y desinstala la versión compilada.

## Para profundizar

- [Cómo se actualiza cada forma de distribución](../uso/instalacion/como-se-actualiza-cada-forma-de-distribucion.md)
- [Doble firma: Ed25519 y OpenSSH](../arquitectura/tecnologias/doble-firma-ed25519-y-openssh.md) y [seguridad de las releases](../desarrollo/compilacion-y-distribucion/seguridad-de-las-releases.md)
