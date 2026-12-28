# WTerminal · Pruebas E2E con WebDriver: comprobar lo que se ve

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Tecnologías](README.md)

## 8. Pruebas E2E con WebDriver: comprobar lo que se ve

### 8.1 ¿Qué es?

Pruebas de punta a punta: un programa abre la app de verdad, teclea y hace clic
como una persona, y comprueba lo que sale en pantalla.

### 8.2 ¿Por qué la usamos?

Casi todos los fallos de una terminal son de tiempos y de pantalla: un eco que
llega tarde, una línea partida o un Intro que no llega. Eso solo se ve con la
app de verdad, una shell de verdad y su ConPTY.

### 8.3 ¿Para qué sirve en WTerminal?

- WebDriver con el driver de Edge y el protocolo de depuración de WebView2
  (`scripts/e2e-native-driver.mjs`).
- Capturas y vídeo de cada escenario.
- Suites `focused`, `video`, `downloads`, `dependency-audit`, `installer` y
  `components` ([E2E](../diagramas/e2e.md#e2e), [Pruebas](../../desarrollo/pruebas/README.md#pruebas)).

### 8.4 Alternativas, y por qué esta

- **Playwright** se usa para algo concreto: la barra montada en un Chromium
  sin ventana, con 504 combinaciones de ancho, idioma y controles
  (`npm run test:toolbar-layout`).
- **La app entera** necesita su ventana real de WebView2 con su ConPTY detrás,
  y eso lo gobierna el driver de Edge (WebDriver) con el protocolo de
  depuración de WebView2.
- **Las pruebas unitarias** no ven ConPTY ni la pantalla.

### 8.5 Ventajas, futuro y curiosidades

El fallo intermitente de `tab-tools` (builds 56 y 58) se encontró así:
- un escenario que lo reproduce (`hidden-enter`);
- un diagnóstico de la cola de entrada (`__wtInputState`);
- y la cola de entrada arreglada ([Flujo de entrada, cursor y
  teclado](../flujos-de-ejecucion/flujo-de-entrada-cursor-y-teclado.md#3-flujo-de-entrada-cursor-y-teclado)).

---

[← Doble firma: Ed25519 y OpenSSH](doble-firma-ed25519-y-openssh.md) · [Clink, PSReadLine y ble.sh: la línea de órdenes →](clink-psreadline-y-ble-sh-la-linea-de-ordenes.md)
