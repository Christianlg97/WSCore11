# WTerminal · La guía de los agentes

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## La guía de los agentes

De dónde sale lo que WTerminal les cuenta a las IA, y por dónde les llega.

```mermaid
flowchart TD
    Escrito["agent_guide.rs: principios, chat, tareas,<br/>límites, control e integración"] --> Guia["agent_guide.rs guide(tema)"]
    Ayuda["aliases.rs build_help_topic_text<br/>la ayuda interna"] --> Guia
    Ajustes["default_settings.toml: cada ajuste<br/>y cada atajo, con su comentario"] --> Guia
    Guia --> Lang{"¿idioma del usuario?"}
    Lang -->|"español"| Es["guía en español"]
    Lang -->|"otro"| En["guía en inglés<br/>(grupos de programas por su clave group.*)"]
    Es --> Cli
    En --> Cli["wterminal --agent-guide tema<br/>lib.rs, sin abrir ventana"]
    Escrito --> On{"agentChatGuide"}
    On -->|"apagado"| None["las IA no reciben nada de WTerminal"]
    On -->|"encendido"| Resumen["chat_preamble: oculto delante de cada pregunta,<br/>en el idioma del usuario"]
    On -->|"encendido"| Pestana["tab_preamble y tab_args: al abrir la pestaña de una IA<br/>Claude --append-system-prompt · Codex -c · Gemini y Qwen -i"]
    Resumen --> Chat["Chat lateral"]
    Pestana --> Tab["Pestaña de la IA"]
    Chat -. "con agentControl" .-> Ctl["wterminal --ctl ORDEN<br/>agent_control.rs run_cli y classify"]
    Tab -. "con agentControl" .-> Ctl
    Ctl --> Cambia{"¿cambia algo?"}
    Cambia -->|"no (buscar, :panes)"| Hace["se hace y se contesta"]
    Cambia -->|"sí (acción, :set)"| Pide["pide permiso al usuario;<br/>sin respuesta a tiempo, no se hace"]
```


---

[← Integración con Windows: pestañas desde fuera](integracion-con-windows-pestanas-desde-fuera.md)
