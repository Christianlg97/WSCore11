# WTerminal · Clave de API cuando falta (`aiKeyOffer`, solo Windows)

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Inteligencia artificial](README.md)

## Clave de API cuando falta (`aiKeyOffer`, solo Windows)

Si una IA acaba al abrirse pidiendo su clave (Grok: «API key required.
Set GROK_API_KEY…»), la pestaña ofrece «Introducir la clave…». Da igual lo que
tarde en decirlo: la pestaña de una IA que acaba con error no se cierra sola.

- **Dónde se guarda:** cifrada con DPAPI para tu usuario de Windows, en
  `ai-keys.json` junto a los ajustes (`environments/ai_keys.rs`). Ni la app ni
  los registros la guardan en claro.
- **A quién llega:** solo a esa IA, como variable de entorno al abrirla, y solo
  si esa variable no está ya puesta:

  | IA | Variable |
  |---|---|
  | Grok | `GROK_API_KEY` |
  | Codex, mods, ShellGPT, llm, aider | `OPENAI_API_KEY` |
  | Gemini | `GEMINI_API_KEY` |
  | Claude Code | `ANTHROPIC_API_KEY` |

- **Borrarla:** en Ajustes, bajo la opción, sale la lista de claves guardadas
  con su botón «Borrar».

---

[Chat con los agentes (`agentChat`) →](chat-con-los-agentes-agentchat/README.md)
