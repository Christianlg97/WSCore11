# WTerminal · El panel de dependencias abre con el catálogo estructural sin esperar a las sondas

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Problemas conocidos](README.md)

## 6. El panel de dependencias abre con el catálogo estructural sin esperar a las sondas

Tras preparar la primera terminal, la detección completa se calienta
en segundo plano; al desplegar una herramienta se reutiliza el estado confirmado
o se comprueba solo su familia si todavía no está en caché. **Repetir detección**
fuerza una pasada nueva de PATH, WinGet, WSL y gestores de paquetes; su duración
depende de las sondas disponibles en el equipo y se registra en
`ipc.install_refresh`.

El resultado confirmado se conserva también entre arranques en
`install-actions-cache.json`. Al abrir la aplicación se usa como base inmediata
para que las herramientas ya conocidas no vuelvan a aparecer como «Comprobar»;
las comprobaciones de una herramienta concreta y **Repetir detección** actualizan
esa base cuando el sistema ha cambiado. El archivo solo contiene estados por
identificador de acción, nunca comandos ejecutables.

---

[← Catálogo WinGet](catalogo-winget.md) · [El primer arranque tras compilar puede tardar →](el-primer-arranque-tras-compilar-puede-tardar.md)
