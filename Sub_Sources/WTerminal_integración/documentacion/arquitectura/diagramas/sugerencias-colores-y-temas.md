# WTerminal · Sugerencias, colores y temas

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Sugerencias, colores y temas

Los dos salen de las preferencias ya saneadas: las sugerencias las pone cada
shell al arrancar, y los colores los pone la interfaz.

### Las sugerencias de cada shell

```mermaid
flowchart TD
  P["config/preferences.rs sanitize_preferences"] --> S["shell_assist.rs AssistStyle::from_preferences"]
  S --> On{"¿shellAssist de esa shell encendido?<br/>(shellAssistCmd, Powershell, Bash, Zsh)"}
  On -->|"no"| Off["la shell arranca sin sugerencias de WTerminal"]
  On -->|"sí"| Tool{"¿está la herramienta?<br/>Clink · PSReadLine · ble.sh · plugins de zsh"}
  Tool -->|"sí"| I["init_lines por shell"]
  Tool --->|"no"| Offer["aviso: Entorno y dependencias<br/>ofrece instalarla"]
  I --> CMD["cmd: clink_default_settings +<br/>ensure_clink_profile_with + call clink inject"]
  I --> PS["PowerShell: psreadline_style_lines<br/>Set-PSReadLineOption -Colors"]
  I --> BA["bash: ble.sh + blesh_style_commands<br/>ble-face y bleopt"]
  I --> ZS["zsh: ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE +<br/>zsh_highlight_styles"]
  CMD --> F["session_files.rs write_session_files<br/>InitOptions.assist_lines"]
  PS --> F
  BA --> F
  ZS --> F
```

### Los colores, el tema y la fuente

```mermaid
flowchart TD
  E["ThemeEditor.svelte: colores, paletas ANSI<br/>y temas propios (borrador)"] --> P
  P["config/preferences.rs sanitize_preferences"] --> T{"themeRecolorAll"}
  T -->|"no (de fábrica)"| Acc["preferences.rs effective_palette:<br/>base neutra NEUTRAL_THEME_ID + acento del tema"]
  T -->|"sí"| Full["la paleta entera del tema<br/>(o del tema propio custom-…)"]
  Acc --> TS["src/lib/theme.ts effectivePalette<br/>themePreferencePatch"]
  Full --> TS
  TS --> AT["applyTheme: variables CSS"]
  TS --> TT["terminalTheme: xterm + 16 colores ANSI<br/>(los de xterm si terminalAnsiColors está vacío)"]
  TS --> TF["terminalFont: fuente propia + familia + símbolos"]
```

### Un tema instalable

Va por encima de lo anterior y no cambia ningún color guardado
([cómo se escribe uno](../../uso/configuracion/temas-instalables.md)).

```mermaid
flowchart TD
  F["archivo .wterminal-theme<br/>(instalado o guardado por el editor)"] --> V{"config/skins.rs parse: ¿campos, colores, estilos,<br/>barras, menús, piezas y CSS válidos?"}
  V -->|"no"| Err["se rechaza y dice qué campo es"]
  V -->|"sí"| St["themes/&lt;id&gt;.wterminal-theme"]
  St --> Try["appState trySkin: a prueba 20 s<br/>(Ajustes, paleta o :skin)"]
  Try --> Lay["layout: los cuatro lados,<br/>atributos de main y reglas de app.css"]
  Try --> Bars["bars y menus: arrangeBar ordena cada barra<br/>(BarItems.svelte, BarMenu.svelte)"]
  Try --> Menus["los menús del botón derecho:<br/>menuGroups (MenuItems.svelte)"]
  Try --> Sh["shells: shellPreferences, los colores<br/>de cada clase de terminal (paintedFor)"]
  Try --> Css["parts (partsCss) y después css:<br/>skinSheet lo acota fuera de data-protected"]
  Try --> Keep{"¿«Conservar»?"}
  Keep -->|"sí"| Save["se guarda skinId"]
  Keep -->|"no, o se acaba el tiempo"| Back["vuelve lo de antes"]
```

### Qué colores se ven con un tema instalable

Los estilos siguen las mismas dos casillas que los temas de color. El banner
hace el mismo camino en Rust (`skins.rs banner_accent`).

```mermaid
flowchart TD
  S{"skinStyle"} -->|"vacío: Original"| O["los colores del tema"]
  S -->|"user: Tus colores"| U["tu tema de color,<br/>con effectivePalette"]
  S -->|"un estilo"| R{"themeRecolorAll"}
  R -->|"no"| A["base neutra + acento del estilo"]
  R -->|"sí"| T["todos los colores del estilo,<br/>sobre los del tema"]
  O --> H{"themeHighContrast"}
  U --> H
  A --> H
  T --> H
  H -->|"sí"| C["highContrastPreferences"]
  H -->|"no"| P["applyTheme y terminalTheme"]
  C --> P
  P --> Z["cada pieza que nombra un color<br/>usa su variable CSS (partColors)"]
```

### El editor de temas

```mermaid
flowchart TD
  H["ThemeEditor.svelte «Crea tu tema»:<br/>SkinViews.svelte y la vista previa"] -->|"pulsar una parte o una pieza"| D
  N["Ajustes › Personalización: Crear un tema,<br/>Copiar y editar o Editar"] --> D["app.skinDraft (skinDraft):<br/>vive aunque se cierre Ajustes"]
  D --> E["SkinEditor.svelte: opciones de la pieza<br/>(partKeys: solo las que hacen algo)"]
  B["SkinViews.svelte: SKIN_VIEWS,<br/>las partes de la terminal"] -->|"elegir una parte"| V
  D --> V["SkinPreview.svelte: esa parte en pequeño,<br/>con el mismo partsCss y skinSheet"]
  V -->|"pulsar"| E
  V -->|"arrastrar: moveItem, sin salir de su barra"| D
  E -->|"setPart, moveItem, stepItem, putInMenu"| D
  E -->|"shells: colores de cmd, PowerShell, bash o REPL"| D
  D -->|"Verlo en la ventana"| W["showSkinDraft, con barra para quitarlo"]
  D -->|"Guardar"| R{"skins_save: config/skins.rs parse"}
  R -->|"no vale"| M["dice el campo y no guarda"]
  R -->|"vale"| L["themes/&lt;id&gt;.wterminal-theme y la lista"]
```


---

[← Entorno y dependencias, con sus sondas](entorno-y-dependencias-con-sus-sondas.md) · [Imágenes Sixel y símbolos →](imagenes-sixel-y-simbolos.md)
