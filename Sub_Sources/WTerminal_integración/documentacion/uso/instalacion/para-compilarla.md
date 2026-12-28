# WTerminal · Para compilarla

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 2. Para compilarla

- **Node.js ≥ 22.12** — solo construye el frontend; la app final no lleva Node.
- **Rust ≥ 1.77** (`rustup`). Es la MSRV declarada: no se usan APIs más nuevas.
- **Linux**: las bibliotecas de desarrollo de WebKitGTK. `linux/build.sh` las
  comprueba antes de compilar y dice el comando de instalación de apt, dnf y
  pacman si falta alguna.
- **Windows**: Node.js y Rust mediante `rustup`. Visual Studio Build Tools con
  la carga de trabajo C++ y el Windows SDK son la ruta recomendada. `windows/build.ps1`
  importa automáticamente el entorno de MSVC y, si no está disponible, acepta el
  `rust-lld.exe` incluido en el toolchain para la build portable `--no-bundle`.
  El instalador NSIS puede seguir necesitando las herramientas de Visual Studio
  según los recursos nativos que se empaqueten.
- **Compilar Windows desde Linux**: además de lo anterior, MinGW x64
  (`x86_64-w64-mingw32-gcc`) y, para el smoke opcional, Wine. El script puede
  instalar esos paquetes con el gestor de la distribución.

Los chequeos de Rust lanzados desde npm usan `scripts/run-rust-tool.mjs`: si la
sesión ya estaba abierta cuando se instaló Rust, buscan también en
`%USERPROFILE%\\.cargo\\bin` y no exigen reiniciar la terminal para que `cargo
fmt`, `clippy` o los tests estén disponibles.

---

[← Para usar la aplicación](para-usar-la-aplicacion.md) · [Para las pruebas E2E →](para-las-pruebas-e2e.md)
