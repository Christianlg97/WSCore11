# WTerminal · Lo que tiene que pasar antes de compilar

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Pruebas](README.md)

## 2. Lo que tiene que pasar antes de compilar

```bash
npm run check
```

Pasa la verificación de versión, recursos, arquitectura, scripts de build,
enlaces locales de documentación, traducciones, contratos cruzados,
lógica ejecutable del frontend, superficie de tests y superficie lógica,
`svelte-check`, `cargo fmt --check`, `cargo clippy -D warnings` y los tests de
Rust. Es lo que tiene que estar en verde antes de compilar.

---

[← Los tests de Rust](los-tests-de-rust.md) · [Auditoría de release y comportamiento observable →](auditoria-de-release-y-comportamiento-observable.md)
