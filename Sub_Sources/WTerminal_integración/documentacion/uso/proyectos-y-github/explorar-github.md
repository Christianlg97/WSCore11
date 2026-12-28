# WTerminal · Explorar GitHub

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Proyectos y GitHub](README.md)

## 3. Explorar GitHub

**Explorar GitHub** acepta un usuario, `propietario/repositorio` o una URL
HTTPS exacta de `github.com`. Se rechazan SSH, `git://`, hosts alternativos,
credenciales embebidas, puertos y segmentos adicionales.

### 3.1 El límite de consultas de la API

Las consultas son las públicas de la API (60 por hora). Cuando se agotan
(GitHub responde 403 con el contador a cero, o 429) y `gh` tiene sesión,
WTerminal repite la misma ruta con `gh api --include` y la cabecera dice
«con tu sesión de GitHub: quedan N» (5.000 por hora; las búsquedas, 30 por
minuto). WTerminal nunca lee ni guarda el token: la consulta la hace `gh`
(`github::request_via_gh`). **Ajustes › Aplicación › Privacidad y red ›
Consultas de Explorar GitHub** elige *al agotarse* (de fábrica), *siempre* o
*nunca* (`githubSessionMode`). En los E2E, que apuntan a una API local, nunca
se usa `gh`.

---

[← El buscador de cada panel](el-buscador-de-cada-panel.md) · [Descargados →](descargados.md)
