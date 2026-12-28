# WTerminal · Qué agentes y qué se puede elegir

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Inteligencia artificial](../README.md) › [Chat con los agentes (`agentChat`)](README.md)

## 2. Qué agentes y qué se puede elegir

### 2.1 El desplegable, y los que no entran

En el desplegable salen arriba los instalados que admiten una pregunta suelta.
Al final, separadas bajo «Solo en su pestaña (se abre aparte)», las que algo
puede dejar entrar en el chat, con el motivo al pasar el ratón: un ajuste de
WTerminal (Amp con «Dejar editar», Grok con «Omitir permisos») o su propia
configuración (Continue sin `~/.continue/config.yaml`, `needs-config`). Elegir
una la abre en una pestaña y el chat sigue con el agente que tenía (14-11,
Romen: el renglón «En su pestaña:» de antes no se entendía). Las que nunca
contestan en el chat (aider, que edita archivos por su cuenta, o las que no
tienen modo de una pregunta) no se ofrecen ahí: se abren desde el selector de
entornos (15-11, Romen: «no vale de nada en la barra»). Tampoco se ofrece una
que no se pueda lanzar sin cmd (`needs-cmd`): antes salía y luego fallaba. El botón ↗ junto al desplegable abre el agente elegido
en una pestaña, para iniciar sesión o configurarlo. Para cada agente se recuerda
lo último que elegiste.

La lista sale de la detección de entornos. Si el chat se abre antes de que
acabe, dice «Buscando agentes…» y se rellena sola al llegar (14-11: antes se
quedaba vacía hasta cerrarlo y abrirlo).

### 2.2 Cómo se le pregunta a cada agente

| Agente | Cómo se le pregunta | Modelo | Intensidad |
|---|---|---|---|
| Claude Code | `claude -p` | `--model` (sugiere fable, opus y sonnet) | `--effort`: baja, media, alta, muy alta, máxima y Ultracode |
| Codex | `codex exec --skip-git-repo-check -s read-only -` | `-m` (de su catálogo) | `-c model_reasoning_effort=`: la que admita cada modelo, de baja a extrema |
| Gemini CLI | `gemini --skip-trust --approval-mode plan` | `-m` | no tiene |
| Qwen Code | `qwen --approval-mode plan` | `-m` | no tiene |
| GitHub Copilot CLI | `copilot --allow-all-tools --deny-tool shell --deny-tool write -p …` | `--model` | `--reasoning-effort` |
| Crush | `crush run --quiet` | `-m` (14-11: `crush run` ya lo tiene) | `--reasoning-effort` |
| llm, mods, AIChat | tal cual | `-m` | no tiene |
| ShellGPT | tal cual | `--model` | no tiene |
| Grok CLI | `grok -p …` (node directo, sin cmd), solo con «Omitir permisos» (apartado 9) | `-m` (sugiere grok-code-fast-1 y grok-4-latest) | no tiene |
| Continue CLI | `cn --silent --readonly -p …` (node directo, sin cmd) | `--model` | no tiene |
| opencode | `opencode run --agent plan …` (la pregunta detrás, con el `.exe` del paquete directamente, sin cmd) | `-m proveedor/modelo` | no tiene |
| Amp | `amp -x`, pregunta por la entrada estándar; solo con «Dejar editar» (apartado 9) | no tiene (`-m` es su modo de agente) | no tiene |
| Modelos de Ollama | `ollama run <modelo>` | es el de la pestaña | no tiene |

### 2.3 El modelo

