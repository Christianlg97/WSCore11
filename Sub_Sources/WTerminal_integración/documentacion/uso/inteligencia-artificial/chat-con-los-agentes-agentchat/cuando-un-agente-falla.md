# WTerminal · Cuando un agente falla

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Inteligencia artificial](../README.md) › [Chat con los agentes (`agentChat`)](README.md)

## 8. Cuando un agente falla

El error se dice en **una línea**: el código y la frase que lo explica, sacada de
lo que escribió el agente (`errorHeadline` en `src/lib/agent-chat.ts`: la
primera que suena a error, sin pilas de llamadas ni avisos). Lo demás va plegado
en «Ver lo que dijo el agente» (14-11, Romen: el muro rojo de Gemini o de Codex
no se entendía). Debajo, el chat ofrece lo que lo arregla
(`agent_chat_failure_help`, `classify_failure`, probado con los mensajes reales
que vio Romen el 13-11 y el 14-11):

| Lo que dice el agente | Lo que ofrece el chat |
|---|---|
| `ModuleNotFoundError: No module named …` (llm, ShellGPT) | Explica que a su Python le falta `PYTHONUSERBASE` y abre Ajustes |
| Una clave que falta o no vale (mods: «OpenAI authentication failed … api-keys»; Gemini: `UNSUPPORTED_CLIENT`) | Un campo para la clave, que se guarda cifrada (como en las pestañas, `aiKeyOffer`), y «Guardar y repetir» |
| Que hay que iniciar sesión (Qwen: «No auth type is selected»; Claude Code: «Please run /login»; Codex: «401 Unauthorized»; Copilot: «No authentication information found») | «Abrir <agente> en una pestaña», para iniciar sesión en su pantalla |
| Que falta su configuración (AIChat: «Failed to load config … config.yaml»; Crush: «No providers configured») | «Abrir <agente> en una pestaña», que la crea la primera vez |
| ShellGPT sin clave (antes de lanzarlo, ver el apartado 3) | El campo para la clave, sin lanzarlo |

La clave de OpenAI (`OPENAI_API_KEY`) se guarda una vez y la usan llm, mods,
ShellGPT, Codex y aider.

**Gemini con su clave** (14-11, Romen: «no acepta mi clave y sigue diciendo que
el cliente no está soportado»): Gemini CLI se autentica como diga su
`~/.gemini/settings.json`, y quien entró alguna vez con Google tiene ahí
`oauth-personal`: la clave se ignoraba y seguía con la cuenta gratuita. Con la
clave guardada en WTerminal, al lanzarlo (chat y pestaña) se le pasa
`GEMINI_CLI_AUTH_OVERRIDE=gemini-api-key`, que la usa solo en esa ejecución sin
tocar su archivo (`use_stored_key_env` en `ai_keys.rs`). Con la clave solo en el
entorno de Windows no se fuerza.

**Un agente que escribe su error en la salida normal** (Grok): si la salida de
errores llega vacía, el error es el final de lo que escribió, y con él se
decide la ayuda (`keep_tail`).

Codex daba «Not inside a trusted directory» fuera de un repositorio git: no era
de sesión, y ahora se le pasa `--skip-git-repo-check`.

---

[← Lo que hace con la respuesta](lo-que-hace-con-la-respuesta.md) · [Lo que pueden tocar: los permisos →](lo-que-pueden-tocar-los-permisos.md)
