# WTerminal · ConPTY y portable-pty: hablar con las shells

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Tecnologías](README.md)

## 3. ConPTY y portable-pty: hablar con las shells

### 3.1 ¿Qué es?

- **ConPTY** es la pseudoconsola de Windows, desde Windows 10 1809. Una shell
  (cmd, PowerShell, WSL…) cree que escribe en una consola de verdad y ConPTY lo
  traduce a un flujo de texto con secuencias VT, que es lo que entiende
  xterm.js.
- **portable-pty** es la biblioteca de Rust, del proyecto WezTerm, que da la
  misma API sobre ConPTY en Windows y sobre `forkpty` en Unix.

### 3.2 ¿Por qué la usamos?

Es la única forma moderna de alojar una shell de Windows dentro de otra app sin
perder colores, cursor ni programas a pantalla completa. portable-pty sustituye
a `node-pty`, que usaba la versión de Electron.

### 3.3 ¿Para qué sirve en WTerminal?

- Cada pestaña es un proceso en su ConPTY; `terminal/pty.rs` lee su salida y
  escribe la entrada ([Arranque, ciclo de una pestaña y
  PTY/ConPTY](../diagramas/arranque-ciclo-de-una-pestana-y-pty-conpty.md#arranque-ciclo-de-una-pestaña-y-ptyconpty)).
- **WTerminal lleva su propio ConPTY:** `conpty.dll` y `OpenConsole.exe` del
  paquete oficial de Microsoft (`Microsoft.Windows.Console.ConPTY`
  1.24.260710001), verificados por SHA-512. El del sistema falla en algunos
  Windows recortados con `STATUS_DLL_INIT_FAILED`, y tarda más de dos minutos
  en dar el error: las pestañas se quedaban en blanco sin decir por qué
  ([conpty.dll](../../uso/instalacion/conpty-dll.md#5-conptydll)).

### 3.4 Alternativas, y por qué esta

- **winpty:** la solución de antes de que existiera ConPTY. Hoy está
  superada.
- **Un bucle de PTY propio**, como el de Alacritty: más trabajo sin ganar nada
  en una app local.
- **El ConPTY del sistema a secas:** es lo más sencillo, pero falla en los
  Windows recortados, que es justo donde corre la VM de pruebas.

### 3.5 Ventajas, futuro y curiosidades

- **El portable de un solo archivo** lleva el ConPTY dentro y lo coloca en
  `%LOCALAPPDATA%\WTerminal\runtime\<huella>` al arrancar ([Portable de un solo
  archivo](../diagramas/portable-de-un-solo-archivo.md#portable-de-un-solo-archivo)).
- **Curiosidad medida:** el OpenConsole 1.24 de la app repinta todas las filas
  de debajo del cursor por las columnas de la PTY. Con Python y pyreadline3
  eran 84 KB por tecla a 1024 columnas, frente a 279 bytes con el del sistema.
  De ahí el modo «Python con el ancho visible» ([Problemas
  conocidos](../../uso/problemas-conocidos/README.md#problemas-conocidos)).

---

[← Tauri 2 y WebView2: la aplicación de escritorio](tauri-2-y-webview2-la-aplicacion-de-escritorio.md) · [Svelte 5, Vite y TypeScript: el frontend →](svelte-5-vite-y-typescript-el-frontend.md)
