# WTerminal · Memoria de la conversación (`agentChatRemember`)

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Inteligencia artificial](../README.md) › [Chat con los agentes (`agentChat`)](README.md)

## 5. Memoria de la conversación (`agentChatRemember`)

Encendida de fábrica. Con cada pregunta se mandan las últimas 6 vueltas de la
conversación (como mucho 24 000 caracteres; se quitan antes las más viejas), y
el agente la recuerda aunque su CLI no guarde nada entre preguntas. «Nueva
conversación» la borra. Apagada, cada pregunta va sola.

### 5.1 Historial de chats (`agentChatHistory` y `agentChatRestore`, encendidos)

Cada conversación se guarda sola en este equipo, en `agent-chats` dentro de la
carpeta de datos (un archivo por chat). Nada sale del ordenador.

- **Cerrar no borra:** cerrar una pestaña de chat, el panel o WTerminal deja la
  conversación guardada. Si se cierra mientras contesta, queda lo que llegó,
  marcado como cortado.
- **Al reabrir el chat** vuelven las pestañas que había, con su conversación
  (`agentChatRestore`).
- **El botón del reloj** abre el historial: chats agrupados por Hoy, Ayer,
  Últimos 7 días, Últimos 30 días y Anteriores; búsqueda sin tildes; abrir,
  renombrar y borrar (con confirmación), y «Borrar todo el historial».
- **«Nueva conversación»** deja la anterior en el historial.
- Como mucho 300 chats: al pasar, se borran los más antiguos que no estén
  abiertos.

### 5.1.1 Fijar, exportar, títulos y limpieza del historial (24-11)

- **Fijar:** el botón de la chincheta deja un chat arriba, en «Fijados». El
  chat de ayuda va fijado de fábrica (`agentChatPinHelp`). También con
  `:chat pin <help|id>` y `:chat unpin <help|id>`, que puede usar una IA con
  `wterminal --ctl`. Los fijados no se borran al pasar de 300 ni con la
  limpieza de viejos.
- **Exportar:** el botón de la flecha guarda el chat en Markdown donde elijas:
  título, agente, fechas y cada mensaje con quién lo dijo; el código, tal cual.
- **Título por la IA** (`agentChatAutoTitle`, apagado): tras la primera
  respuesta, el agente propone un título corto. Gasta una pregunta más de su
  cuenta; apagado, el título es la primera pregunta.
- **Borrar los viejos** (`agentChatCleanup`, apagado): borra los chats que
  lleven `agentChatCleanupDays` días (90 de fábrica) sin usarse, salvo los
  abiertos y los fijados.
- **La sesión del agente al borrar** (`agentChatForgetNative`, apagado): de
  fábrica, borrar un chat deja la sesión de Claude Code o Codex en su carpeta,
  porque es suya. Encendido, la borra también (solo archivos con ese UUID).

### 5.2 Sesiones propias de Claude Code y Codex (`agentChatNativeSessions`, encendido)

Claude Code y Codex guardan sus propias sesiones. Con este ajuste, la primera
pregunta de una conversación abre una (Claude Code con `--session-id`; Codex
abre la suya y dice su id al empezar) y las siguientes la retoman
(`claude -p --resume <id>` y `codex exec resume <id> -`) mandando **solo lo
nuevo**, no la conversación entera. Así gastan menos y recuerdan también lo
que leyeron o hicieron.

- Solo se retoma si la última respuesta fue de ese mismo agente y salió bien;
  si no (se cambió de agente, hubo un fallo), se abre una sesión nueva con la
  conversación entera.
- Si la sesión ya no está (Claude Code las guarda por carpeta, y se pueden
  borrar), se repite la pregunta en una sesión nueva con la conversación entera,
  sin avisar de error.
- El modo automático de Codex no se puede retomar (`codex exec resume` no lo
  admite): con él va siempre la conversación entera.
- Pide «recordar la conversación». Apagado, siempre va la conversación entera.
- Las respuestas que retomaron la sesión llevan una marca discreta, «sesión
  retomada» (`agentChatShowResumed`, encendido).

---

[← Adjuntos](adjuntos.md) · [Contexto de la terminal (opcional) →](contexto-de-la-terminal-opcional.md)
