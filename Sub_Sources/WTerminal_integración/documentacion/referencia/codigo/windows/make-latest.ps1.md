# `windows/make-latest.ps1`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `windows/make-latest.ps1`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): La versión «Latest» (21-11): copia una release ya hecha con «Latest» en lugar del número, comprueba antes sus sumas, calcula `SHA256SUMS.txt`, lo firma como la build y deja `LATEST-ORIGEN.txt`; sin cambios no hace nada. `windows/build.ps1 -Latest` la llama al terminar en verde.

**Lo que dice el propio archivo:**

> Crea la versión «Latest» de WTerminal a partir de una release ya hecha.
>
>
>     La release se ofrece de dos formas: la versionada (WTerminal-1.0.0-…) y la
>     «Latest», con los mismos archivos y el número cambiado por «Latest», para
>     enlaces y automatizaciones que siempre quieren la última:
>
>         WTerminal-Latest-x64-setup.exe
>         WTerminal-Unpacked-Latest.zip
>         WTerminal-Latest-Portable.exe   (solo si la release se hizo con -SingleFile)
>
>     El script copia esos archivos desde una release (por defecto release\, la
>     última que dejó la build), comprueba antes sus sumas, calcula las nuevas en
>     SHA256SUMS.txt y las firma igual que la build (Ed25519 y SSHSIG) si hay
>     claves. Si la Latest que ya existe salió de esos mismos archivos, no hace
>     nada: no hay cambios. Deja en LATEST-ORIGEN.txt de qué versión y de qué
>     carpeta salió.
>
>     No compila nada: para una Latest de código nuevo, primero la build
>     (windows\build.ps1 -Latest la crea sola al terminar en verde).
>
>
>     powershell -ExecutionPolicy Bypass -File windows\make-latest.ps1
>     powershell -ExecutionPolicy Bypass -File windows\make-latest.ps1 -From E:\WTerminal\releases\77 -KeysDir "C:\Users\yo\Desktop\Claves SSH"

*PowerShell · 216 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Write-Ok` | función | — |
| `Write-Warn` | función | — |
| `Write-Step` | función | — |
| `Resolve-Folder` | función | — |
| `Get-Sha256` | función | — |
| `Read-Sums` | función | Las sumas de SHA256SUMS.txt: «<hash> <nombre>» por línea. |
| `Find-Key` | función | ---- Firma, como la build ------------------------------------------------- |
