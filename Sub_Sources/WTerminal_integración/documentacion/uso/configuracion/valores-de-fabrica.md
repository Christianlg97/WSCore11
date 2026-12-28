# WTerminal · Valores de fábrica

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Configuración](README.md)

## 5. Valores de fábrica

Los valores de fábrica viven en `src-tauri/default_settings.toml`; Cargo los
incluye en el binario y los valida al iniciar. La versión se sincroniza entre
`package.json`, `package-lock.json`, `Cargo.toml` y `Cargo.lock`; los scripts
de empaquetado la solicitan y `npm run check:version` evita divergencias.

---

[← Buscar un ajuste](buscar-un-ajuste.md) · [Metadatos del paquete →](metadatos-del-paquete.md)
