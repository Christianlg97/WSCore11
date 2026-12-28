# `src/components/AgentChat.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/AgentChat.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Un chat con los agentes de IA (`:chat`, paleta, atajo `shortcutToggleAgentChat`, botón ✦ de la fila de pestañas). Va dentro de `AgentChats.svelte`, uno por pestaña de chat (`embedded`: sin borde, ancho ni cierre propios; `active`: el que se ve; `onstatus`: le dice al contenedor si trabaja y con qué agente). Se ve a la derecha si `agentChatVisible` y `agentChat` están activos. **Cada pregunta:** va al backend con `agentChatAsk`, con el modelo, la intensidad, el modo de permisos y el modo rápido elegidos para ese agente (se recuerdan por agente; los modos que editan siguen `agentChatCanEdit` y «Omitir permisos», `agentChatAllowBypass`), los adjuntos de texto (`agentChatReadAttachment`, hasta 5), la conversación anterior si `agentChatRemember` y, si se marca, la última orden y su salida (`TerminalControls.lastCommandContext`); la monta `buildChatPrompt` y el mensaje enseña qué se mandó. **La respuesta:** llega a trozos (`agent-chat-data`/`agent-chat-done`), sin colores ANSI, con Markdown sencillo (títulos, listas, citas, negrita, cursiva y código, sin HTML) y los bloques de código con su lenguaje. **Qué permite:** «Insertar» escribe un bloque de una línea con `insertLine`, SIN Intro, y solo sobre un prompt vacío; «Copiar» lo copia; copiar la respuesta entera, repetir la pregunta, «Nueva conversación» y sugerencias para empezar. Nunca ejecuta nada.

**Lo que dice el propio archivo:**

