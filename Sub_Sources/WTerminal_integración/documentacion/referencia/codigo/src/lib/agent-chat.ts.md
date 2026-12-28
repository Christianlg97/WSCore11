# `src/lib/agent-chat.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/agent-chat.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Lógica pura del chat de agentes: `splitAgentAnswer` (texto y bloques ```código```, también un bloque sin cerrar mientras llega) y `stripAnsi`. La prueba `scripts/test-frontend-logic.mjs`.

**Lo que dice el propio archivo:**

> Lógica pura del chat lateral con los agentes (sin Svelte ni Tauri): partir
> la respuesta en texto y bloques de código y quitar los colores ANSI. Se
> prueba en Node con `scripts/test-frontend-logic.mjs`.

*TypeScript · 257 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `AnswerPart` | tipo | — |
| `stripAnsi` | función | Quita las secuencias de escape ANSI (colores, cursor) que alguna CLI escribe aunque se le pida `NO_COLOR`. |
| `REDACTED` | constante | Lo que sustituye a un secreto en el contexto que se manda al agente. |
| `redactSecrets` | función | Quita del texto los secretos que se reconocen antes de mandarlo a un agente: claves de API, tokens, claves privadas y `password=…`. Devuelve cuántos ocultó para avisar al usuario. |
| `splitAgentAnswer` | función | Parte una respuesta en Markdown en trozos de texto y bloques ```código```. Un bloque sin cerrar (la respuesta sigue llegando) cuenta como código. |
| `Inline` | tipo | — |
| `TextBlock` | tipo | — |
| `parseInlines` | función | `**negrita**`, `*cursiva*`/`_cursiva_` y `` `código` ``. Lo demás, texto. |
| `parseTextBlocks` | función | Títulos (`#`), listas (`-`, `*`, `1.`), citas (`>`) y párrafos. Las líneas seguidas de un párrafo se unen con un salto de línea. |
| `ChatTurn` | tipo | — |
| `ChatAttachmentText` | tipo | — |
| `conversationTranscript` | función | Lo que va en la pregunta para que el agente recuerde la conversación: las últimas `maxTurns` vueltas y, como mucho, `maxChars` caracteres (se quitan primero las más viejas). |
| `answerModel` | función | Qué modelo enseñar junto a una respuesta (16-11): el que dice la CLI (Codex lo escribe al empezar), el elegido en el panel o, sin elegir, «por defecto». Ollama lleva el modelo en el nombre del agente: nada. |
| `errorHeadline` | función | La línea que explica un fallo, sacada de la salida de error entera (14-11, Romen: el muro rojo de Gemini o de Codex no se entendía). La primera que suena a error; si no hay, la última con texto. Sin pilas de llamadas (`at …`), avisos ni líneas de solo símbolos, y con 200 caracteres como mucho. |
| `formatBytes` | función | Cómo se dice el tamaño de un adjunto: «812 B», «3,4 KB», «1,2 MB». |
| `buildChatPrompt` | función | Monta la pregunta: la conversación anterior (si se recuerda), los adjuntos como bloques de texto, la pregunta y, al final, el contexto de la terminal. Los rótulos llegan traducidos. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/AgentChat.svelte`](../components/AgentChat.svelte.md)
