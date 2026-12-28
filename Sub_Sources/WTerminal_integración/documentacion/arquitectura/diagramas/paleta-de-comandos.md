# WTerminal · Paleta de comandos

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Paleta de comandos

```mermaid
flowchart TD
  KEY["Ctrl+Shift+P (shortcutCommandPalette)"] --> SC["App.svelte onShortcut<br/>paletteOpen = !paletteOpen"]
  SC --> CP["CommandPalette.svelte<br/>combobox + listbox, aria-activedescendant"]
  ST["app: preferencias, entornos, temas, fuentes, idiomas"] --> REG["command-palette.ts buildPaletteEntries"]
  LT["api.listLToolsActions (caché 60 s)"] --> PIN["ltools-selection.ts pinnedLToolsActions<br/>misma selección que la Biblioteca"]
  PIN --> REG
  REG --> FIL["paletteResults + filterPaletteEntries<br/>sin tildes, comando : y subsecuencia"]
  FIL --> CP
  CP -->|"Intro"| RUN["App.svelte runPaletteEntry"]
  RUN -->|"panel, pestaña, división, explorador"| ACT["runAppAction<br/>el mismo manejador que los atajos"]
  RUN -->|"entorno, REPL, tema, fuente, idioma"| SAME["switchEnvironment, createTab,<br/>themePreferencePatch, savePreferences"]
  RUN -->|"comando :"| PARSE["api.parseInternalCommand<br/>(internal_command_parse en Rust)"]
  PARSE --> SUB["submitToActiveTerminal"]
  ACT -->|"Limpiar"| SUB
  SUB --> CTRL["terminalRegistry getTerminalControls<br/>submitLine"]
  CTRL -->|"prompt vacío"| INPUT["TerminalPane submitLineFromApp<br/>term.input: la misma ruta que el teclado"]
  CTRL -->|"no lista, ocupada o con texto"| REJ["motivo en la paleta, nada escrito"]
  INPUT --> INT["interceptor de : → runInternal + writeInternal<br/>o alias clear de la shell"]
  INT --> CON["el eco y el prompt los pinta ConPTY"]
  RUN -->|"acción fijada"| LRUN["api.runLToolsAction<br/>confirmación si modifica el sistema"]
```


---

[← Almacenamiento y cachés](almacenamiento-y-caches.md) · [Actualizador →](actualizador.md)
