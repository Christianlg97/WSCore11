# WTerminal · Actualizador

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Actualizador

```mermaid
flowchart TD
  A["update_check_on_startup / update_check<br/>(al abrir y en Ajustes › Información)"] --> Cfg{"¿se puede actualizar sola?"}
  Cfg -->|"compilación de desarrollo o sin configurar"| E0["update.err.devBuild / notConfigured"]
  Cfg -->|"sí"| B["última release estable de GitHub"]
  B --> Pre{"¿es preliminar?"}
  Pre -->|"sí"| E1["update.err.prerelease: no se ofrece"]
  Pre -->|"no"| N{"is_newer_release"}
  N -->|"no es más nueva"| Z["Al día: no se ofrece nada"]
  N -->|"sí"| P{"¿publica SHA256SUMS.txt,<br/>.sig y .sshsig?"}
  P -->|"falta alguno"| E2["update.err.noSums / noSumsSig / noSumsSshsig:<br/>por seguridad no se ofrece"]
  P -->|"sí"| K{"asset_for_package:<br/>¿hay paquete para esta forma de distribución?"}
  K -->|"no"| E3["update.err.noPackage"]
  K -->|"sí"| C["verified_release_manifest"]
  C --> D{"security::verify_signature (Ed25519)<br/>y verify_ssh_signature (OpenSSH)"}
  D -->|"alguna no vale"| EV["update.err.verification:<br/>«La verificación de seguridad … falló»"]
  D -->|"las dos valen"| Off["Se ofrece; el usuario pulsa Actualizar"]
  Off --> Busy{"¿hay otra en curso?"}
  Busy -->|"sí"| E4["update.err.busy"]
  Busy -->|"no"| F{"security::verify_checksum<br/>del archivo descargado"}
  F -->|"no coincide"| EV
  F -->|"coincide"| H{"PackageKind"}
  H -->|"WindowsInstalled, LinuxDeb, LinuxRpm"| S["installer_staging + launch_installer:<br/>NSIS con UAC o pkexec + apt-get/dnf/zypper/rpm"]
  H -->|"WindowsSingleFile o LinuxAppImage"| G["self_update::validate_payload_tree"]
  H -->|"WindowsFolder (.zip) o LinuxFolder (.tar.gz)"| X["extract + payload_root"]
  X -->|"tar falla"| EX["update.err.extractFailed"]
  X --> G
  G -->|"contenido inesperado"| EV
  G -->|"un solo archivo"| I["sustituir solo el ejecutable"]
  G -->|"carpeta"| J["self_update::apply sobre la carpeta"]
  S -->|"UAC o pkexec cancelado"| EC["update.err.authCancelled:<br/>la versión instalada no cambia"]
  S --> OK
  I --> OK{"¿se aplicó?"}
  J --> OK
  OK -->|"no"| EI["update.err.installFailed: «No se pudo instalar…»<br/>la versión de antes sigue"]
  OK -->|"sí"| R["Reinicia en la versión nueva"]
```


---

[← Paleta de comandos](paleta-de-comandos.md) · [Portable de un solo archivo →](portable-de-un-solo-archivo.md)
