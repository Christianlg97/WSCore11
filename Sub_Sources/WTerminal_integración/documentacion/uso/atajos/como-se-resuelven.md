# WTerminal · Cómo se resuelven

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Atajos de teclado](README.md)

## 1. Cómo se resuelven

Los atajos se resuelven en una única captura global, antes de que el textarea
oculto de xterm reciba la tecla. Hay treinta y siete acciones configurables en
Ajustes (`Ajustes › Personalización › Atajos de teclado`); `:keys` las lista en la terminal con su tecla
actual y `:set <atajo> <tecla>` cambia una sin abrir Ajustes. Las acciones sin valor
se muestran como disponibles pero no secuestran ninguna tecla. Los valores se
guardan normalizados y se comparan por `KeyboardEvent.code` cuando la tecla
tiene una representación física ambigua.

Normalizados quiere decir con los modificadores en orden y en minúsculas
(`ctrl+shift+p`): así salen de `settings_get`, también los de fábrica.
`default_settings.toml` los escribe como se leen («Ctrl+Shift+P») y
`default_preferences` los normaliza al cargarlo. Antes los de fábrica salían
con mayúsculas y los guardados sin ellas, así que guardar cualquier ajuste
«cambiaba» todos los atajos sin tocarlos. Se veía en la suite `nuevas` de la
build 91 y lo comprueba la prueba `guardar_sin_tocar_nada_no_cambia_ninguna_preferencia`.
En pantalla (Ajustes, paleta, menú de la terminal y guía del modo terminal
limpia) se muestran con `formatShortcut`: «Ctrl+Shift+P».

---

[Cambiar o quitar un atajo →](cambiar-o-quitar-un-atajo.md)
