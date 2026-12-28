# WTerminal · Modo consejero (`agentChatAdvisor`, encendido de fábrica)

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Inteligencia artificial](README.md)

## Modo consejero (`agentChatAdvisor`, encendido de fábrica)

Cuando una orden acaba con error, la pestaña enseña «La orden falló (código N).
¿Preguntas al agente?».

- Solo sale si hay algún agente que conteste desde el chat. Las IA se
  detectan unos segundos después de abrir la ventana (al principio solo se ven
  las shells). Si la orden falla antes, el aviso espera a esa lista (hasta 30 s)
  en vez de darla por vacía. La E2E `command-marks` lo prueba retrasando el
  inventario (`LTERMINAL_E2E_DETECTION_DELAY_MS`, solo con
  `LTERMINAL_E2E_TESTING=1`) y `components-command-marks`, el caso normal.
- «Preguntar» abre el chat con la pregunta escrita y la orden con su salida como
  contexto. **No manda nada hasta que pulsas enviar**, salvo con
  `agentChatAdvisorSend` (apagado de fábrica), que la manda sola.
- **Siempre en el mismo chat:** estas preguntas van al chat «Ayuda de
  WTerminal». Si está abierto, se va a él; si está en el historial, se reabre;
  si no, se crea. Así no se llena el historial de chats sueltos. Los chats que
  abres tú siguen siendo nuevos y normales.
- De fábrica es uno solo para siempre. Con `agentChatHelpMaxDays` o
  `agentChatHelpMaxMessages` (0 = nunca) empieza otro al pasar esos días o
  mensajes; el anterior queda en el historial y deja de estar fijado.
- El aviso se va solo a los 15 s o con la siguiente orden que salga bien.
- Solo sale si hay algún agente instalado al que preguntar.
- También vale para las acciones de los botones (instalar, Git, scripts…): su
  orden cuenta como una orden más y lleva su código real.
- Depende de las marcas de orden, así que **no vale en todas las shells**: ver la
  tabla de [Marcas de orden](../marcas-de-orden.md#marcas-de-orden). En cmd solo avisa cuando la orden
  no existe.

---

[← Chat con los agentes (`agentChat`)](chat-con-los-agentes-agentchat/README.md)
