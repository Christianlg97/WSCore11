# WTerminal · Rust: el backend

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Tecnologías](README.md)

## 5. Rust: el backend

### 5.1 ¿Qué es?

Un lenguaje compilado, rápido y con memoria segura sin recolector de basura.

### 5.2 ¿Por qué la usamos?

Tauri lo pide para el backend. Además, es el lado que toca el sistema
(procesos, Registro, archivos, red y firmas), y ahí conviene un lenguaje que
evite toda una clase de errores de memoria.

### 5.3 ¿Para qué sirve en WTerminal?

Algunas piezas, por crate:

| Crate | Para qué |
|---|---|
| `portable-pty` | Las pestañas sobre ConPTY o `forkpty` |
| `tokio` | Un runtime con más hilos que el de fábrica, para que los comandos que esperan no dejen sin hilos al resto |
| `reqwest` con `rustls` | Descargas (WebView2, actualizaciones) |
| `ring` | Comprobar las firmas Ed25519 de las releases |
| `windows` | Win32: firmas Authenticode, DPAPI para las claves de IA, los mensajes de `cmd.exe`, la consola |
| `winreg` | Leer el Registro sin lanzar `reg.exe` decenas de veces |
| `sysinfo` | El banner del sistema: CPU, memoria y discos |

### 5.4 Alternativas, y por qué esta

Con Electron el backend era Node. Tres crates sustituyen lo que Node traía de
serie (`sysinfo`, `reqwest` y `portable-pty`), y el resto se escribe con lo
mínimo.

### 5.5 Ventajas, futuro y curiosidades

- **Las pruebas de Rust** (más de mil) corren en cada build con `cargo test`, y
  clippy con `-D warnings`.
- **Cada módulo abre diciendo de dónde viene** (`//! Port de
  electron/main/…`) y explica el porqué en español.

---

[← Svelte 5, Vite y TypeScript: el frontend](svelte-5-vite-y-typescript-el-frontend.md) · [NSIS y el portable: cómo se entrega →](nsis-y-el-portable-como-se-entrega.md)