> Chat lateral con los agentes de IA (12-11, idea de Romen): preguntar a
> una IA del equipo sin entrar en su CLI, con el contexto de la terminal
> si se quiere. El backend (`environments/agent_chat.rs`) abre la CLI una
> vez por pregunta. Este panel nunca ejecuta nada: un bloque de código se
> puede insertar en la terminal SIN Intro, o copiar.
>
> 13-11, segunda vuelta (Romen: «la UI es muy plástica, muy hecha por una
> IA»; «lo de escribir el modelo a mano, y que el de fábrica sea "el de
> siempre"»; «los demás fallaron y no me ofrecieron abrir la sesión»):
> - aspecto de terminal: transcripción con prompt, letra de terminal, sin
>   burbujas, avatares ni portada con icono;
> - el modelo se elige de una lista, y la primera opción dice el que usa
>   el agente de verdad (leído de su configuración, `agent_chat_models`);
> - tras un fallo, la solución ahí mismo: meter la clave, abrir el agente
>   en su pestaña para iniciar sesión o configurarlo, o avisar de Python;
> - las IA que no entran en el chat salen con su motivo y un enlace para
>   abrirlas en su pestaña.
>
> 14-11 noche (Romen, probando la 62): la lista de agentes se vuelve a
> pedir cuando acaba la detección; el clip vuelve; agente en su fila y
> modelo, intensidad y permisos juntos; el error, resumido en una línea
> con lo que dijo el agente plegado; las IA que solo van en su pestaña,
> al final del desplegable de agentes (antes, un renglón «En su
> pestaña:» que no se entendía); «Otro…» solo si la lista del agente
> puede estar incompleta.

*Svelte 5 · 2101 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `rename` | función | Cambia el título desde el historial; ya no se cambia solo. |
| `forget` | función | El historial borró esta conversación: lo de pantalla empieza de cero con otro archivo, para no volver a guardarla. |
| `restartConversation` | función | El chat de ayuda que caducó (24-11): guarda este y empieza otro en la misma pestaña. Devuelve el id del que se dejó. |
| `currentId` | función | El id de esta conversación (el contenedor lo usa para fijarla). |
| `age` | función | Cuándo empezó y cuántos mensajes lleva (caducidad del chat de ayuda). |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`agentChatAdvisorSend`, `agentChatAllowBypass`, `agentChatAutoTitle`, `agentChatCanEdit`, `agentChatHistory`, `agentChatMaxAttachments`, `agentChatNativeSessions`, `agentChatRemember`, `agentChatShowResumed`

## Relaciones

**Usa:** [`src/lib/agent-chat-history.ts`](../lib/agent-chat-history.ts.md), [`src/lib/agent-chat.ts`](../lib/agent-chat.ts.md), [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/panels.svelte.ts`](../lib/panels.svelte.ts.md), [`src/lib/terminalRegistry.ts`](../lib/terminalRegistry.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/components/AgentChats.svelte`](AgentChats.svelte.md)

## Textos traducidos

Usa 117 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`agentChat.agent` · `agentChat.agentRole` · `agentChat.attach` · `agentChat.busyOverloaded` · `agentChat.busyQuota` · `agentChat.cancelled` · `agentChat.contextExit` · `agentChat.contextHeader` · `agentChat.contextSent` · `agentChat.contextShort` · `agentChat.copied` · `agentChat.copy` · `agentChat.copyAnswer` · `agentChat.copyFailed` · `agentChat.effort` · `agentChat.effortDefault` · `agentChat.effortDefaultHint` · `agentChat.emptyAnswer` · `agentChat.errorDetail` · `agentChat.failed` · `agentChat.fast` · `agentChat.fastCost` · `agentChat.fastHint` · `agentChat.fileBinary` · `agentChat.fileTooBig` · `agentChat.fileTruncated` · `agentChat.fileUnreadable` · `agentChat.helpChatTitle` · `agentChat.helpKeyMissing` · `agentChat.helpKeyRejected` · `agentChat.helpLogin` · `agentChat.helpPython` · `agentChat.helpSetup` · `agentChat.inputHint` · `agentChat.insert` · `agentChat.insertHint` · `agentChat.insertMultiline` · `agentChat.insertRejected` · `agentChat.insertRejectedBusy` · `agentChat.insertRejectedDraft` · `agentChat.inserted` · `agentChat.interrupted` · `agentChat.intro` · `agentChat.invalidModel` · `agentChat.keyEmpty` · `agentChat.keyFailed` · `agentChat.keyInvalid` · `agentChat.mode` · `agentChat.modeLocked` · `agentChat.modeNeedsBypass` · `agentChat.modeNeedsEdit` · `agentChat.model` · `agentChat.modelAgentDecides` · `agentChat.modelCustomPlaceholder` · `agentChat.modelDefault` · `agentChat.modelDefaultHint` · `agentChat.modelIsDefault` · `agentChat.modelOther` · `agentChat.modelReported` · `agentChat.modelSource` · `agentChat.needsKeyFirst` · `agentChat.newConversation` · `agentChat.noAgents` · `agentChat.noAgentsShort` · `agentChat.noContext` · `agentChat.openAgentTabHint` · `agentChat.openInTab` · `agentChat.openInTabGroup` · `agentChat.openSettings` · `agentChat.placeholder` · `agentChat.promptAttachment` · `agentChat.promptConversation` · `agentChat.promptQuestion` · `agentChat.promptTruncated` · `agentChat.reasonArgsOnly` · `agentChat.reasonEditsFiles` · `agentChat.reasonNeedsBypass` · `agentChat.reasonNeedsCmd` · `agentChat.reasonNeedsConfig` · `agentChat.reasonNeedsEdit` · `agentChat.reasonNeedsPermissions` · `agentChat.reasonNoOneShot` · `agentChat.redacted` · `agentChat.rememberOnHint` · `agentChat.rememberShort` · `agentChat.removeFile` · `agentChat.resize` · `agentChat.resumed` · `agentChat.resumedHint` · `agentChat.retry` · `agentChat.retryingOverloaded` · `agentChat.retryingQuota` · `agentChat.saveKeyRetry` · `agentChat.searching` · `agentChat.searchingHint` · `agentChat.send` · `agentChat.stop` · `agentChat.suggestCommand` · `agentChat.suggestCommandLabel` · `agentChat.suggestExplain` · `agentChat.suggestReview` · `agentChat.suggestReviewLabel` · `agentChat.suggestWhyFailed` · `agentChat.thinking` · `agentChat.timeout` · `agentChat.titlePrompt` · `agentChat.toBottom` · `agentChat.tooLong` · `agentChat.tooLongForAgent` · `agentChat.tooManyFiles` · `agentChat.ultracodeHint` · `agentChat.unsafeLauncher` · `agentChat.unsupportedOption` · `agentChat.withContextHint` · `agentChat.you` · `common.close` · `toolbar.agentChat`

</details>
