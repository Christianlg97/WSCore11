# WTerminal · Inteligencia artificial

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entorno y dependencias](README.md)

## 6. Inteligencia artificial

Tiene su propia sección en el panel:

- **Asistentes en la terminal**: Claude Code (instalador nativo en Windows, npm en
  Linux), Gemini CLI, Codex CLI, GitHub Copilot CLI, Qwen Code, opencode, Amp,
  Continue CLI y Grok CLI (npm), Crush (WinGet en Windows, npm en el resto),
  mods, AIChat y llama.cpp (WinGet), y aider, llm con su complemento de Ollama
  y ShellGPT (pip). Los paquetes se comprobaron en npm, PyPI y en los
  manifiestos de winget-pkgs. Cada uno se abre como una pestaña y usa la sesión
  o los tokens de quien lo ejecuta; la app no llama a ninguna API. Si una IA
  acaba al abrirse pidiendo su clave, la pestaña ofrece guardarla cifrada y
  solo para ella ([Inteligencia artificial en la
  terminal](../inteligencia-artificial/README.md#inteligencia-artificial-en-la-terminal)). Las vías gratuitas reales son Gemini CLI y Qwen Code (nivel gratuito con
  límites al iniciar sesión), Amp (modo gratuito con anuncios) y los modelos
  locales; Claude no tiene nivel gratuito por API.
- **Modelos locales**: Ollama y LM Studio, y una selección de modelos (Qwen 3.8
  27B, Qwen 3.6, Qwen 3.5, Qwen 3, Qwen3 Coder, Qwen 2.5 Coder, Qwen3 VL, las
  variantes «abliterated» de Qwen 3 de huihui_ai, Gemma 4 y 3, gpt-oss,
  DeepSeek-R1, Llama 3.1/3.2/3.3, Phi-4 y Phi-4 mini, Mistral, Mistral Small y
  Granite 4) que se descargan con `ollama pull`, con los tamaños de
  ollama.com/library. Cada uno indica lo que
  descarga y la memoria que necesita, comparada con la RAM de este equipo. Para
  cualquier otro modelo, incluidas las variantes de la comunidad, basta
  `ollama pull <nombre>` en una pestaña: todo modelo descargado aparece en el
  selector como un chat (`ollama run`). La detección lee los manifiestos de
  Ollama en disco (`OLLAMA_MODELS` o `~/.ollama/models`), sin arrancar nada.
- **Ollama · gestión de modelos**: descargar un modelo por su nombre o abrir su
  chat (la pestaña pregunta el nombre: biblioteca, comunidad o `hf.co/…`), ver
  los descargados (`ollama list`) y los cargados en memoria (`ollama ps`),
  actualizar todos los descargados y arrancar el servidor (`ollama serve`).

---

[← Sugerencias y colores en la línea de órdenes](sugerencias-y-colores-en-la-linea-de-ordenes/README.md) · [Python: pyreadline3 →](python-pyreadline3.md)
