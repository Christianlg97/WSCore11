# WTerminal · xterm.js: el emulador de terminal

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Tecnologías](README.md)

## 1. xterm.js: el emulador de terminal

### 1.1 ¿Qué es?

Una biblioteca que convierte una página web en una terminal: interpreta las
secuencias de escape VT/ANSI (colores, cursor, borrados, pantalla alternativa),
guarda la rejilla y el historial, y pinta el resultado. Es la misma que usa el
terminal integrado de VS Code. WTerminal usa la versión 6 (`@xterm/xterm`) y
cinco complementos:

| Complemento | Para qué |
|---|---|
| `@xterm/addon-fit` | Calcular filas y columnas a partir del tamaño de la casilla |
| `@xterm/addon-image` | Imágenes Sixel dentro de la terminal |
| `@xterm/addon-search` | Buscar en el historial (`Ctrl+Shift+F`) |
| `@xterm/addon-unicode11` | Anchos correctos de emojis y caracteres de Asia oriental |
| `@xterm/addon-web-links` | Enlaces `http`, `https` y `file://` con Ctrl+clic |

### 1.2 ¿Por qué la usamos?

La interfaz de WTerminal es web (Tauri con WebView2), y una interfaz web
necesita un emulador escrito para la web. xterm.js es el estándar de hecho:
maduro, mantenido y probado a diario por millones de personas a través de VS
Code. Escribir un emulador propio sería otro producto entero.

### 1.3 ¿Para qué sirve en WTerminal?

- Pinta lo que entrega ConPTY, con la rejilla del mismo tamaño que la de la
  PTY. Si no coincidieran, los `ESC[fila;colH` caerían en otro sitio
  ([Flujo de salida PTY](../flujos-de-ejecucion/flujo-de-salida-pty.md#2-flujo-de-salida-pty)).
- Recibe el teclado (`onData`) y lo pasa a la cola de entrada
  ([Flujo de entrada, cursor y teclado](../flujos-de-ejecucion/flujo-de-entrada-cursor-y-teclado.md#3-flujo-de-entrada-cursor-y-teclado)).
- Sus manejadores OSC dan las [marcas de orden](../../uso/marcas-de-orden.md#marcas-de-orden) (OSC 133),
  el directorio actual (OSC 7) y los hipervínculos (OSC 8).

### 1.4 Alternativas, y por qué esta

- **Un renderer propio** (como Alacritty con OpenGL o WezTerm con el suyo): da
  más control y rendimiento, pero obliga a reescribir la interfaz entera fuera
  de la web. Está descartado en la
  [comparativa con Alacritty y WezTerm](../../uso/comparativa.md#comparativa-con-alacritty-y-wezterm).
- **Otros emuladores web**, como hterm, el de ChromeOS: menos complementos y
  mucho menos uso fuera de su proyecto.

### 1.5 Ventajas, futuro y curiosidades

- **Desplazamiento horizontal:** xterm.js no lo tiene. WTerminal lo hace en el
  contenedor (`terminal-host`) con una rejilla de al menos 1024 columnas, para
  que una línea larga no se parta ([Diagrama de entrada, salida y
  reflow](../mapa-del-codigo/diagrama-de-entrada-salida-y-reflow.md#diagrama-de-entrada-salida-y-reflow)).
- **xterm 6 no desplaza su elemento en el DOM:** por eso el E2E lee el texto
  con `window.__wtTerminalText` en vez de recorrer la pantalla.
- **A futuro:** hay complementos que aún no se usan, como el renderer WebGL
  (más rápido con mucha salida) o el que serializa la pantalla (guardar y
  restaurar una sesión con colores).

---

[Tauri 2 y WebView2: la aplicación de escritorio →](tauri-2-y-webview2-la-aplicacion-de-escritorio.md)
