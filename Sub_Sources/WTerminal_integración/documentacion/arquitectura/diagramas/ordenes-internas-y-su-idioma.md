# WTerminal · Órdenes internas y su idioma

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Órdenes internas y su idioma

Una línea que empieza por `:` puede llegar tecleada, desde la paleta o desde
una IA con `--ctl`; las tres pasan por el mismo parser de Rust, y la
respuesta sale en el idioma de la interfaz.

```mermaid
flowchart TD
    Tecla["Tecleada en la pestaña<br/>TerminalPane.svelte runInternal"] --> Parser
    Paleta["Paleta de comandos<br/>App.svelte runPaletteEntry"] --> Parser
    IA["Una IA: wterminal --ctl ORDEN<br/>agent_control.rs classify"] --> Parser
    Parser{"internal_commands.rs parse<br/>¿empieza por : y es una orden conocida?"}
    Parser -- sí --> Accion{{"acción"}}
    Parser -- no ---> Shell["Va a la shell tal cual<br/>cmd, PowerShell, bash o el REPL"]
    Accion -- "theme, font, language, terminal, set, uiScale" --> Guardar["app.savePreferences<br/>misma validación que Ajustes"]
    Accion -- "help, alias" --> Ayuda["ayuda en la shell, generada por<br/>aliases.rs build_help_topic_text con el Translator del idioma"]
    Accion -- keys --> Atajos["listShortcuts<br/>SHORTCUT_DEFINITIONS y la tecla actual de cada uno"]
    Accion -- "panel, chat, panes" --> Paneles["paneles y rejilla"]
    Guardar --> Respuesta["writeInternal con app.t o translated<br/>en el idioma de la interfaz"]
    Atajos --> Respuesta
    Paneles --> Respuesta
    Respuesta -.-> Control["scripts/verify-i18n.mjs<br/>falla si una respuesta lleva texto fuera del catálogo"]
```


---

[← E2E](e2e.md) · [Ajustes: guardado automático y aviso del perfil →](ajustes-guardado-automatico-y-aviso-del-perfil.md)
