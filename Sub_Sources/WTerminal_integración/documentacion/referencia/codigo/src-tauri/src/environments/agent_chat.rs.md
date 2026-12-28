# `src-tauri/src/environments/agent_chat.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/environments/agent_chat.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Backend del chat lateral con los agentes. **Sesiones propias (24-11):** `with_native_session` añade a Claude Code `--session-id`/`--resume` y pasa Codex a `exec resume <id> -` (con `-c sandbox_mode`, porque ahí no hay `-s`); el id solo vale si es un UUID (`valid_session_id`), la sesión que abre Codex se lee de su cabecera (`reported_session`, en `agent-chat-status`) y una sesión perdida acaba en `session-missing` (`session_missing`) para que el panel repita con la conversación entera. **`agent_chat_agents`:** los agentes instalados con modo de una pregunta (`ONE_SHOT`): `claude -p`, `codex exec -`, `gemini`, `qwen`, `copilot -p` (lanzado con node, sin cmd), `crush run`, `llm`, `sgpt`, `mods`, `aichat` y `ollama run <modelo>`, con la opción de modelo de cada uno, sus modelos sugeridos, sus niveles de intensidad, sus modos de permisos (`Mode`) y si tiene modo rápido (`Fast`). Los demás salen con su motivo (`unavailable_reason`): Amp no tiene modo de una pregunta y aider edita archivos. **`one_shot_args_with`:** añade el modelo (`valid_model`: letras, números y `. _ : / @ -`, hasta 80), la intensidad (Claude `--effort`, también `ultracode`; Codex `-c model_reasoning_effort=`), el modo (el de fábrica solo lee; los que editan piden `agentChatCanEdit` y «Omitir permisos», además `agentChatAllowBypass`, con `Allowed`) y el modo rápido (Claude `--settings` con un archivo, Codex `-c service_tier=fast`); lo que ese agente no admite o no está permitido se rechaza, no se ignora. **`agent_chat_models`:** el modelo de fábrica de su configuración y la lista de cada agente (el catálogo de Codex con su intensidad y su «Fast» por modelo, los nombres del paquete de Gemini y Qwen…), sin preguntar nada a la IA. **`agent_chat_read_attachment`:** lee un adjunto de texto (como mucho 5 MB; se mandan los primeros 100 KB, cortados sin partir un carácter; uno binario se rechaza). **`agent_chat_ask`:** abre la CLI una vez, en la carpeta de la pestaña activa, con su clave de `ai_keys` si la hay; la pregunta va por la **entrada estándar** y nunca como argumento (ni cmd ni un `.cmd` la interpretan). Emite `agent-chat-data`/`agent-chat-done`, corta a los 5 min (30 con Ultracode, `answer_timeout`), y el log apunta el agente, el largo, el modelo, la intensidad, el modo y el modo rápido, no el texto. **`agent_chat_cancel`:** mata el árbol (`taskkill /T`). Se apaga con `agentChat`.

**Lo que dice el propio archivo:**

