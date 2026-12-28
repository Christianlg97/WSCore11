# WTerminal · Aspecto de las sugerencias

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entorno y dependencias](../README.md) › [Sugerencias y colores en la línea de órdenes](README.md)

## 5.3 Aspecto de las sugerencias

Bajo los interruptores: color del texto
sugerido, cursiva, colorear o no órdenes y argumentos, colores de órdenes, de
opciones y argumentos y de una orden que no existe, y predicciones en lista
(solo PowerShell, PSReadLine 2.2+; activadas de fábrica: sin esa versión no
hacen nada y con ella se ven solas). Cada color sin marcar deja el de la
herramienta. `terminal::shell_assist::AssistStyle` lo traduce a cada una: los
`color.*` del perfil de Clink, `Set-PSReadLineOption -Colors` (una clave por
llamada, porque PSReadLine 2.0 de Windows PowerShell 5.1 no conoce las de
predicción), `ble-face`/`bleopt` de ble.sh, `ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE` y
`ZSH_HIGHLIGHT_STYLES`. Sin coloreado, zsh-syntax-highlighting no se carga y en
las demás los tokens usan el color normal. Se aplica a las pestañas nuevas.

---

[← El `PSModulePath` de Windows PowerShell 5.1](el-psmodulepath-de-windows-powershell-5-1.md) · [Un interruptor por shell, e instalar lo que falta →](un-interruptor-por-shell-e-instalar-lo-que-falta.md)
