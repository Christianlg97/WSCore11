# WTerminal · Imágenes Sixel y símbolos

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Imágenes Sixel y símbolos

```mermaid
flowchart TD
  APP["fastfetch, chafa, img2sixel"] --> Kind{"¿qué secuencia?"}
  Kind -->|"DCS Sixel"| CON["ConPTY (conpty.dll propio)<br/>pasa la secuencia sin tocarla"]
  Kind -->|"OSC 1337 (iTerm2)"| CON
  CON --> X["xterm.js + @xterm/addon-image"]
  X --> Six{"¿Sixel?"}
  Six -->|"sí"| AL["src/lib/sixel-conpty.ts alignSixelWithConpty"]
  AL --> AS["sixelPixelAspect + conptySixelBox<br/>caja VT340 de 10x20 por celda"]
  AS --> EC["el eco siguiente queda en la fila<br/>donde ConPTY cree que está el cursor"]
  Six -->|"iTerm2"| PI["se pinta en su sitio"]
  U["@xterm/addon-unicode11"] --> W["anchos de emoji y CJK iguales a ConPTY:<br/>editar una línea no descoloca el cursor"]
  FN["preferences.rs SYMBOL_FALLBACKS"] --> Has{"¿la fuente elegida tiene el símbolo?"}
  Has -->|"sí"| Own["se usa el suyo"]
  Has -->|"no"| SY["'WTerminal Symbols' (Nerd Font incluida),<br/>luego emoji del sistema y monospace"]
```


---

[← Sugerencias, colores y temas](sugerencias-colores-y-temas.md) · [Enlaces de la salida →](enlaces-de-la-salida.md)