> Chat lateral con los agentes de IA (12-11, idea de Romen): preguntar a una
> IA del equipo desde una barra al lado de la terminal, sin entrar en su CLI.
>
> Cada pregunta abre la CLI del agente UNA vez en su modo no interactivo
> (`claude -p`, `codex exec -`, `ollama run <modelo>`…):
>
> - **La pregunta va por la entrada estándar,** nunca como argumento. Así
>   ninguna shell ni ningún `.cmd` la interpreta, aunque lleve `&`, `|`,
>   `%` o saltos de línea.
> - **La respuesta llega por la salida estándar,** a trozos, con los eventos
>   `agent-chat-data` y `agent-chat-done`; mientras tanto, `agent-chat-status`
>   avisa de cada reintento por saturación y del modelo, si la CLI lo dice.
> - **Lo que nunca hace:** ejecutar nada en la terminal. El panel solo ofrece
>   «Insertar en la terminal» (sin Intro) o «Copiar».
> - **El log** apunta el agente y el largo de la pregunta, no su texto.
>
> Las IA que solo trabajan en su pantalla interactiva (Amp…) o que editan
> archivos sin preguntar (aider) no se ofrecen.
>
> 13-11 (Romen: «esto es muy cutre, desarróllalo más»):
>
> - **Modelo e intensidad** por agente, con la opción que entiende cada CLI
>   (`--model`/`--effort` en Claude Code, `-m` y
>   `-c model_reasoning_effort=…` en Codex, `-m` en las demás). Lo elegido
>   se valida: solo letras, números y `. _ : / @ -`, porque las CLI de npm en
>   Windows pasan por un `.cmd`.
> - **Adjuntos de texto** (`agent_chat_read_attachment`): el archivo que el
>   usuario elige se lee aquí, con tope, y su texto va dentro de la pregunta.
> - **Gemini CLI** salió y volvió el mismo día: su `UNSUPPORTED_CLIENT` era
>   de la cuenta, y con `GEMINI_API_KEY` contesta.
>
> 14-11 (Romen, con el menú de Claude: «claude tiene ultracode… los permisos
> tmb»):
>
> - **Modos de permisos** por agente ([`Mode`]): Manual, Plan, Aceptar
>   ediciones, Auto y Omitir permisos, con la opción de cada CLI. Lo que
>   edita pide `agentChatCanEdit`; omitir permisos, además
>   `agentChatAllowBypass`. El de fábrica siempre solo lee.
> - **Ultracode** (`--effort ultracode`, Claude Code), con 30 minutos de
>   plazo, y **modo rápido** ([`Fast`]: Claude Code y Codex).

*Rust · 3328 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `agent_chat_agents` | `—` | `agentChatAgents` | [`src/components/AgentChat.svelte`](../../../src/components/AgentChat.svelte.md), [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md) | `agentChat:agents`: las IA instaladas; `chat` dice si se les puede preguntar desde el panel y, si no, `unavailable` por qué. |
| `agent_chat_ask` | `env_id: String, prompt: String, tab_id: Option<String>, options: Option<AskOptions>` | `agentChatAsk` | [`src/components/AgentChat.svelte`](../../../src/components/AgentChat.svelte.md) | `agentChat:ask`: lanza la pregunta y devuelve su id. La respuesta llega con los eventos `agent-chat-data` y `agent-chat-done`. |
| `agent_chat_cancel` | `request_id: u64` | `agentChatCancel` | [`src/components/AgentChat.svelte`](../../../src/components/AgentChat.svelte.md) | `agentChat:cancel`: corta una pregunta en curso. |
| `agent_chat_failure_help` | `env_id: String, output: String` | `agentChatFailureHelp` | [`src/components/AgentChat.svelte`](../../../src/components/AgentChat.svelte.md) | `agentChat:failureHelp`: qué ofrecer tras un fallo (ver [`classify_failure`]). |
| `agent_chat_models` | `env_id: String` | `agentChatModels` | [`src/components/AgentChat.svelte`](../../../src/components/AgentChat.svelte.md) | `agentChat:models`: el modelo de fábrica de un agente y los que se pueden elegir. Lee su configuración y, si sabe listarlos, se los pide; nunca le pregunta nada a la IA. |
| `agent_chat_read_attachment` | `path: String` | `agentChatReadAttachment` | [`src/components/AgentChat.svelte`](../../../src/components/AgentChat.svelte.md) | `agentChat:readAttachment`: el texto de un archivo para adjuntarlo. |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `mode_edits` | función | Los modos que cambian archivos: solo con `agentChatCanEdit`. «Omitir permisos» pide además `agentChatAllowBypass`. |
| `Choice` | estructura | Lo elegido en el panel para una pregunta. |
| `Allowed` | estructura | Lo que dejan los ajustes: editar (`agentChatCanEdit`) y omitir permisos (`agentChatAllowBypass`). |
| `valid_model` | función | Un nombre de modelo que se puede pasar como argumento sin que ningún `.cmd` lo interprete: letras, números y `. _ : / @ -`, hasta 80. |
| `validate_prompt` | función | — |
| `ChatAgent` | estructura | — |
| `ChatAttachment` | estructura | Un adjunto leído (`agent_chat_read_attachment`). |
| `AskOptions` | estructura | Lo elegido en el panel para una pregunta (`agentChat:ask`): todo opcional. |
| `NativeSession` | estructura | La sesión propia de Claude Code o Codex para una pregunta (24-11). `resume`: retomarla (la pregunta lleva solo lo nuevo); si no, empezar una (Claude Code la abre con ese `id`; Codex elige el suyo y lo dice en su cabecera, `session id: …`, que llega en `agent-chat-status`). |
| `read_attachment` | función | Lee un adjunto para la pregunta: solo texto, con tope. Lo que no es texto (un NUL en los primeros 8 KB) o es demasiado grande se rechaza con un motivo que el panel traduce. El archivo lo elige el usuario en el diálogo. |
| `ChatModels` | estructura | Lo que el panel ofrece para elegir modelo. |
| `FailureHelp` | estructura | Lo que el chat puede ofrecer tras un fallo. Puede haber más de una cosa: Claude Code sin sesión dice «Invalid API key · Please run /login». |
| `classify_failure` | función | Qué ofrecer tras un fallo de `env_id` con esta salida. Pura: se prueba con los mensajes reales. |

