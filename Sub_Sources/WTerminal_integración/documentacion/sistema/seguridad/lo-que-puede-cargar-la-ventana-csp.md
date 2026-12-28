# WTerminal · Lo que puede cargar la ventana (CSP)

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Seguridad](README.md)

## 2. Lo que puede cargar la ventana (CSP)

### 2.1 Qué se permite

**CSP estricta**: `default-src 'none'`, sin `connect-src` a nada que no sea el
propio IPC. El frontend no puede hacer peticiones de red por su cuenta. Los
scripts solo pueden venir de la propia app.

### 2.2 Las dos excepciones, y por qué

- `'wasm-unsafe-eval'` permite compilar el WebAssembly del decodificador de
  imágenes Sixel de xterm, sin admitir `eval` de JavaScript ni scripts en línea.
- Los estilos en línea sí se permiten (`style-src 'unsafe-inline'`) y Tauri no
  añade nonces a `style-src` (`dangerousDisableAssetCspModification: ["style-src"]`):
  con un nonce el navegador ignora `'unsafe-inline'` y bloqueaba las hojas que
  xterm crea al arrancar, con lo que los 16 colores ANSI, la negrita y la
  cursiva salían en gris normal.

---

[← El puente entre la ventana y Rust](el-puente-entre-la-ventana-y-rust.md) · [Red y descargas →](red-y-descargas.md)
