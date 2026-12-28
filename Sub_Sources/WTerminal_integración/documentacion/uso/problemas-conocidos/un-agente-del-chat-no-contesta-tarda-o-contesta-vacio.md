# WTerminal · Un agente del chat no contesta, tarda o contesta vacío

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Problemas conocidos](README.md)

## 10. Un agente del chat no contesta, tarda o contesta vacío

El chat lateral solo lanza la CLI del agente y enseña lo que escribe: casi
siempre la causa está en el agente (su versión, su cuenta o su configuración),
no en WTerminal. Debajo de cada respuesta fallida, «Ver lo que dijo el agente»
enseña su salida de error. Estos son los casos vistos el 15-11.

### 10.1 «El modelo está saturado ahora mismo» (Gemini, Qwen)

- **Qué se ve:** tras unos 30-60 s, «El modelo está saturado ahora mismo
  (error 503 del servicio)…» o «Sin cupo para ese modelo (error 429)…».
- **Por qué:** Gemini CLI y Qwen Code reintentan solos hasta 10 veces, con
  esperas de hasta 30 s, sin escribir nada por la salida normal. El chat lee
  esos «Attempt N failed with status 503», enseña cada reintento según pasa
  («Reintentando… (1 de 3)») y lo corta al tercero. Antes se quedaba 5 minutos
  callado y acababa en «tardó demasiado».
- **Qué hacer:** probar más tarde (Google dice que los picos de demanda son
  pasajeros) o elegir otro modelo en el desplegable del chat.

### 10.2 Gemini con la CLI antigua

- **Qué se ve:** el modelo por defecto da 503, uno conocido da 404 («This
  model … is no longer available to new users») o no contesta nada.
- **Por qué:** cada versión de Gemini CLI trae su lista de modelos, y Google
  retira o renombra los suyos. El 15-11, Gemini CLI 0.65 pedía modelos ya
  retirados o saturados; la clave de API era válida.
- **Qué hacer:** actualizar Gemini CLI desde Entorno y dependencias →
  Inteligencia artificial → Gemini CLI («Actualizar»), o con
  `npm install --global @google/gemini-cli` en una pestaña de WTerminal (se
  instala en la carpeta propia, `entornos\herramientas\npm`). La clave que
  guardaste en WTerminal se le pasa con `GEMINI_API_KEY` y
  `GEMINI_CLI_AUTH_OVERRIDE=gemini-api-key`, así que no hace falta tocar su
  `settings.json`.

### 10.3 «El agente terminó sin contestar nada» (Amp)

- **Qué se ve:** la respuesta llega vacía en unos segundos.
- **Por qué:** el agente acabó «bien» (código 0) sin escribir nada. En Amp, su
  propio registro (`%LOCALAPPDATA%\amp\logs\cli.log`) decía «Reconnect
  ChatGPT before using OpenAI models»: estaba configurado con modelos de
  OpenAI a través de una cuenta de ChatGPT cuya conexión había caducado.
- **Qué hacer:** abrir Amp en su pestaña (el chat ofrece el botón) y volver a
  conectar la cuenta, o elegir allí otro modelo. «Couldn't connect to the Amp
  server» suelto es un corte de red pasajero.

### 10.4 Continue no sale en el chat

- **Qué se ve:** Continue CLI aparece en «Solo en su pestaña», con el motivo
  «Le falta su config.yaml con algún modelo».
- **Por qué:** sin `~/.continue/config.yaml` (o la carpeta de
  `CONTINUE_GLOBAL_DIR`), Continue intenta bajarse la configuración de su
  servicio, que ya no existe («Hub integration has been removed»), y falla con
  «The request failed and the interceptors did not return an alternative
  response».
- **Qué hacer:** crear `~/.continue/config.yaml` con al menos un modelo. Por
  ejemplo, con un modelo local de Ollama:

  ```yaml
  name: Local
  version: 1.0.0
  schema: v1
  models:
    - name: Qwen local
      provider: ollama
      model: qwen3:8b
      roles:
        - chat
  ```

  Al volver a abrir el chat, Continue ya sale arriba, con los demás.

### 10.5 Un agente que no sale en el desplegable

El grupo «Solo en su pestaña» solo enseña los que algo puede dejar entrar en el
chat (un ajuste o su configuración). Los que nunca contestan ahí, como aider,
que edita archivos por su cuenta, no se ofrecen: se abren desde el selector de
entornos de arriba. Ver [Chat con los agentes](../inteligencia-artificial/chat-con-los-agentes-agentchat/README.md#chat-con-los-agentes-agentchat).

---

[← El REPL de Elm no contesta y se queda al 100 % de CPU](el-repl-de-elm-no-contesta-y-se-queda-al-100-de-cpu.md) · [Defender marca WTerminal como troyano →](defender-marca-wterminal-como-troyano.md)
