# WTerminal · Los builders directos

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 5. Los builders directos

Los menús llaman a los builders mantenidos que siguen debajo de `linux/` y
`windows/`; esos puntos directos se conservan para CI y automatización avanzada.
Así, el flujo habitual queda en un solo menú `.sh` o `.ps1` por plataforma sin
perder las opciones especializadas de release, Wine, E2E y WSL.

```powershell
windows\build.ps1          # ruta directa: EXE + NSIS + checks + smoke + E2E
windows\build.ps1 -Fast -NoExtendedTests -SkipChecks  # iteración rápida de desarrollo
windows\build.ps1 -NoInstaller -NoRun  # solo la carpeta y su ZIP
windows\build.ps1 -SingleFile  # además, la app en un solo .exe (no se publica: Defender lo bloquea)
windows\build.ps1 -NoRun -NonInteractive -ReleaseValidation  # validación completa para dar una release por buena
windows\build.ps1 -NoRun -NonInteractive -QuickValidation    # la misma validación sin repetir el recorrido completo
windows\build.ps1 -GitHubSuite  # antes de compilar, los trabajos de Windows que hará GitHub (las dos de arriba ya la llevan; -NoGitHubSuite la quita)
windows\build.ps1 -WebView2 Offline  # variante sin Internet: el NSIS y la carpeta llevan el instalador offline de WebView2
```

### 5.1 WebView2: Download u Offline

`-WebView2 Download` (de serie) deja los paquetes en unos pocos MB más
la aplicación: el NSIS usa el `downloadBootstrapper` de Tauri y la carpeta y el
portable no llevan instalador, porque el arranque lo resuelve si falta (ver
[WebView2: si falta el runtime](../../uso/instalacion/webview2-si-falta-el-runtime.md#8-webview2-si-falta-el-runtime)).
`-WebView2 Offline` escribe una configuración temporal con
`webviewInstallMode = offlineInstaller`, saca con 7-Zip el instalador offline
de ese NSIS y lo reutiliza en la carpeta (como `MicrosoftEdgeWebView2Setup.exe`)
y dentro del portable. La build comprueba el tamaño según el modo: un NSIS
Offline de menos de 100 MB o uno Download de 100 MB o más la paran, porque
significa que el modo no se aplicó.

### 5.2 Linux

```bash
linux/build.sh
linux/build.sh --fast --no-extended-tests --skip-checks  # iteración rápida de desarrollo
```

### 5.3 El selector interactivo

Al ejecutar `windows\build.ps1` o `linux/build.sh` sin argumentos desde una
consola interactiva aparece un selector previo. Sus valores predeterminados son
la release más completa: perfil optimizado, checks estrictos, artefacto final,
smoke, batería ampliada y E2E; en Windows incluye EXE y NSIS, y en
Linux incluye el AppImage. Enter conserva esos valores. Las ejecuciones con
argumentos explícitos, `-NonInteractive`/`--non-interactive` o entrada
redirigida no preguntan nada y mantienen igualmente la ruta completa, salvo que
se solicite una excepción (`-NoInstaller`, `-NoExtendedTests`, `-SkipChecks`,
`--fast`, etc.).

---

[← Firma de los commits de Git](firma-de-los-commits-de-git.md) · [Validar Windows desde Linux (Wine) →](validar-windows-desde-linux-wine.md)
