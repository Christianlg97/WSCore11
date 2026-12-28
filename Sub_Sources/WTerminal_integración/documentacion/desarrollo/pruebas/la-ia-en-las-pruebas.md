# WTerminal · La IA en las pruebas

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Pruebas](README.md)

## 5. La IA en las pruebas

No se mandan mensajes a IA reales. El chat lateral se prueba con un agente
simulado (`llm.cmd`, en `tests/e2e/smoke.mjs`) que contesta con lo que recibió:

- la pregunta llega entera por la entrada estándar, aunque lleve `& | %`,
  comillas y `<`;
- el modelo elegido llega como opción (`-m`);
- la segunda pregunta lleva la conversación anterior (memoria);
- «Insertar» escribe la orden en el prompt sin ejecutarla.

Con las CLI reales (Claude Code, Codex…) está sin probar por esa misma razón.

---

[← La batería ampliada de las builds](la-bateria-ampliada-de-las-builds.md) · [Idioma →](idioma.md)
