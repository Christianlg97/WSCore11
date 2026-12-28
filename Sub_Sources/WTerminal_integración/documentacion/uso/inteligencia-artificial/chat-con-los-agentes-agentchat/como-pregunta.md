# WTerminal · Cómo pregunta

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Inteligencia artificial](../README.md) › [Chat con los agentes (`agentChat`)](README.md)

## 3. Cómo pregunta

- Cada pregunta abre la CLI una vez, en la carpeta de la pestaña, y le pasa el
  texto **por la entrada estándar**, no por la línea de órdenes: ni cmd ni un
  `.cmd` lo interpretan.
- **Copilot**, que solo la acepta como argumento (`-p`), se lanza con
  **node directamente**, con el script que nombra su `.cmd`, nunca con el
  `.cmd` (`direct_launcher`, `npm_shim`). Así tampoco pasa por cmd.
  Para él la pregunta tiene que caber en una orden de Windows: unos 30 000
  caracteres con adjuntos y conversación. **opencode** (y Amp o pnpm) trae su
  programa ya compilado y su `.cmd` lanza ese `.exe` sin node: se lanza el
  `.exe` directamente (15-11: se ofrecía y luego decía «no se pudo lanzar sin
  pasar por cmd»).
- Tiene un tope de 400 000 caracteres y de 5 minutos (30 con Ultracode);
  «Cortar» la corta.
- **Reintentos silenciosos:** Gemini CLI y Qwen Code, con el modelo saturado
  (503) o sin cupo (429), reintentan hasta 10 veces con esperas de hasta 30 s
  sin escribir nada por la salida normal. El chat lee su salida de error
  («Attempt N failed with status 503…», `RetryWatch`) y al tercero la corta y
  lo dice: «El modelo está saturado ahora mismo… elige otro modelo» (15-11:
  Gemini se quedaba 5 minutos callado con su modelo por defecto saturado).
  Desde el 16-11 cada reintento se ve en cuanto pasa, en lugar de
  «Pensando…»: «Modelo saturado (error 503). Reintentando… (1 de 3)»
  (evento `agent-chat-status`).
- **Qué modelo contestó:** la cabecera de cada respuesta lo dice. Si la CLI lo
  escribe (Codex pone `model: …` al empezar), ese; si no, el elegido en el
  panel; sin elegir, «modelo por defecto» (`answerModel`). Ollama ya lleva el
  modelo en el nombre del agente.
- **La caja de escribir** dice solo «Pregunta a {agente}…»: las teclas (Intro
  envía, Mayús+Intro salta de línea) van en su ayuda al pasar el ratón. Con el
  texto largo no cabía en su fila y salía cortado (16-11).
- **Sin respuesta:** si acaba bien sin escribir nada (Amp con su conexión a
  ChatGPT caducada, 15-11), el chat dice «El agente terminó sin contestar
  nada», enseña lo que dijo por la salida de error y ofrece su pestaña. Al
  cortarse por tiempo también se puede ver lo que dijo.
- **La respuesta acaba cuando sale la CLI** (`wait_for_answer`), aunque su
  salida siga abierta: `ollama run` arranca el programa de Ollama si no estaba
  abierto, y ese programa hereda la salida y no la cierra. La respuesta salía
  entera y el chat seguía en «Pensando…» hasta el plazo (14-11, Romen). Ahora,
  en cuanto sale la CLI y no llega nada más en 300 ms (como mucho 1,5 s), está
  entera; lo que escriba después ese proceso ya no se añade.
- **ShellGPT sin clave no se lanza:** la primera vez, sin su `.sgptrc` y sin
  `OPENAI_API_KEY` (ni en el entorno ni guardada), pide la clave por consola
  (`getpass`, que en Windows lee la consola y no la entrada estándar) y el chat
  se quedaba colgado (14-11, Romen). Ahora lo comprueba antes
  (`asks_key_on_console`), no lo lanza y ofrece meter la clave.
- Gemini y Qwen reciben, como en sus pestañas, los ajustes de sistema que
  apagan su autoactualización (`GEMINI_CLI_SYSTEM_DEFAULTS_PATH`). Antes no les
  llegaban desde el chat: se autoactualizaban con `npm install -g` en una
  consola aparte que abría Windows Terminal («error 0x800700e8 al iniciar … npm
  install -g @google/gemini-cli», 13-11).

---

[← Qué agentes y qué se puede elegir](que-agentes-y-que-se-puede-elegir.md) · [Adjuntos →](adjuntos.md)
