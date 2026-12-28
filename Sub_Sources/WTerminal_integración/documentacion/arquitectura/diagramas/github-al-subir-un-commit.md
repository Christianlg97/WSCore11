# WTerminal · GitHub al subir un commit

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## GitHub al subir un commit

La misma lista de pasos (`JOBS`, en `scripts/github-suite.mjs`) se ensaya en el
PC y se ejecuta en GitHub.

```mermaid
flowchart TD
  A["npm run ci:github<br/>scripts/github-suite.mjs"] --> B["snapshot: lo que entraría<br/>en el commit, sin tocar el índice"]
  BLD["windows/build.ps1 (release)<br/>y build-stages.ps1"] -->|"--no-linux, antes<br/>de compilar"| A
  B --> W["runInCopy: copia limpia en Windows,<br/>perfil vacío, PATH mínimo<br/>y administrador (runAsAdmin)"]
  B --> L["runInDistro: Ubuntu WTerminal-CI<br/>de WSL (prepareDistro)"]
  W --> R["runJobs: cada paso de JOBS,<br/>aunque falle otro"]
  L --> R
  R --> V{"¿todo bien?"}
  V -->|"no"| Fix["NO pasaría en GitHub:<br/>resumen.md y registros/"]
  Fix --> A
  V -->|"sí"| C["commit y push a main,<br/>o pull request"]
  C --> Y[".github/workflows/ci.yml:<br/>cinco trabajos a la vez"]
  Y --> S[".github/actions/suite/action.yml<br/>→ github-suite.mjs --here"]
  S --> R2["runJobs en los equipos de GitHub"]
  R2 -->|"falla"| N["anotación en el commit,<br/>resumen y registros 14 días"]
  R2 -->|"pasa"| OK["registros y AppImage<br/>como artefactos, 14 días"]
  N --> A
```

Los demás flujos van aparte: CodeQL, Dependency Review, Scorecard, la
seguridad de los propios flujos, el fuzzing y Wine. `release.yml` solo se lanza
a mano; ver [Build y release](tema-build-y-release.md). Cómo se usa, en
[La suite GitHub](../../desarrollo/pruebas/la-suite-github.md).

---

[← Build y release](tema-build-y-release.md) · [E2E →](e2e.md)
