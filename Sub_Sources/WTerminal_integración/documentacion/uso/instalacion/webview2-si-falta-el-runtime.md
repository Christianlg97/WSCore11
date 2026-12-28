# WTerminal · WebView2: si falta el runtime

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 8. WebView2: si falta el runtime

Antes de crear la ventana, `platform/windows/webview2.rs` (`ensure_runtime`)
comprueba si el runtime está instalado. Si falta:

1. Usa un instalador puesto **junto al ejecutable**
   (`MicrosoftEdgeWebView2Setup.exe`,
   `MicrosoftEdgeWebView2RuntimeInstallerX64.exe`, que es el offline de
   Microsoft, o `WebView2Bootstrapper.exe`) o el que lleva dentro el portable
   de una build `-WebView2 Offline` (la carpeta de esa build lo trae a su lado
   como `MicrosoftEdgeWebView2Setup.exe`).
2. Si no hay ninguno, descarga el bootstrapper oficial
   (`go.microsoft.com/fwlink/p/?LinkId=2124703`, como mucho 20 MB).
3. Antes de ejecutar cualquiera, comprueba su firma Authenticode con
   `WinVerifyTrust`: tiene que estar firmado por Microsoft Corporation con una
   CA de Microsoft. Un archivo con otro firmante o sin firma no se ejecuta.
4. Si nada funciona, un diálogo de Windows (sin la interfaz web, que es lo que
   falta) ofrece reintentar la descarga, elegir un instalador del disco, abrir
   la página de Microsoft o salir.

Ajustes › Integración › «Si falta WebView2» decide qué hace el arranque:
**preguntar** (de fábrica: el diálogo, antes de descargar nada),
**descargar sin preguntar** o **no descargar nunca** (solo un instalador
local; si no hay, el diálogo sin la opción de descarga). La misma lógica se
puede lanzar a mano, por ejemplo para preparar un equipo sin Internet con el
instalador offline de Microsoft. `wterminal.exe` es una aplicación de ventana:
lanzado tal cual, PowerShell y cmd no esperan a que termine. Con
`Start-Process -Wait` (o `start /wait` en cmd) se espera y se lee el código de
salida, y los mensajes salen en la misma consola:

```powershell
# Busca un instalador junto al .exe o lo descarga
(Start-Process wterminal.exe -ArgumentList '--install-webview2' -NoNewWindow -Wait -PassThru).ExitCode
# Con un instalador concreto
(Start-Process wterminal.exe -ArgumentList '--install-webview2', 'D:\MicrosoftEdgeWebView2RuntimeInstallerX64.exe' -NoNewWindow -Wait -PassThru).ExitCode
```

Termina con código 0 si el runtime queda instalado (o ya lo estaba), 1 si falla
y 2 si la firma del instalador no es de Microsoft. Para despliegues automatizados,
`LTERMINAL_WEBVIEW2_AUTO_INSTALL=0` desactiva todo el preflight y
`LTERMINAL_WEBVIEW2_NO_DIALOG=1` lo deja sin diálogo (si no se resuelve solo,
la app sigue y Tauri informa al crear la ventana). Todo queda en el log de
arranque («WebView2 Runtime ausente», con la opción elegida y cada intento).

---

[← Cómo se actualiza cada forma de distribución](como-se-actualiza-cada-forma-de-distribucion.md) · [Licencias de lo que se instala →](licencias-de-lo-que-se-instala.md)
