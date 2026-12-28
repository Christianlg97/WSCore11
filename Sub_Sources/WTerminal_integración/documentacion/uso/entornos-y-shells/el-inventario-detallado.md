# WTerminal · El inventario detallado

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entornos y shells](README.md)

## 2. El inventario detallado

Al abrir Entorno y dependencias se hace además el inventario detallado de cada
distro (shells, gestor de paquetes, herramientas, lenguajes y complementos de
la línea de órdenes): tarda menos de un segundo por distro porque no lanza un
proceso por archivo ni recorre el PATH de Windows que WSL añade (`/mnt/c/...`).
Las órdenes que la app ejecuta dentro de una distro usan `wsl.exe --exec`, que
entrega los argumentos tal cual; con `--` pasarían por la shell de login de la
distro, que expandiría `$variables` antes de tiempo.

---

[← Cómo se agrupan los entornos](como-se-agrupan-los-entornos.md) · [Los REPL de cada distro →](los-repl-de-cada-distro.md)
