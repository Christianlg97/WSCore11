# `build-tools/build.ps1`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `build-tools/build.ps1`

*PowerShell · 871 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Pause-Menu` | función | — |
| `Read-MenuChoice` | función | — |
| `Confirm-MenuAction` | función | — |
| `Invoke-MenuAction` | función | — |
| `Read-KeysDirArguments` | función | windows/build.ps1 se lanza con -NonInteractive y no puede preguntar, así que la carpeta de claves se pide aquí y se le pasa con -KeysDir. Enter acepta la última usada (o Escritorio\Claves SSH); «-» genera la release sin firmar. |
| `Invoke-LinuxBuild` | función | — |
| `Invoke-LinuxBuildWithoutExtendedTests` | función | — |
| `Invoke-WindowsCrossBuild` | función | — |
| `Invoke-WindowsCrossBuildWithoutExtendedTests` | función | — |
| `Invoke-WindowsWineTests` | función | — |
| `Invoke-LinuxAndWindowsBuild` | función | — |
| `Invoke-DebugBuild` | función | La versión de depuración sin pruebas: la más rápida para probar a mano. |
| `Invoke-StagedBuild` | función | Larga por etapas (windows/build-stages.ps1): reanudable con la misma etiqueta. |
| `Invoke-TargetedTests` | función | Pruebas dirigidas con la compilación rápida (scripts/dev-test.mjs). |
| `Invoke-IntermittentTests` | función | Las que alguna vez fallaron, cinco veces cada una (suite «intermitentes»). |
| `Invoke-RealInstall` | función | Instalación real del catálogo (suite «real-install»): cambia el equipo. |
| `Show-DevelopmentMenu` | función | — |
| `Show-BackendMenu` | función | — |
| `Show-BuildMenu` | función | — |
| `Show-TestsMenu` | función | — |
| `Show-CleanMenu` | función | — |
| `Read-Default` | función | — |
| `Read-Option` | función | — |
| `Get-BuildMemory` | función | — |
| `Set-BuildMemory` | función | — |
| `Get-AppVersion` | función | — |
| `Read-DevTestTests` | función | Paso «pruebas» de las builds de dev-test (depuración y rápida). |
| `Read-SigningChoice` | función | Paso «firma»: devuelve la carpeta de claves o '' para no firmar. |
| `Read-CopyChoice` | función | Paso «copia adicional»: devuelve la carpeta destino o ''. |
| `Copy-BuildOutput` | función | — |
| `Read-SkipWslArguments` | función | — |
| `Show-NativeBuildWizard` | función | Compilar para este sistema, paso a paso. |
| `Show-CrossBuildMenu` | función | Compilar para el otro sistema. |
| `Show-TestBuildMenu` | función | Pruebas sobre una build ya compilada, sin recompilar. |
| `Show-SignMenu` | función | Firmar una build ya compilada. |
| `Get-ReportSources` | función | Informe de la versión de una build ya hecha (23-12, Romen: «una opción en el script de buildeo, para generarlos de forma independiente»). Vale para las builds por etapas (artifacts\build-stages\<etiqueta>) y para cualquier pasada de suites (artifacts\release-validation\<carpeta>: windows/build.ps1, «3. Probar una build ya compilada»…). Se pueden añadir pasadas posteriores sobre el mismo ejecutable: sustituyen los escenarios que repiten y el informe lo dice. |
| `Show-ReportMenu` | función | — |
| `Show-ReleaseFreshness` | función | ¿La release de release\ corresponde al código actual? Si hay archivos de la app más nuevos que su primer paquete, se avisa al abrir el menú: así no se prueba ni se publica un binario anterior a los últimos cambios sin darse cuenta. |
