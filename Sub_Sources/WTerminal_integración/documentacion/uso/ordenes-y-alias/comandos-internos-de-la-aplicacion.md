# WTerminal · Comandos internos de la aplicación (`:`)

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Órdenes internas y alias](README.md)

## 4. Comandos internos de la aplicación (`:`)

Una línea que empieza por `:` no se entrega a la shell: la interpreta
WTerminal para consultar o cambiar su propia configuración. Contestan en el
idioma de la interfaz, igual que `ayuda` (hasta el 12-12 salían en español en
los 15 idiomas). Se pueden escribir
en cualquier terminal real; en un REPL se muestran como ayuda y no se inyectan
como código. Los argumentos se separan por espacios y los identificadores no
distinguen mayúsculas de minúsculas.

La [paleta de comandos](../../arquitectura/diagramas/paleta-de-comandos.md#paleta-de-comandos) (`Ctrl+Shift+P`) los ofrece con
búsqueda: los que equivalen a una acción de la aplicación (`:config`, `:panel`,
`:panes`, `:shell <id>`, `:repl`, `:theme`, `:skin`, `:font`, `:language`, `:reload`,
`:explorer-here`) aparecen como esa acción con el comando de pista, y los que
responden en la terminal se teclean en la pestaña activa como si se escribieran.

| Comando | Función |
|---|---|
| `:help [sección]` / `:alias` | Ayuda completa o una sección: `paquetes`, `sesion`, `internos`, `alias`, `biblioteca`, `menus`, `plugins`, `soporte` y `creditos`. |
| `:config` / `:settings` | Abre Ajustes. |
| `:reload` | Vuelve a detectar shells, WSL, Docker, ADB y herramientas. |
| `:shell list` / `:shell current` / `:shell <id o nombre>` | Enumera, muestra o cambia la shell/entorno de la pestaña actual. También se aceptan `:env` y `:environment`. El resto de pestañas no cambia. |
| `:repl <nombre>` | Abre una pestaña nueva con un intérprete interactivo detectado, por ejemplo `:repl python`. |
| `:panel list` / `:panel <panel>` / `:panel close` | Abre o cierra `settings`, `deps`, `projects`, `scripts` y `explorer`. `:open` es equivalente a `:panel`. |
| `:theme list` / `:theme <id>` | Enumera o aplica un tema disponible, como `ocean` o `nordic`. |
| `:skin list` / `:skin <id> [estilo]` / `:skin style <estilo>` / `:skin default` | Enumera, prueba, recolorea o quita un [tema instalable](../configuracion/temas-instalables.md), que cambia la interfaz entera. `:skin default` sirve de salida si uno esconde los botones. |
| `:font list` / `:font <id>` | Enumera o aplica una fuente de terminal, como `jetbrains`. `:fuente` es equivalente. |
| `:language list` / `:language <id>` | Enumera o cambia el idioma (`es`, `en`, `auto`, etc.). También acepta `:lang` y `:idioma`. |
| `:terminal list` | Muestra todos los parámetros editables de xterm y sus valores actuales. |
| `:terminal <parámetro> <valor>` | Cambia tamaño/familia/peso de fuente, interlineado, espaciado, padding, scrollback, sensibilidad, cursor, parpadeo, selección, densidad y colores. Ejemplos: `:terminal font-size 14`, `:terminal cursor beam`, `:terminal cursor-blink off`, `:terminal background #080808`. `:term` es equivalente. |
| `:chat` | Muestra u oculta el **chat lateral con los agentes de IA**, una barra a la derecha. `:agentes` es equivalente; también está en la paleta y en su atajo `shortcutToggleAgentChat`. **Cómo funciona:** eliges un agente instalado (Claude Code, Codex, Gemini, Qwen, Copilot, Crush, llm, ShellGPT, mods, AIChat o un modelo de Ollama) y, si quieres, su modelo de una lista que empieza por el que usa de verdad, su intensidad, sus permisos (de fábrica, solo leer) y el modo rápido; escribes y pulsas Intro. Puedes adjuntar archivos de texto y el chat recuerda la conversación (`agentChatRemember`). La CLI se abre una vez, en la carpeta de la pestaña, y recibe la pregunta por su entrada estándar. **Contexto:** con «Incluir la última orden y su salida», el mensaje lleva lo último que pasó en la pestaña (si su shell marca las órdenes con OSC 133) y enseña lo que se mandó. **Respuestas:** cada bloque de código de una línea se puede insertar en la terminal **sin Intro**; los de varias líneas solo se copian. Nada se ejecuta solo. **Cortar:** con el botón, y a los 5 min (30 con Ultracode) se corta solo. **Apagarlo:** `agentChat` en Ajustes. Con las CLI reales está sin probar: las pruebas usan un agente simulado, porque no se mandan mensajes a IA reales. |
| `:set [list [texto]]` | Lista **todos** los ajustes sencillos (sí/no, números y textos) con su valor actual. Con un texto, solo los que lo contienen: `:set list python`. `:ajuste` y `:pref` son equivalentes. |
| `:set <ajuste> [valor]` | Sin valor, enseña el ajuste; con valor, lo cambia. El nombre vale en camelCase o con guiones: `:set actionCommandsAtOnce on` o `:set action-commands-at-once on`. Valores: `on`/`off` (o `sí`/`no`), números y textos; `""` lo deja vacío (`:set shortcutNewTab ""` quita ese atajo). El backend lo valida igual que Ajustes: si no lo acepta, el ajuste se queda como estaba y se dice. Las listas y los objetos (temas, perfiles…) se cambian en Ajustes. Así, cada ajuste, también los nuevos, se puede usar sin ratón. |
| `:ui-scale` / `:ui-scale +\|-\|<80-500>\|reset` | Enseña o cambia el tamaño de toda la interfaz, lo mismo que sus atajos (`Ctrl+Alt+=`, `Ctrl+Alt+-`, `Ctrl+Alt+0`). Si la ventana es demasiado estrecha para lo pedido, dice también lo que se aplica de verdad. `:zoom`, `:scale` y `:escala` son equivalentes. Antes la paleta enseñaba `:ui-scale +` como su orden sin que existiera: la shell la recibía como suya. |
| `:keys [texto]` | Lista cada atajo con su tecla actual, su nombre y su ajuste (`shortcutNewTab`…); con un texto, solo los que lo contienen en el nombre, la descripción o la tecla. Para cambiar uno: `:set shortcutNewTab Ctrl+Shift+N`. `:shortcuts` y `:atajos` son equivalentes. |
| `:panes 1\|2\|3\|4` / `:panes cycle` | Fija o rota el número de terminales visibles en la rejilla, sin cerrar pestañas; `:panes <n>` va directo y solo abre las que falten para llegar a `n`. Con la vista dividida, el botón «Separar» de la tira de pestañas hace lo mismo que `:panes 1`. `:layout` y `:grid` son equivalentes. |
| `:default-terminal` / `:default-terminal open` | Solo en Windows. Dice qué terminal predeterminada tiene elegida Windows y la tubería de control de WTerminal; con `open`, abre su página de Windows. Ajustes solo enseña este bloque cuando la parte del sistema (WinSlim) registró WTerminal para recibir consolas; sin eso, Windows no deja elegirlo ([traspaso de consolas](../../sistema/integracion-con-windows/terminal-predeterminada-el-traspaso-de-consolas.md)). `:defterm` y `:terminal-predeterminada` son equivalentes. |
| `:explorer-here` | Abre el gestor de archivos del sistema en la ruta actual de la terminal en Windows o Linux. `:open-here` y `:reveal-here` son equivalentes. |
| `:banner list` / `:banner hide|show|toggle <campo>` / `:banner preset compact\|full` | Consulta o cambia los campos del fastfetch. Los campos son `system`, `host`, `kernel`, `environment`, `motherboard`, `cpu`, `gpu`, `memory`, `storage`, `uptime` y `datetime`. El campo `storage` resume cada unidad en una línea: `Disco  2 unidades - (C:) 250 GB (99%) / (D:) 450 GB (70%)` (letra o ruta de montaje, tamaño y porcentaje de uso; una ruta de más de 20 caracteres se acorta a `…/<carpeta final>`; `system_info::storage_rows`). |
| `:ltools` / `:tools` | Abre la Biblioteca con el catálogo de LTools para descubrir y fijar acciones. |
| `:chat pin <help\|id>` / `:chat unpin <help\|id>` | Fija o desfija un chat del historial (`help` es el chat de ayuda). También puede pedirlo una IA con `wterminal --ctl`. `:agentes` y `:agents` son equivalentes. |
| `:quick-actions list` | Comando heredado: informa de que las acciones fijadas se gestionan desde el catálogo de LTools. `on`, `off` y `toggle` ya no cambian la interfaz. |

---

[← Los scripts personales](los-scripts-personales.md) · [Modo de terminal limpia →](modo-de-terminal-limpia.md)
