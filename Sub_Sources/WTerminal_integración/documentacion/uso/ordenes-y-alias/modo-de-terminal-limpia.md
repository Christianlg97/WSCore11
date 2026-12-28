# WTerminal · Modo de terminal limpia

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Órdenes internas y alias](README.md)

## 5. Modo de terminal limpia

`terminalOnlyMode` oculta la barra superior, las pestañas, el explorador visible
y el marco nativo de la ventana. El área de xterm ocupa entonces todo el
espacio disponible, también cuando hay varias terminales divididas. Se activa o
desactiva con `Ctrl+Shift+M` de fábrica (el atajo se puede cambiar en Ajustes),
se guarda en `settings.json` y se reaplica al iniciar, guardar, recargar o
restablecer preferencias. Si una plataforma no permite cambiar sus
decoraciones en caliente, la terminal continúa funcionando y el estado queda
registrado en el log; no se oculta el acceso de recuperación.

La guía inferior del modo limpio muestra el atajo vigente y un botón `Ajustes`
que abre directamente Preferencias aunque la barra superior esté oculta. Se
puede desactivar desde `Ajustes → General → Guía visible en pantalla
limpia`; el atajo de recuperación sigue funcionando aunque la guía esté oculta.

Los parámetros de `:terminal` usan valores sencillos: colores `#rrggbb`,
booleanos `on/off`, cursor `block|underline|bar|beam|underline-thick`, peso
`light|normal|medium|semibold|bold` y densidad `compact|comfortable`. Los
valores numéricos se validan y acotan igual que en Ajustes; `settings.json`
sigue siendo la fuente persistente. `:terminal list` y `:help internos` son la
forma más rápida de consultar el estado sin abrir un panel.

---

[← Comandos internos de la aplicación (`:`)](comandos-internos-de-la-aplicacion.md) · [Qué va a la shell y qué no →](que-va-a-la-shell-y-que-no.md)
