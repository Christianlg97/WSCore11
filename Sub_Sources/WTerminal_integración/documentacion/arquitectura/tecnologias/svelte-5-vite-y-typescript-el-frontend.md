# WTerminal · Svelte 5, Vite y TypeScript: el frontend

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Tecnologías](README.md)

## 4. Svelte 5, Vite y TypeScript: el frontend

### 4.1 ¿Qué es?

- **Svelte** es un marco de interfaz que se compila: el navegador recibe
  JavaScript ya resuelto, sin una biblioteca grande en tiempo de ejecución.
  La versión 5 usa «runas» (`$state`, `$derived`, `$effect`) para el estado.
- **Vite** compila y sirve el frontend.
- **TypeScript** añade tipos al JavaScript.

### 4.2 ¿Por qué la usamos?

Para una interfaz que «solo pinta», Svelte da componentes pequeños y rápidos
con muy poco código de pegamento. Los tipos de TypeScript son los mismos que
devuelve el backend (`src/lib/types.ts`), y `svelte-check` los valida en cada
build.

### 4.3 ¿Para qué sirve en WTerminal?

- Los componentes: la terminal (`TerminalPane.svelte`), la barra, los paneles,
  Ajustes, la paleta y el chat de agentes.
- El estado compartido: `appState.svelte.ts`.
- La lógica pura, sin interfaz, en `src/lib/*.ts`, que se prueba en Node con
  `scripts/test-frontend-logic.mjs`.

### 4.4 Alternativas, y por qué esta

React y Vue también servirían. Llevan más código en tiempo de ejecución y no
aportan nada que aquí haga falta.

### 4.5 Ventajas, futuro y curiosidades

- **El frontend nunca llama a `invoke` directamente:** todo pasa por
  `src/lib/api.ts`, el único sitio que conoce los nombres de los comandos.
- **El E2E lee estados internos** por funciones de diagnóstico de solo
  lectura (`__wtTerminalState`, `__wtInputState`, `__wtPendingIpc`), sin
  tocar nada ([Datos, logs y diagnóstico](../../sistema/datos-y-registros/README.md#datos-logs-y-diagnóstico)).

---

[← ConPTY y portable-pty: hablar con las shells](conpty-y-portable-pty-hablar-con-las-shells.md) · [Rust: el backend →](rust-el-backend.md)
