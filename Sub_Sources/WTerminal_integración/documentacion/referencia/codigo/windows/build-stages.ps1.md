# `windows/build-stages.ps1`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `windows/build-stages.ps1`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Larga por etapas y reanudable (22-11): comprobación previa opcional, `build.ps1 -FullTests -NoFocusedTests`, una suite cada vez con `run-e2e-suite.mjs` y veredicto; estado en `artifacts\build-stages\<etiqueta>`; reanudación tras reinicio con `-ResumeAfterReboot`. Antes de `video` y `dependency-audit`, que graban vídeo, instala ffmpeg si falta (`Gyan.FFmpeg.Essentials`, como `build.ps1`): la compilación va sin `-VideoTest` y en un Windows limpio las dos fallaban con «spawn ffmpeg ENOENT» (29-11, build 88).

*PowerShell · 336 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Write-Stage` | función | — |
| `Repair-ConsoleLine` | función | — |
| `Invoke-Logged` | función | — |
| `Resolve-KeysDir` | función | — |
