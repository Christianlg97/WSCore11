# WTerminal · Todo lo que se puede instalar (Windows)

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entorno y dependencias](../README.md) › Todo lo que se puede instalar (Windows)

## 11. Todo lo que se puede instalar (Windows)


El catálogo completo de «Entorno y dependencias» en Windows, tal como lo
guarda la propia app (`%APPDATA%\wterminal\install-actions-snapshot.json`,
el que se pinta al abrir el panel antes de las sondas). Cada fila es una
herramienta: su apartado, para qué sirve (la descripción del catálogo), con
qué se instala y qué acciones ofrece.

- **Acciones:** se sacó de la VM de la build, con casi todo instalado. Por eso
  muchas muestran «Actualizar, Desinstalar, Ver versión»: en un equipo donde
  falta, la misma fila ofrece «Instalar». Nunca se ven las dos mitades a la vez.
- **Se instala con:** el gestor de la orden que escribe la acción en la
  terminal (WinGet con su id, npm, pip, cargo, Composer, apt dentro de WSL…).
  Con la carpeta propia activa, lo que se instala va a ella (ver «Carpeta
  propia»).
- **WSL:** las distribuciones que se pueden instalar y las herramientas que
  se gestionan dentro de cada una con su gestor, como root (`-u root`).
- **Linux:** el catálogo es el mismo por grupos, pero cada herramienta usa el
  paquete del gestor de la distribución (`pkg-*`) en vez de WinGet. El gestor
  se elige por la familia de os-release y en los sistemas de solo lectura pasa
  delante Homebrew: [Cualquier Linux](../cualquier-linux-gestores-permisos-y-solo-lectura.md).

## Contenido

| Página | De qué trata |
|---|---|
| [Actualizaciones](actualizaciones.md) |  |
| [Shells (6 herramientas, 18 acciones)](shells-6-herramientas-18-acciones.md) |  |
| [Complementos de shell (2 herramientas, 4 acciones)](complementos-de-shell-2-herramientas-4-acciones.md) |  |
| [Sistema y herramientas (18 herramientas, 53 acciones)](sistema-y-herramientas-18-herramientas-53-acciones.md) |  |
| [Lenguajes (56 herramientas, 166 acciones)](lenguajes-56-herramientas-166-acciones.md) |  |
| [Frameworks (227 herramientas, 265 acciones)](frameworks-227-herramientas-265-acciones.md) |  |
| [Inteligencia artificial (59 herramientas, 78 acciones)](inteligencia-artificial-59-herramientas-78-acciones.md) |  |
| [Visores de archivos (13 herramientas, 28 acciones)](visores-de-archivos-13-herramientas-28-acciones.md) |  |
| [Virtualización (5 herramientas, 10 acciones)](virtualizacion-5-herramientas-10-acciones.md) |  |
| [WSL (97 herramientas, 238 acciones)](wsl-97-herramientas-238-acciones.md) |  |
| [Contenedores y Kubernetes (8 herramientas, 27 acciones)](contenedores-y-kubernetes-8-herramientas-27-acciones.md) |  |
| [Android · ADB (1 herramientas, 5 acciones)](android-adb-1-herramientas-5-acciones.md) |  |
| [Red y acceso remoto (4 herramientas, 10 acciones)](red-y-acceso-remoto-4-herramientas-10-acciones.md) |  |
