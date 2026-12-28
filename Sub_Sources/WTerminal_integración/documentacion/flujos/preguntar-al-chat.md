# WTerminal · Flujo: preguntar en el chat de agentes

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Preguntar en el chat

> De escribir una pregunta en el chat lateral a ver la respuesta, con la orden
> lista para insertar en la terminal.

## Lo que ve el usuario

1. Abre el chat (`Ctrl+Shift+A` o `:chat`), elige un agente instalado (Claude
   Code, Codex, Gemini…), y si quiere su modelo, intensidad y permisos.
2. Escribe la pregunta e Intro. Puede adjuntar archivos de texto y marcar
   «Incluir la última orden y su salida».
3. La respuesta va apareciendo según la escribe el agente.
4. Cada bloque de código de una línea trae «Insertar en la terminal»: lo
   escribe en el prompt de la pestaña activa **sin Intro**.

## La cadena, paso a paso

| # | Dónde | Qué pasa |
|---|---|---|
| 1 | [`AgentChat.svelte`](../referencia/codigo/src/components/AgentChat.svelte.md) | Al abrirse pide los agentes instalados (`api.agentChatAgents` → `agent_chat_agents`) y los modelos del elegido (`agent_chat_models`: el de su configuración primero; nunca le pregunta nada a la IA para saberlo). |
| 2 | `AgentChat.svelte` | Arma el mensaje: la conversación anterior si `agentChatRemember` está encendido, los adjuntos (`agent_chat_read_attachment`, con tope de tamaño) y, si se pidió, la última orden y su salida (de las [marcas de orden](../uso/marcas-de-orden.md)), sin colores (`stripAnsi`) y **con los secretos tapados** (`redactSecrets`: claves, tokens y contraseñas que aparezcan en la salida). Enseña lo que se va a mandar (`buildChatPrompt`). |
| 3 | `api.ts` › `agentChatAsk` | `invoke('agent_chat_ask', …)` devuelve al momento un **id de pregunta**; la respuesta llega después por eventos. |
| 4 | [`agent_chat.rs`](../referencia/codigo/src-tauri/src/environments/agent_chat.rs.md) › `agent_chat_ask` | Antepone, oculto, el **resumen de la guía de WTerminal** (`agent_guide::chat_preamble`, con `agentChatGuide`; no a los modelos locales de Ollama). Construye los argumentos de esa CLI para una pregunta suelta (`one_shot_args_with`: modelo, intensidad, modo de permisos) y, si hay sesión propia de Claude Code o Codex, la continúa (`with_native_session`). |
| 5 | `agent_chat_ask` | Prepara el proceso: sin colores ni barras de progreso; con su **clave de API** guardada cifrada (`ai_keys::spawn_env`); con `WTERMINAL_CTL` y su llave si `agentControl` está encendido (`agent_control::spawn_env`), para que pueda [manejar WTerminal](la-ia-maneja-wterminal.md); en la **carpeta de la pestaña activa**, para que vea el mismo proyecto. Fija el tiempo máximo (`answer_timeout`: 5 min, 30 con Ultracode). |
| 6 | `agent_chat_ask` | Lanza la CLI y le pasa la pregunta **por su entrada estándar** en un hilo aparte (o como argumento por `node` directo, nunca por cmd, para las que no leen la entrada); cerrarla le dice que la pregunta acabó. |
| 7 | Hilos de lectura de `agent_chat.rs` | Leen la salida según llega y la emiten como `agent-chat-data` (con el id de la pregunta); al acabar, `agent-chat-done` con el código. Si pasa el tiempo máximo o el usuario pulsa «Cortar» (`agent_chat_cancel`), matan el proceso y todo su árbol (`kill_tree`). |
| 8 | `AgentChat.svelte` | Pinta la respuesta con su propio intérprete (`src/lib/agent-chat.ts` › `splitAgentAnswer`, `parseTextBlocks`, `parseInlines`: nunca inserta HTML de la respuesta), detecta los bloques de código y ofrece «Insertar» (una línea) o «Copiar» (varias). Guarda la conversación en el historial (`agent_chat_history_save`). |
| 9 | Si falló | `agent_chat_failure_help` decide qué ofrecer: meter la clave de API que falta, abrir la pestaña del agente para que inicie sesión, o avisar de que a su Python le falta un módulo ([cuando un agente falla](../uso/inteligencia-artificial/chat-con-los-agentes-agentchat/cuando-un-agente-falla.md)). |

## Diagrama

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuario
    participant C as AgentChat.svelte
    participant R as agent_chat.rs
    participant A as CLI del agente
    U->>C: pregunta (con contexto y adjuntos, si se marcan)
    C->>R: agent_chat_ask
    alt el agente no está instalado o no admite preguntas sueltas
        R-->>C: error en una línea, con qué falta
    else listo
        R-->>C: id de la pregunta
        R->>R: guía resumida, clave, carpeta, permisos y tiempo máximo
        R->>A: lanza el proceso, la pregunta por stdin
        loop según escribe
            A-->>R: texto
            R-->>C: agent-chat-data
        end
        alt U pulsa Detener
            C->>R: agent_chat_cancel
            R->>A: termina el proceso
        else se pasa del tiempo máximo
            R->>A: termina el proceso
            R-->>C: agent-chat-done con aviso
        else acaba con error (sin clave, sin sesión…)
            A-->>R: código distinto de 0
            R-->>C: agent-chat-done: el error en una línea
        else acaba bien
            A-->>R: termina
            R-->>C: agent-chat-done
            C-->>U: respuesta, con «Insertar en la terminal» en cada bloque de código
        end
    end
```

## Lo que nunca hace

- **No ejecuta nada por su cuenta**: «Insertar» escribe en el prompt sin Intro, y solo sobre un prompt vacío.
- **No cambia los permisos**: el modo (de fábrica, solo leer) lo elige el usuario; `agentChatCanEdit` y `agentChatAllowBypass` no se pueden encender desde una IA.
- **No pide claves por el chat**: hay un campo cifrado para eso.

## En los registros

«Pregunta al chat de agentes» con el agente, el id de la pregunta, cuántos caracteres lleva, el modelo, la intensidad y el modo (nunca el texto de la pregunta ni la clave), `ipc.agent_chat_ask` y el código de salida. Las respuestas no se registran.

## Qué lo prueba

- Rust: las de `agent_chat.rs` (argumentos de cada CLI, modos, sesiones, tiempos) y de [`agent_guide.rs`](../referencia/codigo/src-tauri/src/environments/agent_guide.rs.md).
- E2E: `ai-environments` de `focused`, con un **agente simulado** (`llm`; no se mandan mensajes a IA reales): pregunta, respuesta con su bloque de código, una segunda pregunta que recuerda la primera, insertar y cerrar el chat.

## Para profundizar

- [El chat con los agentes](../uso/inteligencia-artificial/chat-con-los-agentes-agentchat/README.md) y [sus permisos](../uso/inteligencia-artificial/chat-con-los-agentes-agentchat/lo-que-pueden-tocar-los-permisos.md)
- [La guía para los agentes](../uso/inteligencia-artificial/chat-con-los-agentes-agentchat/la-guia-de-wterminal-para-los-agentes-agentchatguide.md)
- [Diagrama: la guía de los agentes](../arquitectura/diagramas/la-guia-de-los-agentes.md)
