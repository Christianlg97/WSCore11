# `src-tauri/src/environments/agent_chat_history.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/environments/agent_chat_history.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Historial de los chats (23-11). Un archivo por conversación en `agent-chats/<id>.json` dentro de la carpeta de datos, y `agent-chats/session.json` con los chats abiertos y el activo. **`agent_chat_history_list`/`load`/`save`/`delete`/`clear`** y **`agent_chat_session_load`/`save`**: el id hace de nombre de archivo (`valid_chat_id`: letras, números y guiones), un chat no pasa de 4 MB, se escribe en un temporal y se renombra, y al pasar de 300 chats se borran los más antiguos que no estén abiertos (`prune_in`). Cada resumen dice si es el chat de ayuda (`help`) y si está fijado (`pinned`, de `agent-chats/pins.json`, aparte del chat para que fijar no choque con su guardado). **24-11:** `agent_chat_history_pin` (`help` = el chat de ayuda más reciente), `cleanup_older_in` con `agentChatCleanup` (salvo abiertos y fijados), `agent_chat_export` (solo `.md`) y `agent_chat_native_forget`, que borra la sesión de Claude Code (`~/.claude/projects/*/<uuid>.jsonl`) o de Codex (`~/.codex/sessions/**/rollout-…-<uuid>.jsonl`) solo si es un UUID. Lo usa `AgentChats.svelte` con `agentChatHistory` y `agentChatRestore`.

**Lo que dice el propio archivo:**

> Historial de los chats con IA (23-11, Romen: «los chats de IA no tienen
> historial […] si cierro la pestaña, aunque sea un segundo, se borra»).
>
> Cada conversación es un archivo `agent-chats/<id>.json` en la carpeta de
> datos de la app; `agent-chats/session.json` dice qué chats estaban
> abiertos y cuál se veía. El contenido lo arma la interfaz
> (`src/lib/agent-chat-history.ts`): aquí solo se valida lo justo (el id,
> que hace de nombre de archivo, y el tamaño) y se escribe sin dejar un
> archivo a medias si la app se cierra en mitad de la escritura. Nada sale
> del equipo.

*Rust · 621 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `agent_chat_export` | `path: String, text: String` | `exportAgentChat` | [`src/components/AgentChats.svelte`](../../../src/components/AgentChats.svelte.md) | Guarda un chat exportado a Markdown donde eligió el usuario (24-11). Solo archivos .md y como mucho el tamaño de un chat. |
| `agent_chat_history_clear` | `—` | `agentChatHistoryClear` | [`src/components/AgentChats.svelte`](../../../src/components/AgentChats.svelte.md) |  |
| `agent_chat_history_delete` | `id: String` | `agentChatHistoryDelete` | [`src/components/AgentChats.svelte`](../../../src/components/AgentChats.svelte.md) |  |
| `agent_chat_history_list` | `—` | `agentChatHistoryList` | [`src/components/AgentChats.svelte`](../../../src/components/AgentChats.svelte.md) |  |
| `agent_chat_history_load` | `id: String` | `agentChatHistoryLoad` | [`src/components/AgentChats.svelte`](../../../src/components/AgentChats.svelte.md) |  |
| `agent_chat_history_pin` | `id: String, pinned: bool` | `agentChatHistoryPin` | [`src/components/AgentChats.svelte`](../../../src/components/AgentChats.svelte.md), [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md) | Fija o desfija un chat; `help` es el chat de ayuda más reciente. |
| `agent_chat_history_save` | `chat: Value` | `agentChatHistorySave` | [`src/components/AgentChat.svelte`](../../../src/components/AgentChat.svelte.md), [`src/components/AgentChats.svelte`](../../../src/components/AgentChats.svelte.md) |  |
| `agent_chat_native_forget` | `agent_id: String, session: String` | `agentChatNativeForget` | [`src/components/AgentChats.svelte`](../../../src/components/AgentChats.svelte.md) | Borra la sesión propia del agente de un chat que se borra. |
| `agent_chat_session_load` | `—` | `agentChatSessionLoad` | [`src/components/AgentChats.svelte`](../../../src/components/AgentChats.svelte.md) |  |
| `agent_chat_session_save` | `session: Value` | `agentChatSessionSave` | [`src/components/AgentChats.svelte`](../../../src/components/AgentChats.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MAX_CHAT_BYTES` | constante | Un chat guardado no pasa de esto (las respuestas largas y los adjuntos caben de sobra; un archivo mayor es un error de la interfaz). |
| `MAX_CHATS` | constante | Se guardan como mucho estos chats: al pasar, se borran los más antiguos que no estén abiertos. |
| `ChatSummary` | estructura | Lo que enseña la lista del historial sin cargar cada conversación. |
| `valid_chat_id` | función | El id hace de nombre de archivo: solo letras, números y guiones, sin rutas ni nombres reservados. |
| `summary_of` | función | — |
| `list_in` | función | — |
| `pinned_ids` | función | Los ids fijados (`pins.json`), sin los que no son ids válidos. |
| `set_pinned_in` | función | Fija o desfija un chat. Un id puede fijarse antes de tener archivo (el chat de ayuda recién creado aún no tiene mensajes). |
| `latest_help_in` | función | El chat de ayuda más reciente, para `:chat pin help` y `:chat unpin help`. |
| `cleanup_older_in` | función | Borra los chats sin usarse en `days` días, salvo los abiertos y los fijados (`agentChatCleanup`, apagado de fábrica). Devuelve cuántos. |
| `save_in` | función | — |
| `prune_in` | función | Deja como mucho `keep` chats: borra los más antiguos que no estén abiertos. |
| `load_in` | función | — |
| `delete_in` | función | — |
| `clear_in` | función | Borra todos los chats guardados (y la sesión). Devuelve cuántos. |
| `forget_native_in` | función | Borra la sesión propia de Claude Code o Codex (`agentChatForgetNative`, apagado de fábrica: es suya). Devuelve cuántos archivos o carpetas quitó. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`agentChatCleanup`, `agentChatCleanupDays`

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md)

## Lo que garantizan sus pruebas

8 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El id no puede salir de la carpeta
- Guarda lista carga y borra del mas nuevo al mas viejo
- Rechaza ids malos y chats enormes
- Fijar marca el chat y lo protege al podar
- El chat de ayuda mas reciente
- Borra los viejos menos abiertos y fijados
- Borrar la sesion propia solo toca la suya
- Al pasar del limite borra los mas viejos menos los abiertos
