# `src-tauri/src/environments/ai.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/environments/ai.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Entornos de IA: CLIs de asistentes detectadas en el PATH (y Claude Code fuera de él, ver `path_env`), con `cli_args` para abrir en modo chat las que lo necesitan (`llm chat`, `sgpt --repl temp`), y un chat por cada modelo local de Ollama leído de sus manifiestos (sin arrancar `ollama list`); catálogo curado de modelos con tamaños y cálculo de memoria frente a la RAM del equipo; sonda `ollama-model:` del panel.

**Lo que dice el propio archivo:**

> Entornos de INTELIGENCIA ARTIFICIAL: las CLIs de asistentes (Claude Code,
> Gemini CLI, Codex, Copilot, Qwen Code, opencode, aider) y un chat por cada
> modelo local de Ollama ya descargado. Elegir uno abre la herramienta real
> dentro de la pestaña, con su propio pty y la sesión o los tokens de quien la
> use: la app no guarda claves ni habla con ninguna API por su cuenta.
>
> Igual que los REPL de `languages`, se marcan con `repl: true`: son
> interfaces interactivas, no shells, y no reciben alias. Se instalan desde
> «Entorno y dependencias» (apartado Inteligencia artificial).
>
> La detección no arranca nada: mira el PATH y, para Ollama, los manifiestos
> que deja en disco cada modelo descargado (`ollama list` necesita el
> servidor en marcha y tardaría o fallaría durante el arranque).

*Rust · 496 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `AI_GROUP` | constante | — |
| `detect_ai_environments` | función | Detecta las CLIs instaladas y los modelos locales de Ollama. |
| `OllamaModel` | estructura | Un modelo del catálogo curado de «Entorno y dependencias». El tamaño es el de la etiqueta por defecto de Ollama (rango cuando la página da varios). |
| `OLLAMA_MODELS` | constante | Selección de modelos locales por fabricante, de pequeño a grande. Tamaños tomados de ollama.com/library (octubre de 2026). Cualquier otro modelo, incluidas las variantes de la comunidad, se descarga por nombre con `ollama pull` y aparece igualmente en el selector. |
| `required_memory_gb` | función | Memoria aproximada para cargar un modelo con un contexto normal: el peso descargado más unos 2 GB de contexto y runtime, redondeado hacia arriba. |
| `total_memory_gb` | función | RAM total del equipo en GB, si el sistema la expone. |
| `requirements_hint` | función | Texto de requisitos que acompaña a cada modelo en el panel, comparado con la memoria de este equipo cuando se conoce. |
| `model_description` | función | Para qué sirve el modelo (la «descripción» del panel; los requisitos van en la pista). |
| `ollama_model_installed` | función | `true` si el modelo ya está descargado (existe su manifiesto). |
| `ollama_models_dir` | función | Carpeta de modelos de Ollama: `OLLAMA_MODELS` si está definida (Ollama la respeta igual) o `~/.ollama/models`. |
| `installed_ollama_models` | función | Modelos descargados, con el nombre que acepta `ollama run`: `qwen3.8:27b` para la biblioteca oficial, `usuario/modelo:etiqueta` para los de la comunidad y `host/usuario/modelo:etiqueta` para otros registros (por ejemplo `hf.co/...`). Ordenados y sin duplicados. |

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/environments/languages.rs`](languages.rs.md), [`src-tauri/src/environments/mod.rs`](mod.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/config/toolchain_store.rs`](../config/toolchain_store.rs.md), [`src-tauri/src/packages/actions.rs`](../packages/actions.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md)

## Lo que garantizan sus pruebas

5 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Solo aparecen las clis instaladas y como interfaces sin alias
- Cada modelo de ollama es un chat que lanza ollama run
- El catalogo de modelos es coherente y explica los requisitos
- Un modelo descargado se reconoce por su manifiesto
- Los manifiestos dan el nombre que acepta ollama run

## Textos traducidos

Usa 1 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`ai.requirements`

</details>
