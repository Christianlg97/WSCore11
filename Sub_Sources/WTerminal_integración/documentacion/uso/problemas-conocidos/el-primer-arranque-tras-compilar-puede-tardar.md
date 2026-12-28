# WTerminal · El primer arranque tras compilar puede tardar

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Problemas conocidos](README.md)

## 7. El primer arranque tras compilar puede tardar

El antivirus inspecciona un
ejecutable recién creado. Si el primer prompt tarda varios segundos con la
interfaz ya visible, hay que revisar el log de rendimiento y distinguir la
inicialización de la shell de la creación de la PTY. `PTY creado` registra el
PID y la duración de esa creación; si el proceso tarda más de 30 segundos, el
log marca el límite alcanzado y la pestaña muestra el error de arranque.

---

[← El panel de dependencias abre con el catálogo estructural sin esperar a las sondas](el-panel-de-dependencias-abre-con-el-catalogo.md) · [Wine puede ejecutar el frontend y aun así mostrar una ventana negra →](wine-puede-ejecutar-el-frontend-y-aun-asi-mostrar-una.md)
