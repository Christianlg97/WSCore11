# WTerminal · Lo que pueden tocar: los permisos

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Inteligencia artificial](../README.md) › [Chat con los agentes (`agentChat`)](README.md)

## 9. Lo que pueden tocar: los permisos

### 9.1 Los modos

El selector «Permisos» ofrece los modos de cada agente, como el menú de Claude
(14-11, Romen: «los permisos tmb»). Cada uno va con la opción que entiende su
CLI (`Mode` en `agent_chat.rs`):

| Modo | Qué hace | Claude Code | Codex | Gemini | Qwen | Copilot |
|---|---|---|---|---|---|---|
| Manual | lo que pida permiso se le niega (el chat no puede preguntarte): lee, no cambia nada | de serie con `-p` | `-s read-only` | — | — | `--deny-tool shell --deny-tool write` |
| Plan | solo lee y propone | `--permission-mode plan` | — | `--approval-mode plan` | `--approval-mode plan` | — |
| Aceptar ediciones | cambia archivos de la carpeta de la pestaña sin preguntarte | `--permission-mode acceptEdits` | `-s workspace-write` | `--approval-mode auto_edit` | `--approval-mode auto-edit` | `--deny-tool shell` |
| Auto | el propio agente decide qué es seguro y lo hace; lo arriesgado lo frena | `--permission-mode auto` | `--approve-for-me` | — | `--approval-mode auto` | — |
| Omitir permisos | hace todo sin preguntarte, también ejecutar órdenes y borrar archivos | `--dangerously-skip-permissions` | `--dangerously-bypass-approvals-and-sandbox` | `--approval-mode yolo` | `--approval-mode yolo` | sin denegar nada |

- El de fábrica de cada agente es el primero de su fila (Manual o Plan): **solo
  lee**.
- Crush (`crush run` no tiene `--yolo`) y los que solo contestan texto (llm,
  ShellGPT, mods, AIChat, Ollama) no tienen modos: el selector no sale.
- **Continue y opencode:** Plan (de fábrica: `--readonly` y `--agent plan`) y
  Omitir permisos (`--auto` en los dos).
- **Amp solo tiene «Aceptar ediciones»** (14-11): en `-x` edita archivos sin
  preguntar y deniega las órdenes que no tenga permitidas; no tiene modo de
  solo leer. Sin `agentChatCanEdit` no se lanza y sale en «Solo en su
  pestaña» con ese motivo.
- **Grok solo tiene «Omitir permisos»** (14-11): con `-p` aprueba él solo todas
  sus operaciones (`allOperations`: órdenes y cambios de archivos) y no puede
  quedarse en solo leer (`--max-tool-rounds 0` vale 400 en su código). Sin los
  dos ajustes no se lanza aunque no se elija nada, y sale en «Solo en su
  pestaña» con ese motivo. Contesta con un mensaje JSON por línea; el chat
  enseña su respuesta y, de sus herramientas, solo cuáles usó
  (`grok_answer_line`).
- En Copilot, denegar manda siempre, también sobre `--allow-all-tools`.
- Las órdenes que Codex ejecuta en su sandbox con «Aceptar ediciones» también
  pueden escribir en la carpeta.

### 9.2 Lo que piden los ajustes

| Ajuste | Apagado (de fábrica) | Encendido |
|---|---|---|
| `agentChatCanEdit`, «Dejar que los agentes del chat editen archivos» | solo Manual y Plan; los demás salen en gris con «actívalo en Ajustes» | también «Aceptar ediciones» (pasa a ser el de fábrica) y «Auto» |
| `agentChatAllowBypass`, «Dejar elegir «Omitir permisos» en el chat» | «Omitir permisos» en gris | se puede elegir a mano; pide también el de arriba |

- **Lo comprueba también el backend:** un modo que edita sin el ajuste da
  `mode-needs-edit`, y «Omitir permisos» sin los dos, `mode-needs-bypass`.
  Nunca se cambia por otro en silencio.
- «Omitir permisos» **nunca es el de fábrica**, con ningún ajuste; una prueba
  comprueba que `yolo`, `bypass` y `dangerously…` solo están en ese modo.
- La cabecera del chat enseña el modo cuando edita (en rojo si es «Omitir
  permisos»), y con «Omitir permisos» sale además un aviso debajo de los
  selectores.
- Si apagas un ajuste, el modo elegido que ya no vale vuelve al de fábrica.

---

[← Cuando un agente falla](cuando-un-agente-falla.md) · [La guía de WTerminal para los agentes (`agentChatGuide`, encendido) →](la-guia-de-wterminal-para-los-agentes-agentchatguide.md)
