# WTerminal · Qué tipos de script reconoce

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Biblioteca de scripts](README.md)

## 3. Qué tipos de script reconoce

Los mismos que «Ejecutar en WTerminal» en el Explorador de Windows y que
`wterminal run`: las extensiones de la tabla común
([`scripts/runners.rs`](../../referencia/codigo/src-tauri/src/scripts/runners.rs.md)),
con el mismo nombre, los mismos grupos y la misma orden. Un tipo que se añade a
esa tabla aparece en los tres sitios. La lista completa, con el programa de cada
uno, está en
[la integración con Windows](../../sistema/integracion-con-windows/explorador-buscador-y-asociaciones.md#las-extensiones).

Además reconoce:

- **Tus extensiones.** Cada línea `ext=orden {file}` de Ajustes ›
  Integración con Windows (`scriptRunCommands`) añade su casilla en «Las que
  añades tú». Si la extensión ya estaba en la lista, tu orden manda sobre la de
  la tabla.
- **Los scripts sin extensión**, por su shebang: uno con `#!/usr/bin/env python3`
  es de la casilla de Python.
- **Lo que no se ejecuta en la terminal**: paquetes de Linux, archivos del
  Registro, web, configuración, imágenes, audio y vídeo. Se abren con la
  aplicación del sistema.

En **Ruta actual** solo sale lo que se puede ejecutar, y el código fuente
(Python, JavaScript, Rust, Go, Java, SQL, los de compilar…) solo si parece
pensado para lanzarse: tiene shebang, está en `package.json#bin`, tiene el bit
ejecutable o está en una carpeta `scripts`, `bin`, `tools`, `tasks`,
`commands`, `cli` o `hooks`. Así un proyecto de Rust no llena la lista con su
código. Los scripts de shell, los de Windows, las máquinas virtuales y tus
extensiones salen estén donde estén. En la **Biblioteca** sale todo lo que esté
marcado.

---

[← Topes del escáner](topes-del-escaner.md) · [El buscador →](el-buscador.md)
