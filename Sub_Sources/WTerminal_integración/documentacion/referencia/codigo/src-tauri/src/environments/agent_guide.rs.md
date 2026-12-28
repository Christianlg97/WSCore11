# `src-tauri/src/environments/agent_guide.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/environments/agent_guide.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): La guía de WTerminal para los agentes de IA (14-11), solo en el código: los principios («primero WTerminal», con su porqué), cómo proponer desde el chat, la tabla de tareas y los límites, más la ayuda interna entera (`build_help_topic_text`) y cada ajuste con su explicación (`default_settings.toml`). **`chat_preamble`:** el resumen oculto que va delante de cada pregunta del chat (`agentChatGuide`). **`guide`:** la guía entera o un tema, para `wterminal --agent-guide [tema]` (`AGENT_GUIDE_ARG`, que `run` atiende antes de abrir ventana). **`tab_args`:** la guía al abrir la pestaña de una IA (`agentTabGuide`): `--append-system-prompt` en Claude Code, `developer_instructions` en Codex, `-i` en Gemini y Qwen.

**Lo que dice el propio archivo:**

> La guía de WTerminal para los agentes de IA (14-11, Romen: «una especie de
> SKILL.md, no para el usuario, sino para que las IA, sin ninguna
> instrucción del usuario, puedan usar la terminal, las herramientas, los
> comandos internos, ajustes, pantallas, shells y REPLs»; «que no tenga que
> usar comandos de Windows sino los míos: Entorno y dependencias, mis
> funciones de actualizar e instalar, ajustar la terminal, abrir pestañas»;
> «no visible para el usuario ni un archivo en su PC: solo en el código»).
>
> - **Se arma desde el propio código**, para que no se quede vieja: los
>   principios y la tabla de tareas (aquí), la ayuda interna entera
>   ([`crate::terminal::aliases::build_help_topic_text`], las mismas
>   secciones que `ayuda`), cada atajo y cada ajuste con su explicación
>   (`default_settings.toml`) y, en vivo, el equipo del usuario (tema
>   `entorno`).
> - **En inglés de fábrica** (`agentGuideLanguage`, 13-12, Romen: «¿no sería
>   más estándar tenerla en inglés?»): los modelos siguen mejor las
>   instrucciones en inglés y gastan menos. El idioma de la guía no decide el
>   de la respuesta: la guía le dice al agente el idioma del usuario y que le
>   conteste en él. `es` la da en español y `auto`, en español si la interfaz
>   lo está.
> - **Llega a los agentes** sin escribir nada en disco: en el chat, un
>   resumen oculto delante de cada pregunta ([`chat_preamble`], con
>   `agentChatGuide`); entera, con `wterminal --agent-guide [tema]`, que la
>   imprime y sale sin abrir ventana ([`guide`]).

*Rust · 1710 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `AGENT_GUIDE_ARG` | constante | El argumento que imprime la guía y sale (`wterminal --agent-guide [tema]`). |
| `REPOSITORY` | constante | El repositorio de WTerminal (y LTerminal): código, README y documentación (15-12, Romen: «especifícale cómo buscar mi repositorio, el readme, y obtener más info sobre la terminal»). |
| `REPOSITORY_URL` | constante | — |
| `TOPICS` | constante | Los temas: nombre en español, en inglés (los dos valen) y lo que llevan. |
| `guide_language` | función | El idioma de la guía según `agentGuideLanguage`: `en` o `es` tal cual; `auto`, español si la interfaz lo está y si no, inglés. |
| `chat_preamble` | función | El resumen que va, oculto, delante de cada pregunta del chat (`agentChatGuide`). Corto: lo paga cada pregunta. |
| `tab_preamble` | función | La guía corta para una pestaña de IA, en UNA línea y sin `"`, `'`, `%`, `&`, `\|`, `<`, `>`, `^` ni `!`: va como argumento y, si la CLI es un `.cmd` de npm, pasa por cmd. |
| `tab_args` | función | Lo que se añade al abrir la pestaña de una IA para darle la guía, una vez al empezar la sesión (`agentTabGuide`, 14-11): Claude Code y Codex como instrucciones de arranque (no salen en la conversación); Gemini y Qwen solo leen instrucciones de archivos, así que va como su primer mensaje (`-i`: lo manda y sigue en su pantalla). |
| `guide` | función | La guía entera o un tema, en el idioma de `agentGuideLanguage`. `Err` con la lista si el tema no existe. |
| `guide_in` | función | La guía en un idioma concreto (`es`; cualquier otro, inglés). |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`agentControl`, `agentGuideLanguage`, `agentTabGuide`, `defaultEnvironmentId`, `toolchainStoreDir`

## Relaciones

**Usa:** [`src-tauri/src/app/agent_control.rs`](../app/agent_control.rs.md), [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/terminal/aliases.rs`](../terminal/aliases.rs.md)

**Lo usan:** [`src-tauri/src/environments/agent_chat.rs`](agent_chat.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)

## Lo que garantizan sus pruebas

11 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La guia entera lleva principios tareas ordenes internas y ajustes
- La guia en ingles tiene las mismas secciones y la ayuda en ingles
- El idioma de la guia sale del ajuste y de la interfaz
- Cada tema sale suelto en los dos idiomas y uno desconocido lista los temas
- Todos los ajustes de fabrica salen con su explicacion
- El tema atajos lleva todos los atajos y solo ellos
- Las etiquetas de los atajos son las de shortcuts ts
- El entorno no ensena secretos y dice el idioma
- La guia de las pestanas va en una linea sin lo que cmd interpretaria
- El resumen del chat es corto y dice como pedir la guia
- La guia dice donde estan el repositorio el readme y la documentacion

## Textos traducidos

Usa 1 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`help.usage.title`

</details>
