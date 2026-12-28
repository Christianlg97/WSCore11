# WTerminal · NSIS y el portable: cómo se entrega

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Tecnologías](README.md)

## 6. NSIS y el portable: cómo se entrega

### 6.1 ¿Qué es?

- **NSIS** es el sistema de instaladores para Windows que usa Tauri.
- **El portable** es la app sin instalar: una carpeta en un ZIP.

### 6.2 ¿Por qué la usamos?

Para que cada cual elija: instalarla (accesos directos, PATH, desinstalador) o
llevarla en una carpeta o un USB sin tocar el sistema.

### 6.3 ¿Para qué sirve en WTerminal?

- **El instalador:** `windows/installer/installer.nsi` y `hooks.nsh`, con sus
  traducciones.
- **Dos formas de distribución:** el instalador y la carpeta desempaquetada en
  ZIP ([Instalación para usar la
  aplicación](../../uso/instalacion/README.md#instalación-para-usar-la-aplicación)).
- **Una más, solo si se pide:** `-SingleFile` crea la app en un solo `.exe`
  (`create-single-file-portable.mjs`, con su índice y la marca `WTPORT01` al
  final). No se publica: Defender
  [bloquea ese formato](../../uso/problemas-conocidos/defender-marca-wterminal-como-troyano.md).

### 6.4 Alternativas, y por qué esta

MSI o MSIX son más corporativos y más rígidos para una app que también se usa
portable. NSIS es el que trae Tauri y permite ganchos propios.

### 6.5 Ventajas, futuro y curiosidades

- **La carpeta se actualiza sola,** reemplazando sus archivos por los del ZIP
  nuevo, y si algo falla vuelve a la versión anterior.
- **Cada paquete se abre como recién descargado** antes de dar la build por
  buena, con Defender activo (`windows/test-downloaded-packages.ps1`).
- **Cada cual instala lo que quiere:** la página de componentes ofrece la
  integración, los ajustes de partida y más de treinta programas, y el
  desinstalador, qué quitar además de WTerminal ([el instalador
  modular](../../uso/instalacion/instalador-modular.md)).
- **La build larga lo prueba todo:** instala con un solo UAC, recorre lo
  instalado, desinstala comprobando que no queda nada y captura cada página de
  los dos asistentes.

---

[← Rust: el backend](rust-el-backend.md) · [Doble firma: Ed25519 y OpenSSH →](doble-firma-ed25519-y-openssh.md)
