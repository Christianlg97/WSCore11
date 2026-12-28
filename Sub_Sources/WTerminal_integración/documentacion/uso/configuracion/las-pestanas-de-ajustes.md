# WTerminal · Las pestañas de Ajustes

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Configuración](README.md)

## 13. Las pestañas de Ajustes

Las categorías van en una columna a la izquierda; la abierta enseña debajo sus
apartados. En una ventana estrecha pasan arriba, en una fila. Cada ajuste está
en el sitio de **lo que cambia**, no de cómo está hecho: todo lo que se ve, en
Personalización; lo que hace la aplicación por su cuenta, en Aplicación; lo que
toca el sistema, en Integración.

| Pestaña | Qué tiene |
|---|---|
| Personalización | Tema y colores; [temas instalables](temas-instalables.md) con su editor; letra y tamaño de la interfaz; qué botones y paneles se ven; el clic derecho y su menú; atajos de teclado |
| Terminal | Texto y cursor, órdenes y enlaces, sugerencias y colores al escribir, banner de inicio y alias |
| IA | Agentes y clave de API, chat lateral, historial, ayuda cuando falla una orden, permisos y guía |
| Entornos | Qué shell se abre, cuáles se ofrecen, cómo se detectan y la carpeta propia de descargas |
| Programas | Los ajustes propios de cmd, PowerShell, Git y los demás [programas](programas-cmd-powershell-y-git.md) |
| Aplicación | Idioma e inicio, carpetas y archivos, bajo consumo, privacidad y red, actualizaciones y avisos |
| Integración | PATH, integración con Windows, permisos de administrador, plugins y LTools |
| Perfiles | Perfiles portables, el automático y qué guarda cada uno |
| Información | Versión, actualización y créditos |

La lista vive en un solo sitio, `src/lib/settings-tabs.ts`: la usan el panel,
«Restablecer», los avisos apagados, los primeros pasos y las pruebas. Los ids
internos no se renombran (Aplicación es `behavior`, Integración es `system`),
porque los usan los enlaces (`settings-tab-<id>`). Una prueba comprueba que cada
apartado de «Restablecer» y cada aviso apuntan a la pestaña donde de verdad
está su control.

**Al cambiar de pestaña se vuelve arriba** (`changeSection` en
`SettingsPanel.svelte`), salvo cuando se llega desde la lista de Avisos a la
casilla de un aviso (`goToNotice`) o al pulsar un apartado, que bajan hasta él.
El recorrido de Ajustes (`settings-walkthrough`, suite `focused`) lo comprueba.

---

[← Avisos](avisos.md) · [Programas (cmd, PowerShell, Git y más) →](programas-cmd-powershell-y-git.md)
