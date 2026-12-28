# `src-tauri/src/environments/ai_keys.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/environments/ai_keys.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Clave de API de las IA que leen su clave de una variable de entorno: Grok (`GROK_API_KEY`), Codex, mods, ShellGPT, llm y aider (`OPENAI_API_KEY`), Gemini (`GEMINI_API_KEY`) y Claude Code (`ANTHROPIC_API_KEY`). **Cuándo se ofrece:** si la pestaña de una de ellas acaba con un código distinto de 0 y lo último que dijo nombra su variable o una «API key», `ai_key_offer` pide al frontend que ofrezca meterla (`data-testid="ai-key-offer"`). **Cómo se guarda:** `ai_key_save` la cifra con DPAPI (solo la descifra ese usuario de Windows) en `ai-keys.json`, junto a los ajustes. **Cómo se usa:** `spawn_env` la pasa como variable al abrir las pestañas de esa IA, salvo que el usuario ya tenga la variable puesta. **Garantías:** la clave no vuelve al frontend ni va al log (`invokeLogged` no registra argumentos), y fuera de Windows no se ofrece. Se apaga con `aiKeyOffer`.

**Lo que dice el propio archivo:**

> Claves de API de las IA de terminal que se usan con una (Grok, Codex…).
>
> El 11-11 Grok CLI acababa nada más abrirse con «API key required. Set
> GROK_API_KEY…» y «Proceso finalizado (código 1)»: el usuario no tenía nada
> que hacer desde la pestaña. Ahora la pestaña lo reconoce
> ([`output_asks_for_key`]) y ofrece meter la clave. La clave:
>
> - se guarda cifrada con DPAPI (solo la descifra este usuario de Windows) en
>   `ai-keys.json`, junto a los ajustes;
> - se pasa como variable de entorno al abrir las pestañas de esa IA
>   ([`spawn_env`]), salvo que el usuario ya tenga esa variable puesta: la
>   suya manda;
> - nunca se escribe en claro, ni en los logs, ni vuelve al frontend.

*Rust · 669 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `ai_key_clear` | `env_id: String` | `aiKeyClear` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | `ai:keyClear` |
| `ai_key_list` | `—` | `aiKeyList` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | `ai:keyList`: para Ajustes, qué claves hay guardadas (sin descifrarlas). |
| `ai_key_offer` | `env_id: String, output: String` | `aiKeyOffer` | [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md) | `ai:keyOffer` |
| `ai_key_save` | `env_id: String, key: String` | `aiKeySave` | [`src/components/AgentChat.svelte`](../../../src/components/AgentChat.svelte.md), [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md) | `ai:keySave` |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `AiKeySpec` | estructura | Una IA que se usa con una clave de API y la variable donde la busca. |
| `SPECS` | constante | Las IA del catálogo que leen su clave de una variable de entorno. Las que inician sesión en el navegador (Copilot, Amp…) o se configuran con su propio asistente (AIChat, Crush, Continue) no están: para esas, la pestaña no ofrece nada. |
| `spec_for_env` | función | — |
| `output_asks_for_key` | función | Lo último que dijo una IA que acabó pide su clave: nombra su variable o habla de una «API key». |
| `validate_key` | función | Una clave válida: sin espacios ni caracteres de control (se pasa tal cual como variable de entorno) y de un largo razonable. |
| `has_key` | función | Si hay una clave guardada para esa variable (sin descifrarla). |
| `save_key` | función | Guarda (o cambia) la clave de esa variable, cifrada. |
| `clear_key` | función | Borra la clave guardada de esa variable. `true` si había una. |
| `attributes` | función | Los atributos que identifican la clave de esa variable. |
| `store_args` | función | — |
| `lookup_args` | función | — |
| `clear_args` | función | — |
| `available` | función | — |
| `store` | función | `secret-tool store` lee la clave de su entrada, nunca de la línea de órdenes: así no sale en la lista de procesos. |
| `lookup` | función | — |
| `clear` | función | — |
| `spawn_env` | función | Las variables que hay que añadir al abrir la pestaña de esa IA (o al preguntarle desde el chat): su clave guardada, si la hay y el usuario no tiene ya esa variable puesta, y lo que esa IA necesite para usarla ([`use_stored_key_env`]). |
| `supported` | función | Si en este equipo se pueden guardar claves: siempre en Windows (DPAPI); en Linux, si está `secret-tool` (el llavero del escritorio). |
| `AiKeyOffer` | estructura | Lo que la pestaña necesita para ofrecer la clave. Nunca lleva la clave. |
| `AiKeySaveResult` | estructura | — |
| `AiKeyStored` | estructura | Una variable con clave guardada y las IA que la usan. Nunca la clave. |
| `stored_keys` | función | Las variables de la tabla que tienen una clave guardada. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`aiKeyOffer`

## Relaciones

**Usa:** [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/environments/agent_chat.rs`](agent_chat.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)

## Lo que garantizan sus pruebas

8 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Grok sin clave se reconoce por su mensaje
- Gemini usa la clave guardada aunque su ajuste diga google
- Solo las ia con variable de clave ofrecen meterla
- Todas las ia de la tabla estan en el catalogo
- El aviso se busca al final de una salida larga
- Una clave con espacios o vacia no vale
- El llavero de linux identifica la clave por su variable
- Dpapi cifra y descifra para este usuario
