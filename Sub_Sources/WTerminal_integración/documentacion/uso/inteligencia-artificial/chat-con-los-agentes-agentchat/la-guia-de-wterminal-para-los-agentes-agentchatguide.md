# WTerminal · La guía de WTerminal para los agentes (`agentChatGuide`, encendido)

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Inteligencia artificial](../README.md) › [Chat con los agentes (`agentChat`)](README.md)

## 10. La guía de WTerminal para los agentes (`agentChatGuide`, encendido)

Para que las IA, sin que el usuario se lo diga, propongan **las funciones de
WTerminal antes que órdenes del sistema**: instalar, actualizar y desinstalar
con Entorno y dependencias y no con winget, apt o pip a pelo; cambiar de shell,
abrir un REPL o una pestaña, ajustar la terminal o cambiar un ajuste con las
órdenes internas (14-11, Romen: «una especie de SKILL.md… que no sea visible
para el usuario ni un archivo en su PC: solo en el código»).

### 10.1 Qué lleva y de dónde sale

`src-tauri/src/environments/agent_guide.rs`, sin archivos en disco:

| Parte | De dónde sale |
|---|---|
| Dónde está el agente y el principio «primero WTerminal», con su porqué (carpeta propia y variables, comprobaciones previas, progreso y log, desinstalar sin restos) | escrito en el módulo |
| Cómo proponer desde el chat (bloques de una línea para «Insertar», órdenes `:`, caminos exactos de los paneles) | escrito en el módulo |
| Cada tarea habitual → cómo se hace en WTerminal → por qué | escrito en el módulo |
| Lo que no debe hacer (no encender por su cuenta los permisos del chat, no tocar a mano configuración, registro ni PATH, no pedir claves) | escrito en el módulo |
| La ayuda interna entera: órdenes `:`, paquetes, sesión, alias, Biblioteca, menús y soporte | generada con `build_help_topic_text`, la misma que `ayuda`, sin colores |
| Cómo manejar WTerminal ella misma con `--ctl` | escrito en el módulo |
| Abrir pestañas desde fuera y la integración con Windows (`wterminal open`, `run`, `edit`, `ping`, `integration`, sus opciones y códigos de salida) | escrito en el módulo (12-12) |
| Cada atajo con su tecla de fábrica y lo que hace (tema `atajos`) | generada de los `shortcut…` de `default_settings.toml`, con la etiqueta de `src/lib/shortcuts.ts` (una prueba compara las dos listas; 12-12) |
| Cada ajuste con su valor de fábrica y su explicación | generada de `default_settings.toml` y sus comentarios (en español: son los comentarios del código) |
| **Este equipo, ahora mismo** (tema `entorno` / `environment`, y la sección 11 de la guía entera) | en vivo, sin abrir ventana: idioma de la interfaz, sistema, versión, entorno inicial, carpeta de datos y carpeta propia, los proyectos de la carpeta de proyectos, los programas instalados (las acciones de desinstalar que el panel vio instaladas, con el nombre de su tarjeta: `install-actions-cache.json` + `install-actions-snapshot.json`) y los ajustes cambiados respecto a los de fábrica, **sin el valor** de los que pueden llevar un secreto (`token`, `secret`, `password`, `apikey`, `credential`) (13-12) |

Como la mitad se genera del código, no se queda vieja: una prueba exige que
salga cada ajuste de fábrica, otra que el tema `atajos` lleve todos los atajos
y solo ellos, y otra que las secciones vayan numeradas del 1 al 11 sin huecos
(antes había un «5b»), en los dos idiomas.

**Idioma (13-12, Romen: «¿no sería más estándar tenerla en inglés?»).** De
fábrica va **en inglés** (`agentGuideLanguage = "en"`; también `es` y `auto`,
que la da en español si la interfaz lo está), en Ajustes › IA. Es lo más
estándar: los modelos siguen mejor las instrucciones en inglés y gasta menos.
**El idioma de la guía no decide el de la respuesta**: tanto el resumen del chat
como la guía le dicen al agente el idioma de la interfaz y que conteste en él
(sin esa frase, un modelo tiende a contestar en el idioma de la pregunta, que
suele ser el del usuario, pero un contexto largo en otro idioma lo puede
arrastrar). En inglés, la ayuda interna sale también en inglés (el traductor de
`ayuda`) y las etiquetas de los atajos, del catálogo inglés; las explicaciones
de cada ajuste siguen en español, porque son los comentarios de
`default_settings.toml`, y se dice.

**Conocer el equipo antes de contestar (13-12, Romen: «que se familiarice con
el entorno: revisa ajustes para saber con qué idioma hablar, programas para
saber qué uso y qué puedes usar, proyectos para saber en qué trabajo»).** La
guía (sección 1) y los dos resúmenes le piden al agente que, si puede ejecutar
órdenes, empiece por `wterminal --agent-guide entorno`, y que si no puede,
pregunte lo justo o use `:set list`, `:shell list` y Proyectos.