## Eventos

- `agent-chat-data`
- `agent-chat-done`
- `agent-chat-status`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`agentChat`, `agentChatAllowBypass`, `agentChatCanEdit`, `agentChatGuide`, `agentChatNativeSessions`, `aiKeyOffer`

## Relaciones

**Usa:** [`src-tauri/src/app/agent_control.rs`](../app/agent_control.rs.md), [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/environments/agent_guide.rs`](agent_guide.rs.md), [`src-tauri/src/environments/ai_keys.rs`](ai_keys.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/terminal/current_dir.rs`](../terminal/current_dir.rs.md), [`src-tauri/src/terminal/stream.rs`](../terminal/stream.rs.md)

## Lo que garantizan sus pruebas

29 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Solo se ofrecen las ia con modo de una pregunta
- La pregunta nunca pasa por cmd
- Continue sin config no se ofrece
- Tres reintentos por saturacion cortan la pregunta
- El modelo que dice la cli se avisa una vez
- La sesion que abre codex se avisa una vez
- Solo un uuid vale como sesion
- La sesion propia cambia los argumentos
- La sesion perdida se reconoce
- El cmd de npm que lanza un exe se salta cmd
- Una pregunta vacia o enorme no se manda
- Todas las ia del chat estan en el catalogo
- El modelo y la intensidad van con la opcion de cada cli
- Editar la carpeta solo con el ajuste encendido
- Los modos de permisos van con su opcion y sus ajustes
- Ultracode y el modo rapido van con su opcion
- El catalogo de codex da sus modelos visibles y su intensidad
- Los modelos de gemini y qwen salen de su paquete
- El modelo de fabrica sale de la configuracion de cada agente
- Cada fallo real ofrece lo que lo arregla
- Shellgpt sin clave no se lanza para quedarse colgado
- La respuesta acaba al salir la cli aunque la salida siga abierta
- Una cli que deja un hijo con la salida no deja la respuesta abierta
- Grok solo con omitir permisos y su json se lee como texto
- Continue opencode y amp con sus modos
- Escribir el modelo a mano solo si la lista no es completa
- Lo que no vale para ese agente se rechaza y no se ignora
- Cada agente dice que se le puede elegir
- Un adjunto de texto se lee y lo demas se rechaza
