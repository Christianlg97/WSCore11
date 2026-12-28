# WTerminal · Build y release

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Build y release

```mermaid
flowchart TD
  A["build-tools/build.ps1 (menú)<br/>→ windows/build.ps1<br/>(por etapas: build-stages.ps1)"] --> B{"npm run check:<br/>tipos, formato, clippy, tests, contratos"}
  B -->|"falla"| Stop["se para: no se compila"]
  B -->|"pasa"| GH{"builds de release:<br/>github-suite.mjs --no-linux"}
  GH -->|"falla"| Stop
  GH -->|"pasa"| C["Invoke-TauriBuild: release, NSIS y desempaquetado"]
  C --> D["solo con -SingleFile:<br/>create-single-file-portable.mjs + --verify"]
  C --> E{"smoke mínimo: frontend, xterm y PTY<br/>+ E2E completo del desempaquetado<br/>(y del .exe único, si se pidió)"}
  D --> E
  E -->|"falla"| NP["release/ con<br/>NO-PUBLICAR.txt"]
  E -->|"pasa"| G["release/: zip, setup y SHA256SUMS.txt,<br/>con NO-PUBLICAR.txt mientras dura la validación"]
  G --> Keys{"¿claves de firma?"}
  Keys -->|"no"| NoSig["sin firmas (se para si LTERMINAL_REQUIRE_SIGNING):<br/>el actualizador no aceptaría esa release"]
  Keys -->|"sí"| H["sign-release-manifest.mjs (.sig) +<br/>sign-release-ssh.mjs (.sshsig), verificadas"]
  H --> DL{"test-downloaded-packages.ps1:<br/>¿se abre cada paquete<br/>recién descargado?"}
  DL -->|"no: Defender lo para"| NP
  DL -->|"sí"| J["run-e2e-suite.mjs, <br/>una sola pasada:<br/>focused, video, downloads,<br/>dependency-audit, installer,<br/>components, nuevas,<br/>intermitentes (×3),<br/>entornos-opcionales,<br/>distribution, admin-actions"]
  J --> REP["build-report.mjs, también si algo falla:<br/>informe + zip de adjuntos<br/>y plantilla documentacion/versiones/‹versión›.json"]
  REP --> V{"¿todas en verde<br/>y ninguna omitida?"}
  V -->|"no"| NP
  V -->|"sí: se quita<br/>NO-PUBLICAR.txt"| Pend{"¿campos «RELLENAR»?"}
  Pend -->|"sí"| Fill["AVISO en la build: rellenarlos<br/>y rehacer con --solo-pagina"]
  Fill --> Pend
  Pend -->|"no"| Rel["build-report.mjs --release (sola, si hay claves):<br/>el informe a release/<br/>y SHA256SUMS con su cabecera, firmado otra vez"]
  Rel --> AS["assemble-release.mjs: Windows + Linux,<br/>manifiesto común firmado"]
  AS --> PUB["publish-github-release.mjs: borrador en GitHub,<br/>se niega con un informe sin rellenar"]
```


---

[← Instalador y desinstalador](instalador-y-desinstalador.md) · [GitHub al subir un commit →](github-al-subir-un-commit.md)