Las tareas incluyen desde el 12-12 el tamaño
de la interfaz (`:ui-scale`), los atajos (`:keys`), las shells de
administrador con gsudo, el commit desde «Gestionar…» › Git, la integración con
Windows, dónde están los registros y cómo se comporta «Actualizar todo con
winget» (reintenta elevado lo que lo pide y dice qué queda; que no lo repita a
mano).

### 10.2 Cómo llega a los agentes

- **En el chat:** delante de cada pregunta va, oculto, un resumen corto
  (`chat_preamble`, menos de 2 400 caracteres: lo paga cada pregunta). No sale
  en el mensaje ni en el log. Lleva el idioma de la interfaz
  (`i18n::active_language`) para que conteste en él. Los modelos locales de
  Ollama no lo reciben: son pequeños y la pregunta se les perdería.
- **Entera, a demanda:** `wterminal --agent-guide [tema]` la imprime y sale,
  sin abrir ventana ni tocar ajustes (`run` en `lib.rs`). El resumen le dice al
  agente la ruta exacta del ejecutable. Temas (en español o en inglés):
  `temas`/`topics` los lista; `todo`/`all` (de fábrica), `principios`,
  `entorno`/`environment`, `chat`, `tareas`, `limites`, `control`,
  `integracion`, `atajos`, `internos`, `paquetes`, `sesion`, `alias`,
  `biblioteca`, `menus`, `soporte` y `ajustes`.
- Apagado (`agentChatGuide = false`), la pregunta va sola.
- **En las pestañas de las IA** (`agentTabGuide`, encendido; 14-11, Romen: «al
  abrir la sesión con la IA… que le mande esa ayuda»): una vez, al abrir su
  pestaña (`tab_args`, añadido en `tabs.rs` después del log). Claude Code la
  recibe con `--append-system-prompt` y Codex con
  `-c developer_instructions='…'`: instrucciones de arranque que no salen en la
  conversación. Gemini y Qwen solo leen instrucciones de archivos: va como su
  primer mensaje con `-i` («Ahora contesta solo con la palabra Listo»), que se
  ve en su pantalla. Es una sola línea sin `"`, `'`, `%`, `&`, `|`, `<`, `>`,
  `^` ni `!` (`tab_preamble`): si la CLI es un `.cmd` de npm, pasa por cmd.

### 10.3 Que la IA maneje WTerminal: `wterminal --ctl` (`agentControl`, encendido)

Con esto la IA no solo propone: lo hace (14-11, Romen: «que permita que
gestione la terminal lo máximo posible»). `src-tauri/src/app/agent_control.rs`.

| Orden | Qué hace | ¿Pide permiso? |
|---|---|---|
| `wterminal --ctl :panes 2`, `:panel deps`, `:theme …`, `:terminal font-size 14` | cualquier orden interna | no |
| `wterminal --ctl :shell pwsh`, `:repl python` | cambia la shell de una pestaña o abre un REPL | no |
| `wterminal --ctl :set list`, `:set <ajuste>` | enseña ajustes | no |
| `wterminal --ctl :set <ajuste> <valor>` | cambia un ajuste | sí |
| `wterminal --ctl acciones <texto>` | busca en el catálogo de Entorno y dependencias (id y nombre, sin tildes) | no, solo lee |
| `wterminal --ctl accion <id>` | lanza esa acción (instalar, actualizar, desinstalar) | sí |

- **Quién puede:** al arrancar, WTerminal abre un servidor en `127.0.0.1`
  (puerto libre) con una llave aleatoria de 24 bytes (`BCryptGenRandom`). Solo
  los procesos que lanza para una IA (sus pestañas `ai:*` y las preguntas del
  chat) reciben `WTERMINAL_CTL`, `WTERMINAL_CTL_TOKEN` y, en una pestaña,
  `WTERMINAL_TAB_ID`. Sin la llave no se atiende nada; la llave se compara
  entera, sin atajos. Con `agentControl` apagado ni se abre ni se publica.
- **Cómo:** `wterminal --ctl …` (`run_cli`, atendido en `run` antes de abrir
  ventana) manda la orden y escribe la respuesta: código 0 si se hizo, 1 si no,
  con el motivo. El frontend la hace en una pestaña de shell libre (la activa
  si lo es; si no, la última), escribiéndola como si la tecleara el usuario
  (`submitLine`): se ve lo que hizo la IA. Nunca en la pestaña de la propia IA
  ni en un REPL.
- **Permiso:** las acciones y `:set` que cambia salen en un aviso con
  «Permitir», «Permitir en esta sesión» y «Denegar»; la IA espera la respuesta
  hasta 3 minutos.
- **Nunca** (`BLOCKED_SETTINGS`): `agentChat`, `agentChatCanEdit`,
  `agentChatAllowBypass`, `agentChatGuide`, `agentTabGuide`, `agentControl`,
  `aiKeyOffer`, `startAsAdmin`,
  `terminalLinksConfirm` y `offerGsudo`: una IA no puede darse más permisos ni
  bajar la seguridad.
- La guía lo explica (`--agent-guide control`), y el resumen del chat y el de
  las pestañas se lo dicen a la IA cuando está encendido.

---

[← Lo que pueden tocar: los permisos](lo-que-pueden-tocar-los-permisos.md)
