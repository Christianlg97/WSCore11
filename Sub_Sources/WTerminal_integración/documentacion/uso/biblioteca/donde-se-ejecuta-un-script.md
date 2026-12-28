# WTerminal · Dónde se ejecuta un script

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Biblioteca de scripts](README.md)

## 8. Dónde se ejecuta un script

Al ejecutar un script, la aplicación reutiliza una pestaña compatible o abre
una nueva (PowerShell para `.ps1`, cmd/PowerShell para `.cmd`, la shell
correspondiente para Bash, zsh o fish). Lo que se ejecuta con su propio programa
(`.py`, `.rs`, `.sql`, `.vbox`…) se queda en la pestaña actual. Las rutas se
traducen para Git Bash, WSL y los montajes Docker. Si falta el programa, WTerminal
ofrece instalarlo.

Los tipos con su propia orden tienen dos botones: **Ejecutar**, en la terminal, y
**↗**, que los abre con la aplicación del sistema (una base de datos con su visor,
un `.rs` con el editor). La web y los recursos multimedia solo se abren, con la
aplicación externa predeterminada y nunca dentro de la ventana de WTerminal.

**Admin** (en los argumentos, «⋯») pide permisos de administrador. En Windows, lo
que se ejecuta en una terminal va a una consola de administrador que empieza en la
carpeta del archivo y se queda abierta para ver el resultado; un programa o un
VBScript abre su propia ventana. En WSL y en Linux se usa `sudo`.

---

[← El filtro de tipos](el-filtro-de-tipos.md)
