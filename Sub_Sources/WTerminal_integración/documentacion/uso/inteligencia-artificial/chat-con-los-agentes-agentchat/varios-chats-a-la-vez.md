# WTerminal · Varios chats a la vez

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Inteligencia artificial](../README.md) › [Chat con los agentes (`agentChat`)](README.md)

## 1.1 Varios chats a la vez

Arriba del panel van las **pestañas de chat** (`AgentChats.svelte`, 14-11,
Romen: «varios chats con IA, en paralelo, en la barra lateral»):

- «+» abre otro chat **en paralelo**, con su propio agente, modelo, permisos y
  conversación. Hasta 6.
- Cada pestaña dice el agente de ese chat, y un punto que late marca los que
  están trabajando, aunque no se vean: un chat escondido sigue con su
  pregunta.
- «×» o el **clic central** sobre su pestaña (21-11, como en las pestañas de
  las shells) cierra ese chat y corta su pregunta si la tiene; cerrar el panel
  las corta todas. Con un solo chat no hay nada que cerrar: ni sale la × ni
  hace nada el clic central.
- La pregunta que prepara el consejero va al chat que se ve.
- En cada chat, el botón de volver a empezar (junto a ↗) borra solo su
  conversación.

El backend ya admitía varias preguntas a la vez (cada una con su id), así que
cada chat lanza la suya sin esperar a los demás.

---

[← Cómo se abre](como-se-abre.md) · [Qué agentes y qué se puede elegir →](que-agentes-y-que-se-puede-elegir.md)
