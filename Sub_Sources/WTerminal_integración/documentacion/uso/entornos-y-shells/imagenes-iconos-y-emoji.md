# WTerminal · Imágenes, iconos y emoji

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entornos y shells](README.md)

## 7. Imágenes, iconos y emoji

La terminal pinta imágenes **Sixel** en línea
(el logo de `fastfetch --logo-type sixel`, `chafa -f sixel`, `img2sixel`…). En
Windows, ConPTY las mide como un VT340 (celda virtual de 10×20 píxeles); cada
imagen se encaja, sin deformarse, en las filas que ha contado ConPTY para que
el texto siguiente no salga desplazado (`src/lib/sixel-conpty.ts`). Las
imágenes iTerm2 no se pintan: ConPTY no las interpreta y desalinearían la
pantalla. Los iconos de Nerd Font que usan fastfetch, starship, oh-my-posh o
eza se ven con cualquier fuente: la app trae la fuente de símbolos de Nerd
Fonts como respaldo y prueba antes la variante Nerd Font de la fuente elegida
si está instalada (también hay «Meslo (Nerd Font)», la de powerlevel10k). Los
emoji usan la fuente de color del sistema y los anchos de Unicode 11, los
mismos que ConPTY, para que una línea con emoji o caracteres CJK se edite sin
descolocarse.

---

[← Kotlin](kotlin.md) · [Un REPL no es una shell →](un-repl-no-es-una-shell.md)