- **Modelo:** se elige de una lista. La primera opción dice **el que usa el
  agente de verdad**, leído de su configuración (`agent_chat_models`):
  - Claude Code: `~/.claude/settings.json`;
  - Codex: `~/.codex/config.toml`;
  - Gemini y Qwen: `~/.gemini` y `~/.qwen`, `settings.json`;
  - Copilot: `~/.copilot/config.json`;
  - ShellGPT: `.sgptrc`;
  - mods y AIChat: su YAML;
  - llm: `llm models default`.

  Si no lo dice en ningún sitio, la opción es «El que decida <agente>» (su valor
  de fábrica o el de tu cuenta). Los demás modelos salen de lo que trae el
  propio agente instalado, así que la lista es la de esa versión (14-11, Romen:
  «solo Claude muestra la lista de modelos»):

  | Agente | De dónde sale la lista |
  |---|---|
  | Codex | su catálogo, `codex debug models`: los visibles, en su orden, y con la intensidad que admite cada uno (de `low` a `ultra`; el panel enseña solo esos) |
  | Gemini CLI, Qwen Code | los nombres de modelo de su paquete instalado (`gemini-3-pro-preview`, `qwen3.8-max`…), con un filtro estricto y del más nuevo al más viejo (`installed_models`, guardados por versión) |
  | llm, AIChat | `llm models list`, `aichat --list-models` |
  | Claude Code, Copilot | sus alias conocidos (`fable`, `opus`, `sonnet`; `auto`) |

  «Otro…» abre un campo para escribir uno exacto, y **solo sale donde la
  lista puede estar incompleta** (`custom_model_allowed`): Copilot, Crush, mods y
  ShellGPT, que no saben listar los suyos (`crush models` da los 1779 de todos
  los proveedores conocidos, tengas o no alguno), o cuando la lista sale vacía.
  Con Codex, Gemini, Qwen, llm, AIChat y Claude Code no hace falta (14-11, Romen:
  «¿por qué muestran Otro… y te pide escribirlo a mano?»); un modelo guardado
  que ya no está en su lista vuelve al de fábrica. Solo se aceptan letras,
  números y `. _ : / @ -`, también los leídos de un archivo o de un paquete,
  para que nada lo interprete un `.cmd`. Para listar nunca se le pregunta nada a
  la IA.

### 2.4 Intensidad, Ultracode y modo rápido

- **Intensidad:** «Por defecto» no manda nada. Si un agente no admite lo
  elegido, el chat lo dice; no lo ignora en silencio.
- **Ultracode** (Claude Code, `--effort ultracode`; 14-11, Romen: «claude
  tiene ultracode»): Claude Code reparte el trabajo en varios agentes. Tarda y
  gasta más, así que con él el plazo de la pregunta sube de 5 a 30 minutos
  (`answer_timeout`). Codex no lo tiene: su nivel más alto es `ultra`
  («Extrema»), y solo en los modelos que lo admiten.
- **Modo rápido** (casilla «Modo rápido · gasta más»): responde antes a cambio
  de gastar más de tu cuenta. Sale solo donde existe:

  | Agente | Cómo se pide | Cuándo sale |
  |---|---|---|
  | Claude Code | `--settings` con un archivo `{"fastMode": true}` (`wterminal-claude-fast.json` en la carpeta temporal: así ninguna comilla pasa por un `.cmd`) | siempre; en las cuentas que lo piden, gasta créditos de uso |
  | Codex | `-c service_tier=fast` | solo con los modelos que traen `service_tiers` en su catálogo («Fast», «2x speed, increased usage») |

### 2.5 Lo particular de cada agente

- **Fuera del chat, en su pestaña:**
  - Grok, mientras «Omitir permisos» no esté habilitado, y Amp, mientras no
    esté «Dejar editar» (apartado 9);
  - aider: la primera vez abre un asistente que pregunta (en el chat se
    quedaría colgado) y deja sus archivos de historial en la carpeta; su modo
    que solo contesta (`--chat-mode ask`) queda para más adelante.
- **Continue y opencode, dentro** (14-11, Romen: «faltan otras IA en el
  lateral»): antes no se podían dejar en solo lectura y solo aceptaban la
  pregunta como argumento. Ahora van con node directo (sin cmd) y en su modo
  de solo leer: Continue con `--readonly` (su modo plan), opencode con su
  agente `plan`.
- **Gemini, de vuelta (13-11):** con la pregunta por la entrada estándar
  funciona, como Qwen, que es el mismo código. Con una cuenta personal de Google
  contesta `UNSUPPORTED_CLIENT`; con `GEMINI_API_KEY` sí contesta, y el chat
  ofrece meterla (apartado 8).
- **Gemini confía en la carpeta de la pestaña** (`--skip-trust`, 14-11): en una
  carpeta que no conoce pasaba a «default» y, sin pantalla, se negaba («Gemini
  CLI is not running in a trusted directory»), aunque tuviera clave. Confiar
  solo vale para esa pregunta, y es lo mismo que hace Claude Code con `-p`:
  lee también la configuración propia de la carpeta (`.gemini`).

---

[← Varios chats a la vez](varios-chats-a-la-vez.md) · [Cómo pregunta →](como-pregunta.md)
