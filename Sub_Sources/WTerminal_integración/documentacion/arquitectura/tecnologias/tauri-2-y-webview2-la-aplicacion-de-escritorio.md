# WTerminal · Tauri 2 y WebView2: la aplicación de escritorio

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Tecnologías](README.md)

## 2. Tauri 2 y WebView2: la aplicación de escritorio

### 2.1 ¿Qué es?

Tauri es un marco para hacer aplicaciones de escritorio con una interfaz web y
un backend en Rust. A diferencia de Electron, no lleva un Chromium dentro: usa
el navegador del sistema. En Windows es WebView2, el motor de Edge; en Linux,
WebKitGTK.

### 2.2 ¿Por qué la usamos?

- **Sustituye a Electron:** WTerminal empezó en Electron. La migración a Tauri
  se cerró y el árbol de Electron sigue en el historial de git
  ([Convenciones del código](../../desarrollo/convenciones.md#convenciones-del-código)).
- **Tamaño:** el portable de un solo archivo de la build 57 ocupa 13,6 MB y el
  instalador, 5,5 MB.
- **Separación:** todo lo que toca el sistema está en Rust y el frontend solo
  pinta ([Arquitectura](../vision-general.md#arquitectura)). Tauri hace de frontera con su IPC
  ([Contrato IPC](../contrato-ipc/README.md#contrato-ipc)).

### 2.3 ¿Para qué sirve en WTerminal?

- La ventana, el IPC entre Svelte y Rust y los complementos oficiales de
  diálogos, portapapeles y abrir enlaces o carpetas.
- El instalador NSIS y el empaquetado ([Compilación y
  distribución](../../desarrollo/compilacion-y-distribucion/README.md#compilación-y-distribución)).
- Si falta WebView2, la app lo detecta antes de abrir la ventana y ofrece
  instalarlo ([WebView2: si falta el runtime](../../uso/instalacion/webview2-si-falta-el-runtime.md#8-webview2-si-falta-el-runtime)).

### 2.4 Alternativas, y por qué esta

- **Electron:** más fácil de empezar, pero cada copia lleva su Chromium (decenas
  de MB más) y el backend es Node. Fue la primera versión.
- **Interfaz nativa** (Win32, WinUI, Qt): sin web, pero sin xterm.js; habría que
  escribir el emulador y repetir la interfaz por sistema.

### 2.5 Ventajas, futuro y curiosidades

- **Una base, dos sistemas:** la misma interfaz sirve para Windows (WTerminal)
  y Linux (LTerminal); solo cambian los adaptadores de `platform/`.
- **Tauri 2 también compila para Android e iOS:** no está en los planes, pero
  la base lo permitiría.
- **Curiosidad:** WebView2 puede dejar de pintar una ventana que no se ve, y la
  app repinta al volver (`refreshAfterWindowResume`). No pasa siempre: en el
  experimento del 13-11, con la ventana minimizada, siguió pintando.

---

[← xterm.js: el emulador de terminal](xterm-js-el-emulador-de-terminal.md) · [ConPTY y portable-pty: hablar con las shells →](conpty-y-portable-pty-hablar-con-las-shells.md)
