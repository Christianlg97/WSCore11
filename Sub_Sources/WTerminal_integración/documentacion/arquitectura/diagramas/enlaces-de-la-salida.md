# WTerminal · Enlaces de la salida

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Enlaces de la salida

```mermaid
flowchart TD
  OUT["salida PTY en xterm"] --> WL["@xterm/addon-web-links<br/>TERMINAL_LINK_REGEX: http, https, file://"]
  OUT --> O8["hipervínculo OSC 8<br/>linkHandler = osc8LinkHandler"]
  PREF["terminalLinks (Ajustes → Terminal)"] --> SYNC["TerminalPane.svelte syncTerminalLinks<br/>carga o retira el addon y el manejador"]
  SYNC --> WL
  SYNC --> O8
  WL --> ACT["activateTerminalLink"]
  O8 --> ACT
  ACT -->|"sin Ctrl"| NOOP["clic normal de la terminal"]
  ACT -->|"Ctrl+clic"| CHK["terminal-links.ts checkTerminalLink<br/>esquema, longitud, ocultos, credenciales"]
  CHK -->|"rechazo"| NOTE["terminal-link-notice"]
  CHK --> CONF{"terminalLinksConfirm"}
  CONF -->|"sí"| DLG["terminal-link-dialog<br/>URL completa y host"]
  DLG -->|"Abrir"| IPC["api.openTerminalLink → terminal_open_link"]
  CONF -->|"no"| IPC
  IPC --> VAL["terminal/links.rs validate_link<br/>ALLOWED_SCHEMES, file local y existente"]
  VAL -->|"Web"| BR["opener: navegador"]
  VAL -->|"Directory"| DIR["platform::open_directory"]
  VAL -->|"File"| REV["reveal_item_in_dir: nunca ejecuta"]
  VAL -->|"LTERMINAL_E2E_TESTING"| REC["record_e2e_open → LTERMINAL_E2E_OPENED_LINKS"]
```


---

[← Imágenes Sixel y símbolos](imagenes-sixel-y-simbolos.md) · [Almacenamiento y cachés →](almacenamiento-y-caches.md)
