# WTerminal · Contexto de la terminal (opcional)

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Inteligencia artificial](../README.md) › [Chat con los agentes (`agentChat`)](README.md)

## 6. Contexto de la terminal (opcional)

Con la casilla marcada, la pregunta lleva la última orden y su salida, también
si la lanzó un botón de un panel (ver [Marcas de orden](../../marcas-de-orden.md#marcas-de-orden)).
Antes se ocultan los secretos que se reconocen (`redactSecrets` en
`src/lib/agent-chat.ts`), que pasan a «oculto»:

- claves `sk-`, `xai-`, `ghp_`, `AKIA` y `AIza`, JWT, `Bearer …` y bloques de
  clave privada;
- el valor de cualquier `nombre = valor` o `nombre: valor` cuyo nombre lleve
  `api_key`, `token`, `secret`, `password` o `pwd`.

El mensaje enseña qué se mandó.

---

[← Memoria de la conversación (`agentChatRemember`)](memoria-de-la-conversacion-agentchatremember.md) · [Lo que hace con la respuesta →](lo-que-hace-con-la-respuesta.md)
