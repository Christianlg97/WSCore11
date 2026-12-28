# WTerminal · `environments` (21)

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Arquitectura](../../README.md) › [Contrato IPC](../README.md) › [Referencia de los comandos IPC](README.md)

## `environments` (21)

| Comando | Archivo | Parámetros | Devuelve | En `api.ts` | Qué hace |
|---|---|---|---|---|---|
| `ai_key_offer` | `environments/ai_keys.rs` | `env_id: String`<br>`output: String` | `Option<AiKeyOffer>` | `aiKeyOffer` | La pestaña de una IA acabó con un código distinto de 0: si lo último que dijo pide su clave y esta IA se usa con una, se ofrece meterla. |
| `ai_key_save` | `environments/ai_keys.rs` | `env_id: String`<br>`key: String` | `AiKeySaveResult` | `aiKeySave` | Guarda la clave de API de una IA cifrada con DPAPI (Windows). |
| `ai_key_clear` | `environments/ai_keys.rs` | `env_id: String` | `bool` | `aiKeyClear` | Borra la clave guardada de esa IA. |
| `ai_key_list` | `environments/ai_keys.rs` | — | `Vec<AiKeyStored>` | `aiKeyList` | para Ajustes, qué claves hay guardadas (sin descifrarlas). |
| `wsl_virtualization_check` | `environments/wsl.rs` | `distro: String` | `Option<WslVirtualizationNotice>` | `wslVirtualizationCheck` | Al abrir una pestaña de WSL, con el ajuste `checkWslVirtualization` encendido (21-12): si algo impide virtualizar (la plataforma de máquina virtual activada sin virtualización por hardware, o una distro WSL2 sin la plataforma), devuelve el motivo, la distro y su versión de WSL. Lee `wsl --list --verbose` y la sonda de `virtualization::detect`; fuera de Windows, `None`. |
| `agent_chat_agents` | `environments/agent_chat.rs` | — | `Vec<ChatAgent>` | `agentChatAgents` | las IA instaladas; `chat` dice si se les puede preguntar desde el panel y, si no, `unavailable` por qué. |
| `agent_chat_ask` | `environments/agent_chat.rs` | `env_id: String`<br>`prompt: String`<br>`tab_id: Option<String>`<br>`options: Option<AskOptions>` | `Result<u64, String>` | `agentChatAsk` | lanza la pregunta y devuelve su id. |
| `agent_chat_cancel` | `environments/agent_chat.rs` | `request_id: u64` | `bool` | `agentChatCancel` | corta una pregunta en curso. |
| `agent_chat_read_attachment` | `environments/agent_chat.rs` | `path: String` | `Result<ChatAttachment, String>` | `agentChatReadAttachment` | el texto de un archivo para adjuntarlo. |
| `agent_chat_failure_help` | `environments/agent_chat.rs` | `env_id: String`<br>`output: String` | `FailureHelp` | `agentChatFailureHelp` | qué ofrecer tras un fallo (ver [`classify_failure`]). |
| `agent_chat_models` | `environments/agent_chat.rs` | `env_id: String` | `ChatModels` | `agentChatModels` | el modelo de fábrica de un agente y los que se pueden elegir. |
| `agent_chat_history_list` | `environments/agent_chat_history.rs` | — | `Vec<ChatSummary>` | `agentChatHistoryList` | Historial de los chats (23-11): un archivo por conversación en la carpeta de datos de la app, y la sesión con los chats abiertos. |
| `agent_chat_history_load` | `environments/agent_chat_history.rs` | `id: String` | `Option<Value>` | `agentChatHistoryLoad` | Lee una conversación guardada del chat de agentes. |
| `agent_chat_history_save` | `environments/agent_chat_history.rs` | `chat: Value` | `Result<(), String>` | `agentChatHistorySave` | Guarda una conversación del chat de agentes (escritura atómica). |
| `agent_chat_history_delete` | `environments/agent_chat_history.rs` | `id: String` | `bool` | `agentChatHistoryDelete` | Borra una conversación del historial del chat. |
| `agent_chat_history_clear` | `environments/agent_chat_history.rs` | — | `usize` | `agentChatHistoryClear` | Vacía el historial del chat y devuelve cuántas borró. |
| `agent_chat_history_pin` | `environments/agent_chat_history.rs` | `id: String`<br>`pinned: bool` | `bool` | `agentChatHistoryPin` | Fija o desfija un chat; `help` es el chat de ayuda más reciente. |
| `agent_chat_native_forget` | `environments/agent_chat_history.rs` | `agent_id: String`<br>`session: String` | `usize` | `agentChatNativeForget` | Borra la sesión propia del agente de un chat que se borra. |
| `agent_chat_export` | `environments/agent_chat_history.rs` | `path: String`<br>`text: String` | `Result<(), String>` | `exportAgentChat` | Guarda un chat exportado a Markdown donde eligió el usuario (24-11). |
| `agent_chat_session_load` | `environments/agent_chat_history.rs` | — | `Option<Value>` | `agentChatSessionLoad` | Lee la sesión abierta del chat (pestañas y borradores) para restaurarla al arrancar. |
| `agent_chat_session_save` | `environments/agent_chat_history.rs` | `session: Value` | `Result<(), String>` | `agentChatSessionSave` | Guarda la sesión abierta del chat (máximo 64 KB). |

---

[← `config` (22)](config.md) · [`packages` (8) →](packages.md)
