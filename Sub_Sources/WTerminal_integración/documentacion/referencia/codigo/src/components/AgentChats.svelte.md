# `src/components/AgentChats.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/AgentChats.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): El panel lateral del chat con varios chats a la vez (14-11): las pestañas de chat (cada una con su agente y un punto que late si trabaja), «+» para otro chat en paralelo (hasta 6), «×» para cerrar uno (corta su pregunta) y el cierre del panel. Lleva el ancho (se arrastra por su borde, 300–900 px, se recuerda). Cada pestaña es un `AgentChat` entero, metido con `embedded`; el que no se ve sigue vivo con su pregunta en curso.

**Lo que dice el propio archivo:**

> Varios chats con IA a la vez en la barra lateral (14-11, Romen:
> «preparar la terminal para soportar múltiples agentes trabajando a la
> vez, varios chats con IA, en paralelo»). Cada pestaña es un chat entero
> (AgentChat): su agente, su modelo, su conversación y su pregunta en
> curso. Los que no se ven siguen trabajando; su pestaña lo marca. El
> backend ya admitía varias preguntas a la vez (una por id). Cerrar un
> chat corta su pregunta; cerrar el panel, todas.
>
> Historial (23-11, Romen: «si cierro la pestaña, aunque sea un segundo,
> se borra»): cada chat se guarda solo; cerrar su pestaña o el panel ya
> no lo pierde. Al volver a abrir el chat vuelven las pestañas que había
> (`agentChatRestore`), y el botón del reloj abre la lista de chats
> guardados para buscarlos, reabrirlos, renombrarlos o borrarlos.

*Svelte 5 · 957 líneas*

## Eventos

- `wterminal:agent-chat-history-changed` (escucha)

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`agentChatForgetNative`, `agentChatHelpMaxDays`, `agentChatHelpMaxMessages`, `agentChatHistory`, `agentChatMaxOpen`, `agentChatPinHelp`, `agentChatRestore`

## Relaciones

**Usa:** [`src/components/AgentChat.svelte`](AgentChat.svelte.md), [`src/components/BarItems.svelte`](BarItems.svelte.md), [`src/components/ControlFace.svelte`](ControlFace.svelte.md), [`src/lib/agent-chat-history.ts`](../lib/agent-chat-history.ts.md), [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md)

## Textos traducidos

Usa 43 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`agentChat.agentRole` · `agentChat.chatBusy` · `agentChat.chatN` · `agentChat.chats` · `agentChat.closeChat` · `agentChat.closeChatBusy` · `agentChat.closePanel` · `agentChat.exportCreated` · `agentChat.exportError` · `agentChat.exportUpdated` · `agentChat.exported` · `agentChat.history` · `agentChat.historyBusy` · `agentChat.historyClear` · `agentChat.historyClearAsk` · `agentChat.historyDelete` · `agentChat.historyDeleteYes` · `agentChat.historyEmpty` · `agentChat.historyExport` · `agentChat.historyHint` · `agentChat.historyLoading` · `agentChat.historyMissing` · `agentChat.historyMonth` · `agentChat.historyNoMatch` · `agentChat.historyOlder` · `agentChat.historyOpenNow` · `agentChat.historyPin` · `agentChat.historyPinned` · `agentChat.historyRename` · `agentChat.historySearch` · `agentChat.historyToday` · `agentChat.historyTooMany` · `agentChat.historyUnpin` · `agentChat.historyUntitled` · `agentChat.historyWeek` · `agentChat.historyYesterday` · `agentChat.newChat` · `agentChat.newChatHint` · `agentChat.resize` · `agentChat.you` · `common.cancel` · `common.close` · `toolbar.agentChat`

</details>
