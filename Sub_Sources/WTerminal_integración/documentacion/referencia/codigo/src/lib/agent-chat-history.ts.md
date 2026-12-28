# `src/lib/agent-chat-history.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/agent-chat-history.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Lógica pura del historial de los chats (23-11): `newChatId`, el título automático (`autoTitle`), lo que se guarda de cada mensaje (`toStoredMessages`: una respuesta a medias queda como cortada; sin borradores de clave), la búsqueda sin tildes (`searchChats`), los grupos por fecha (`groupChatsByDate`) y la sesión limpia (`sanitizeSession`), cuándo se retoma la sesión propia de Claude Code o Codex (`canResumeNative`, `nativeAfterAnswer`, 24-11) y el chat de ayuda guardado más reciente (`latestHelpChat`). La prueba `scripts/test-frontend-logic.mjs`.

**Lo que dice el propio archivo:**

> Historial de los chats con IA (23-11, Romen: «los chats de IA no tienen
> historial ni nada, como sí tiene Claude o ChatGPT […] si cierro la pestaña,
> aunque sea un segundo, se borra»). Lógica pura, sin Svelte ni Tauri: qué
> se guarda de cada conversación, su título, la búsqueda y los grupos por
> fecha de la lista. Se prueba en Node con `scripts/test-frontend-logic.mjs`.
> El backend (`environments/agent_chat_history.rs`) solo lo escribe en disco.

*TypeScript · 238 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `StoredMessage` | tipo | Un mensaje tal como se guarda: sin borradores de clave ni ayudas, que dependen del momento. |
| `StoredChat` | tipo | — |
| `NativeSession` | tipo | La sesión propia de Claude Code o Codex para una pregunta: `resume`, retomarla; si no, empezarla (Codex elige su id y lo dice al empezar). |
| `NativeLink` | tipo | Qué sesión del agente conoce la conversación y hasta qué mensaje: solo se retoma si nada se añadió después (otro agente, un fallo…). |
| `AgentChatSummary` | tipo | Lo que lista el historial sin cargar cada conversación. |
| `ChatSession` | tipo | Los chats abiertos en el panel y el que se veía. |
| `LiveMessage` | tipo | Lo que tiene un mensaje en el panel (lo que se guarda y algo más). |
| `newChatId` | función | Ids cortos y válidos como nombre de archivo: `c-<fecha base36>-<azar>`. |
| `autoTitle` | función | El título automático: la primera línea de la primera pregunta, sin espacios de más y cortada a `max` caracteres con «…». |
| `toStoredMessages` | función | Lo que se guarda de una conversación. Una respuesta que seguía llegando (la app se cerró o se cerró el chat) queda como cortada, con lo que hubiera llegado; `interrupted` es el texto de ese aviso. |
| `canResumeNative` | función | ¿Se puede retomar la sesión propia? Del mismo agente y sin nada añadido desde la última respuesta que la usó (`count`: mensajes antes de la pregunta nueva). |
| `nativeAfterAnswer` | función | La sesión que queda tras una respuesta buena: la retomada, la que dijo la CLI (Codex) o la que se le dio (Claude Code). `null` si no se sabe. |
| `latestHelpChat` | función | El chat de ayuda guardado al que volver: el más reciente (la lista ya viene de más nuevo a más viejo). |
| `foldText` | función | Para comparar sin tildes ni mayúsculas («codigo» encuentra «Código»). |
| `searchChats` | función | Los chats cuyo título o agente contienen todas las palabras buscadas. |
| `DateGroup` | tipo | — |
| `dateGroup` | función | El grupo de fecha de la lista, como en los chats de Claude o ChatGPT. |
| `groupChatsByDate` | función | La lista agrupada por fecha, en orden y sin grupos vacíos. Los fijados van primero, en su propio grupo (24-11). |
| `helpChatExpired` | función | ¿Toca empezar otro chat de ayuda? Por días desde que se creó o por mensajes; 0 es «nunca» (de fábrica, uno solo para siempre). |
| `cleanAgentTitle` | función | El título que propone el agente, limpio: una línea, sin comillas, almohadillas ni punto final, y como mucho `max` caracteres. |
| `exportFileName` | función | Un nombre de archivo para exportar: el título sin lo que Windows no admite. |
| `chatToMarkdown` | función | Un chat en Markdown (24-11): título, agente y fechas, y cada mensaje con quién lo dijo. Los bloques de código de las respuestas quedan tal cual. |
| `sanitizeSession` | función | Una sesión leída del disco, limpia: ids válidos, sin repetidos, como mucho `max`, y el activo solo si está entre los abiertos. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md), [`src/components/AgentChats.svelte`](../components/AgentChats.svelte.md), [`src/lib/api.ts`](api.ts.md)
