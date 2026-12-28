# `windows/build.ps1`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `windows/build.ps1`

*PowerShell · 3361 líneas · lo ejecuta `npm run dist:win`, `npm run dist:win:fast`, `npm run dist:win:installer`, `npm run dist:win:validate`, `npm run dist:win:quick`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Backup-VersionManifests` | función | — |
| `Restore-VersionManifests` | función | — |
| `Add-PostBuildIssue` | función | — |
| `Add-BuildTest` | función | — |
| `Get-BuildArtifactsDir` | función | — |
| `Format-BuildSize` | función | — |
| `Write-BuildSummary` | función | — |
| `Write-Step` | función | — |
| `Write-Ok` | función | — |
| `Write-NativeOutputTail` | función | Las últimas líneas de la última orden nativa capturada (Invoke-Native -CaptureOutput). Esa salida se enseña con Out-Host, que va a la consola y no a los flujos de PowerShell: la build larga por etapas, que redirige `*>&1` a su registro con la consola oculta, la perdía. La 59 (13-11) cayó en «Compilando el binario» sin una sola línea del compilador; repetida a mano, compiló. |
| `Write-Warn` | función | — |
| `Write-Err` | función | — |
| `Get-Sha256Hash` | función | — |
| `Read-BuildChoice` | función | — |
| `Get-LastSigningKeysDirFile` | función | — |
| `Get-DefaultSigningKeysDir` | función | — |
| `Resolve-SigningKeysDir` | función | — |
| `Find-SigningKeyIn` | función | Cada clave se busca en la carpeta y en su subcarpeta .ssh, la estructura habitual cuando se mueve tal cual la carpeta .ssh del perfil. |
| `Get-SigningKeyFile` | función | — |
| `Invoke-Native` | función | Ejecuta un comando nativo y devuelve SOLO su codigo de salida. |
| `Assert-E2eReport` | función | — |
| `Show-SmokeDiagnostics` | función | — |
| `Test-SmokeReady` | función | — |
| `Test-Command` | función | — |
| `Get-WTerminalProgramRoots` | función | — |
| `Resolve-ProbeExecutable` | función | — |
| `Initialize-NpmCompatibilityShim` | función | — |
| `Get-WebView2RuntimeVersion` | función | — |
| `Get-MsEdgeDriverVersion` | función | — |
| `Get-VersionBuild` | función | — |
| `Test-MsEdgeDriverCompatibility` | función | — |
| `Ensure-MsEdgeDriver` | función | — |
| `Get-WslDistros` | función | — |
| `Ensure-Wsl` | función | — |
| `Invoke-CrossLinuxTests` | función | — |
| `Set-CargoBuildProfile` | función | Tauri debe seguir usando --release para conservar sus rutas de salida y el empaquetado existente. Cargo permite cambiar los ajustes del perfil release por variables de entorno: -Fast acelera iteraciones sin duplicar la configuración Tauri ni dejar una carpeta target distinta que el empaquetador no sepa localizar. |
| `Resolve-BuildPathTarget` | función | Espacio libre en la unidad del repositorio. Una build completa necesita unos 3 GB para las pruebas, 3 GB para la release y 1-2 GB para paquetes, E2E y vídeo, más lo que instale si faltan herramientas (Build Tools, Rust). Sin este aviso, la build se quedaba sin disco a mitad y fallaba con un «os error 112» difícil de relacionar. |
| `Get-BuildFreeGb` | función | Si la unidad del temporal no llega a los 5 GB de E2E y vídeo y la de `target` va sobrada, el temporal de esta build pasa junto a `target` (23-11: C: con 2,3 GB y E: con 22). Solo para este proceso y los que lance. |
| `Get-NodeVersion` | función | — |
| `Refresh-EnvironmentPath` | función | — |
| `Get-VisualStudioInstallationPath` | función | — |
| `Import-MSVCEnvironment` | función | — |
| `Test-MSVCLinker` | función | — |
| `Get-RustLldPath` | función | — |
| `Test-MSVCImportLibraries` | función | — |
| `Test-WindowsLinker` | función | — |
| `Use-RustLldLinker` | función | — |
| `Find-SevenZip` | función | — |
| `Find-Ffmpeg` | función | El recorrido con vídeo (-VideoTest, incluido en -ReleaseValidation, y el de -QuickValidation) codifica los fotogramas con ffmpeg. En un Windows limpio no está y la suite fallaba al final, tras ~10 minutos de recorrido, sin vídeo. El E2E lo busca también dentro de los paquetes de WinGet, que es donde lo deja esta instalación. |
| `Import-UpdateTrustMaterialForBuild` | función | --------------------------------------------------------------------------- 6. Compilacion --------------------------------------------------------------------------- Las claves públicas de actualización forman parte del ejecutable: no basta con firmar después el ZIP. Cargarlas antes de invocar Tauri permite que `build.rs` las pase a rustc y evita publicar una aplicación que solo descubre el problema al pulsar «Volver a comprobar». |
| `Invoke-TauriBuild` | función | — |
| `Find-WebView2Loader` | función | — |
| `Ensure-WebView2Loader` | función | — |
| `Find-PortableWebView2Bootstrapper` | función | — |
| `Extract-OfflineWebView2Installer` | función | — |
| `Import-LocalSigningMaterial` | función | — |
| `Sync-PublishedFiles` | función | Un apagado brusco a los pocos minutos dejó en release\ el instalador con su final a ceros y SHA256SUMS.txt, .sig y .sshsig llenos de ceros: Windows aún no había escrito su contenido. Cada archivo publicado se vuelca a disco (FlushFileBuffers) antes de seguir con pruebas largas. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`shortcutOpenSystemExplorer`, `shortcutPaneLeft`
