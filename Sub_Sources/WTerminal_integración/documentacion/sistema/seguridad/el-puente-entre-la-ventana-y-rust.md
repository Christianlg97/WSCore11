# WTerminal · El puente entre la ventana y Rust

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Seguridad](README.md)

## 1. El puente entre la ventana y Rust

- **Sin `withGlobalTauri`.** El frontend no tiene acceso global al puente: solo
  a los comandos que `api.ts` importa explícitamente.
- **`freezePrototype` desactivado a propósito.** Congelar `Object.prototype`
  deja la ventana en negro: el frontend no llega a montarse.
- **`dragDropEnabled: false`**: arrastrar un archivo sobre la ventana no
  reemplaza la interfaz por él.

---

[Lo que puede cargar la ventana (CSP) →](lo-que-puede-cargar-la-ventana-csp.md)
