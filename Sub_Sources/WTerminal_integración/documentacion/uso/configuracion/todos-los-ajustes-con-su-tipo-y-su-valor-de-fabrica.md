# WTerminal · Todos los ajustes, con su tipo y su valor de fábrica

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Configuración](README.md)

## 7. Todos los ajustes, con su tipo y su valor de fábrica

| Clave | Tipo · rango | Por defecto |
|---|---|---|
| `language` | `auto` \| 15 idiomas disponibles | `auto` |
| `defaultEnvironmentId` | id de entorno | `""` (automático) |
| `themeId` | `silver`, `slate`, `winslim`, `ocean`, `nordic`, `teal`, `mint`, `forest`, `matrix`, `amber`, `gold`, `crimson`, `ruby`, `violet`, `plum` o el id `custom-…` de un tema propio. El id antiguo `contrast` se lee como Negro y plata con `themeHighContrast` encendido | `silver` |
| `themeRecolorAll` | booleano: el tema recolorea fondos, superficies y texto, no solo el acento, en todos los temas | `false` |
| `themeHighContrast` | booleano: alto contraste sobre cualquier tema, de fábrica o propio. Se calcula al aplicarlo (texto blanco, fondos más oscuros, acento y texto secundario a 7:1, bordes a 3:1, estados y los 16 ANSI a 4,5:1 sobre negro; `highContrastPreferences` en `theme.ts`); los colores que ves en Ajustes siguen siendo los tuyos | `false` |
| `skinId` | id de un [tema instalable](temas-instalables.md), de los de ejemplo o de los instalados; vacío, ninguno. Sus colores y su colocación se pintan por encima sin cambiar los demás ajustes | `""` |
| `skinStyle` | id de un estilo del tema instalable en uso, `user` (los colores de tu tema de siempre) o vacío, el original. Los estilos siguen a `themeRecolorAll` y `themeHighContrast` como cualquier tema | `""` |
| `customThemes` | hasta 24 temas propios (`id`, `label`, `palette` con los 11 colores, `ansi` opcional) | `[]` |
| `accentColor` | `#rrggbb` | `#b8bec6` |
| `terminalBackground` | `#rrggbb` | `#080808` |
| `terminalForeground` | `#rrggbb` | `#d7d7d7` |
| `terminalAnsiColors` | 16 colores `#rrggbb` (negro… blanco brillante) o vacío para los de xterm | `[]` |
| `terminalFontCustom` | nombre de una fuente instalada (letras, números, espacios y `-_.`), delante de la familia elegida | `""` |
| `terminalFontFamily` | Sistema, JetBrains Mono, Fira Code, Hack, Source Code Pro, IBM Plex Mono, Iosevka, Victor Mono, Ubuntu Mono, Inconsolata, Monaspace, Meslo o monoespaciada genérica | `ubuntu-mono` |
| `terminalFontSize` | 10–24 | `12` |
| `terminalLineHeight` | 0.9–5 | `1.2` |
| `terminalLetterSpacing` | −1–3 | `0` |
| `terminalCursorStyle` | `block`, `bar`, `underline`, `beam`, `underline-thick` | `block` |
| `terminalFontWeight` | `light`, `normal`, `medium`, `semibold`, `bold` | `normal` |
| `terminalCursorBlink` | booleano | `true` |
| `terminalCommandMarks` | booleano: marcas de cada orden (OSC 133): dónde empieza y acaba, si falló, copiar su salida y saltar entre órdenes. Sin ellas no hay nombre de pestaña ocupada, aviso al terminar ni buscador del historial | `true` |
| `terminalLinks` | booleano: URL y OSC 8 clicables con Ctrl+clic | `true` |
| `terminalLinksConfirm` | booleano: confirmar con el destino a la vista antes de abrir | `true` |
| `pythonReplVisibleWidth` | booleano, solo Windows: el REPL de Python (su pestaña o `python`/`py` tecleado en la shell) usa el ancho visible y no la reserva de 1024 columnas. Se nota siempre: sus líneas largas (`print`, `help()`) se parten en el borde en vez de seguir hacia la derecha. Con `pyreadline3` además evita que teclear vaya a 2-3 letras por segundo ([Problemas conocidos](../problemas-conocidos/README.md#problemas-conocidos)) | `true` |
| `actionCommandsAtOnce` | booleano: la orden de una acción (instalar, actualizar…) aparece entera de una vez, en vez de verse escribir como la repinta la shell | `true` |
| `applyProgramDefaults` | booleano: poner a cada programa instalado, una vez y sin pisar lo que tuviera el usuario, los valores que recomienda WTerminal (Ajustes › Programas) | `true` |
| `busyTabRename` | booleano: una orden que tarda más de `busyTabSeconds` pone su nombre en la pestaña mientras corre. El puesto a mano manda. Necesita `terminalCommandMarks` | `true` |
| `busyTabColor` | booleano: y un color según el tipo de orden, las reglas propias o, si no, por turno. El puesto a mano manda | `true` |
| `busyTabSeconds` | 1–3600: segundos que tarda una orden en contar como larga | `5` |
| `busyTabSecondsLowPower` | 1–3600: lo mismo en el modo de bajo consumo | `10` |
| `busyTabColors` | texto: color de cada tipo de orden, `tipo=color` separados por comas | `logs=blue,server=green,build=orange,install=purple,network=cyan` |
| `busyTabRules` | texto: reglas propias, «principio de la orden=color» separadas por `;` | `""` |
| `busyTabExclude` | texto: programas que duran pero se están usando: solo cambian el nombre, sin color. Separados por comas | `vim,nvim,vi,nano,micro,emacs,hx,less,more,man,htop,top,btop,glances,ssh,mosh,telnet,tmux,screen,zellij,wsl,cmd,powershell,pwsh,bash,zsh,fish,sh,claude,codex,gemini,qwen,opencode,aider,copilot,ollama` |
| `busyDoneMarkSeconds` | 0–3600: segundos que la pestaña enseña que la orden terminó | `8` |
| `busyTabGroup` | booleano: al entrar en una pestaña ocupada, verla junto a las demás en marcha (hasta 4) | `false` |
| `busyTabUngroup` | booleano: sacar de esa vista la que termina, salvo la que se está mirando | `true` |
| `busyTabUngroupSeconds` | 0–3600: segundos que espera antes de sacarla | `5` |
| `commandDoneNotice` | booleano: avisar al terminar una orden larga, con lo que tardó y su código si falló | `true` |
| `commandDoneSeconds` | 1–86400: segundos a partir de los que avisa | `10` |
| `commandDoneSecondsLowPower` | 1–86400: lo mismo en el modo de bajo consumo | `20` |
| `commandDoneOtherTab` | booleano: si termina en otra pestaña, avisarlo en la que se está viendo, con un botón para ir | `true` |
| `commandDoneNoticeSeconds` | 0–3600: segundos que se ve ese aviso. 0: hasta cerrarlo | `12` |
| `commandHistoryMax` | 0–100000: órdenes que recuerda el buscador del historial (en memoria, se pierden al cerrar). 0: ninguna | `10000` |
| `keepActionCommandLine` | booleano: la línea que teclea una acción se queda a la vista (de fábrica se borra, porque la orden ya sale en la cabecera). Vale también para las órdenes internas (`:theme`, `:banner`…): encendido, la orden se queda en su línea detrás del prompt, como una escrita a mano; apagado, se repite atenuada encima de su respuesta | `false` |
| `aiKeyOffer` | booleano, en Windows y en Linux con `secret-tool`: si una IA (Grok, Codex…) acaba al abrirse pidiendo su clave de API, la pestaña ofrece meterla y la guarda cifrada (`environments/ai_keys.rs`) | `true` |
| `agentChat` | booleano: el chat lateral con los agentes de IA (`:chat`, paleta, atajo) | `true` |
| `agentChatAdvisor` | booleano, modo consejero: al fallar una orden, la pestaña ofrece preguntar al agente con la orden y su salida; solo deja la pregunta escrita en el chat, nunca la manda sola. No vale en todas las shells, porque depende de las marcas OSC 133 (`terminalCommandMarks`): sí en PowerShell y bash (Git Bash, WSL con bash); en cmd solo cuando la orden no existe (mensaje 9009 de Windows, `terminal/cmd_failure.rs`); no en zsh, fish ni sh (WSL con zsh, como Kali) salvo que la shell emita las marcas por su cuenta, ni dentro de un REPL (Python, Node…) o una IA de terminal | `true` |
| `agentChatCanEdit` | booleano: el chat deja elegir los modos que editan («Aceptar ediciones», que pasa a ser el de fábrica, y «Auto»). Apagado, solo leen (Manual y Plan) | `false` |
| `agentGuideLanguage` | `en` (de fábrica), `es` o `auto`: el idioma de la guía que WTerminal da a las IA (no el de su respuesta: la guía le dice el idioma del usuario y que conteste en él). En inglés la siguen mejor y gasta menos; `auto` la da en español si la interfaz lo está | `"en"` |
| `agentTabGuide` | booleano: al abrir la pestaña de una IA, su guía de WTerminal, una vez (Claude Code y Codex como instrucciones de arranque; Gemini y Qwen como primer mensaje) | `true` |
| `agentControl` | booleano: las IA que lanza WTerminal pueden manejarlo con `wterminal --ctl` (órdenes internas y acciones del catálogo; lo que cambia el equipo o los ajustes pide permiso; nunca los permisos del chat ni la seguridad). Se aplica al reiniciar | `true` |
| `offerGsudo` | booleano: si hay NSudo y WTerminal no puede abrirlo, un aviso ofrece instalar gsudo | `true` |
| `offerShellAssist` | booleano: si a la pestaña activa le falta su ayudante de sugerencias (Clink, PSReadLine, ble.sh), un aviso ofrece instalarlo | `true` |
| `agentChatGuide` | booleano: con cada pregunta del chat va, oculta, la guía corta de WTerminal para el agente (que proponga sus funciones antes que winget, apt o pip a pelo, y cómo pedir la guía entera con `wterminal --agent-guide`). Ollama no la recibe | `true` |
| `agentChatAllowBypass` | booleano: el chat deja elegir «Omitir permisos» (el agente hace todo sin preguntar, órdenes incluidas). Pide también `agentChatCanEdit`; nunca es el modo de fábrica | `false` |
| `agentChatRemember` | booleano: el chat manda con cada pregunta las últimas 6 vueltas de la conversación, para que el agente la recuerde; «Nueva conversación» la borra | `true` |
| `agentChatMaxOpen` | 1–20: chats abiertos a la vez | `6` |
| `agentChatMaxAttachments` | 1–20: archivos por pregunta | `5` |
| `agentChatAdvisorSend` | booleano: la pregunta del modo consejero se manda sola; apagado, se deja escrita | `false` |
| `agentChatHistory` | booleano: los chats se guardan en el historial y se pueden volver a abrir | `true` |
| `agentChatRestore` | booleano: al abrir el chat vuelven las pestañas de la última vez | `true` |
| `agentChatNativeSessions` | booleano: Claude Code y Codex retoman su propia sesión: cada pregunta manda solo lo nuevo. Pide `agentChatRemember` | `true` |
| `agentChatAutoTitle` | booleano: el agente pone el título del chat; gasta una pregunta más | `false` |
| `agentChatShowResumed` | booleano: marca discreta en las respuestas que retoman la sesión | `true` |
| `agentChatPinHelp` | booleano: el chat de ayuda, fijado arriba del historial | `true` |
| `agentChatForgetNative` | booleano: al borrar un chat, borrar también su sesión de Claude Code o Codex | `false` |
| `agentChatCleanup` | booleano: borrar solos los chats sin usar, salvo los abiertos y los fijados | `false` |
| `agentChatCleanupDays` | 1–3650: días sin usarse para borrarlos | `90` |
| `agentChatHelpMaxDays` | 0–3650: empezar otro chat de ayuda pasados estos días. 0: nunca | `0` |
| `agentChatHelpMaxMessages` | 0–10000: lo mismo por mensajes. 0: nunca | `0` |
| `showAgentChatButton` | booleano: el botón ✦ al final de la fila de pestañas, que abre y cierra el chat de agentes (sin él, `:chat`, la paleta o su atajo) | `true` |
| `terminalScrollSensitivity` | 1–10 | `3` |
| `copyOnSelect` | booleano: al soltar el ratón, lo seleccionado va al portapapeles (la selección sigue marcada). Casilla en Terminal y `:terminal copy-on-select on/off` | `true` |
| `terminalMenuHidden` | texto: las opciones del menú del clic derecho que NO salen, separadas por comas, entre `copy`, `cut`, `delete`, `paste`, `selectAll`, `search`, `clear`, `saveOutput`, `copyLastOutput`, `settings`, `openDirectory` (`TERMINAL_MENU_ITEMS`, igual en `preferences.rs` y `terminal-menu.ts`). Una opción nueva sale sola. Si se ocultan todas, el clic derecho no abre nada. Casillas en Terminal › «Opciones del menú del clic derecho» | `selectAll,clear` |
| `terminalRightClick` | `menu`, `paste` (pegar, como las consolas de Windows) o `copyPaste` (copiar si hay selección y si no pegar, como Windows Terminal). Con Mayús, siempre el menú | `menu` |
| `terminalPadding` | 4–24 | `10` |
| `terminalScrollback` | 1000–100000. Con presupuesto de memoria (`scrollbackForColumns`, unos 20M celdas ≈ 240 MB): xterm guarda cada fila al ancho de la rejilla, así que con la reserva horizontal por encima de 2048 columnas se conservan menos líneas (5120 a 4096, 1280 a 16384, nunca menos de 500). Se fija antes de cada cambio de ancho, que tiene a la vez el búfer viejo y el nuevo | `10000` |
| `fastfetchColor` | `#rrggbb`: color de la información del sistema | `#b8bec6` |
| `terminalCursorColor` | `#rrggbb`: color del cursor | `#b8bec6` |
| `uiFontFamily` | `terminal` (la misma letra que la terminal) o `system` (la del sistema: Segoe UI en Windows). Variable `--ui-font` | `terminal` |
| `uiDensity` | `comfortable`, `compact`: separaciones y margen mínimo de cada control respecto al borde de su panel (`--space-min`: 8 px en cómoda, 4 px en compacta, nunca 0) | `comfortable` |
| `uiScale` | 80–500 (%), escrito en un cuadro numérico (se aplica con Intro o al salir de él): tamaño de barra, pestañas, explorador, avisos, paleta y contenido de los paneles; las casillas de terminal no se escalan. Por encima del 200 % se aplica como mucho lo que deja la interfaz en 480 px de ancho (`effectiveUiScale`) y Ajustes lo avisa. Si la ventana tiene menos de 420 px de alto en esa escala (al 200 %, menos de 840; al 100 %, casi la ventana mínima), cada panel se desplaza entero, con su cabecera y su pie, y no se redimensiona con el ratón. Con la barra estrecha (640 px de CSS o menos: una ventana pequeña o el 137 % en una de 800), Proyectos, Biblioteca, Dependencias y Ajustes pasan a icono, con su nombre en un aviso propio que sale enseguida bajo el botón al pasar el ratón o llegar con el teclado (`data-tip`; lo llevan también ⟳ y el de idioma), y el selector de entorno ocupa el sitio que dejan. Lo comprueba `test:toolbar-layout`. Atajos `Ctrl+Alt+=`, `Ctrl+Alt+-` (pasos de 10), `Ctrl+Alt+0` y paleta | `100` |
| `githubSessionMode` | `onExhausted`, `always`, `never`: cuándo usar la sesión de `gh` en Explorar GitHub | `onExhausted` |
| `suggestRepositoryImport` | booleano: sugerir importar el repositorio de GitHub de la carpeta de una pestaña | `true` |
| `externalControl` | booleano: otros programas (el Explorador, el sistema, `wterminal open`) abren pestañas en la ventana abierta por su tubería de control. Apagado, la tubería contesta `disabled` y cada petición abre su propia ventana | `true` |
| `externalOpenTarget` | `tab` (pestaña nueva en la ventana abierta) o `window` (ventana nueva): dónde cae lo que se abre desde fuera sin `--window` | `tab` |
| `associationEditor` | orden del verbo «Abrir con WTerminal» de los scripts, con `{file}` (la ruta, citada para la shell); hasta 400 caracteres, una línea. Vacía: solo una pestaña en su carpeta | `""` |
| `scriptRunCommands` | cómo ejecuta «Ejecutar en WTerminal» las extensiones que WTerminal no conoce o que se quieren de otra forma: una línea `ext=orden {file}` por extensión, por ejemplo `mysh=mysh {file}` (hasta 32; las que no se entienden se descartan) | `""` |
| `lowPowerMode` | booleano: modo de bajo consumo. La precarga del catálogo de Dependencias no se hace al arrancar (se construye al abrir el panel), la comprobación de actualizaciones de los programas espera dos minutos y las sondas de ecosistema van de una en una. Se aplica en el siguiente arranque | `false` |
| `probeLowPriority` | booleano: las sondas de detección (versiones de lenguajes, IA, gestores de paquetes, WinGet) corren con prioridad baja para ceder el paso a las pestañas. Solo las sondas (`run_with_timeout` y `output_text_probe`), nunca los programas que abre el usuario. Casilla: General › «Detectar entornos con prioridad baja» | `true` |
| `probeMaxParallel` | número de 0 a 64: cuántas sondas corren a la vez. 0 es automático (`process::probe_parallel_limit`): una con el modo de bajo consumo y, si no, la mitad de los hilos de la CPU. El límite se lee en cada sonda: un cambio vale sin reiniciar. Su plazo cuenta desde que le toca, no desde la cola. Lo que pide el usuario (Mi GitHub, Git de Proyectos, la sugerencia de importar) no hace cola (`process::interactive`). Va con la prioridad baja: sola, con la CPU ocupada en un equipo de 2 núcleos, la detección casi no avanzaba (por eso `configure_background_command` deja la prioridad normal al resto de procesos ocultos) | `0` |
| `lowPowerSuggest` | booleano: sugerir abajo el modo de bajo consumo cuando el equipo tiene 2 hilos de CPU o menos, menos de 8 GB de memoria, o la primera pestaña tarda más de 8 s en dar el prompt (una vez por sesión; «No volver a sugerir» lo apaga). Casilla: General › «Sugerir el modo de bajo consumo» | `true` |
| `checkUpdatesOnStartup` | booleano: buscar una versión nueva de WTerminal en GitHub al arrancar ([Privacidad y red](privacidad-y-red.md#11-privacidad-y-red)) | `true` |
| `checkProjectUpdatesOnStartup` | booleano: al arrancar, mirar si las releases descargadas de tus proyectos de GitHub tienen versión nueva y si tus clones tienen commits nuevos (`git ls-remote`). Solo avisa | `true` |
| `checkPackageUpdatesOnStartup` | booleano: preguntar al arrancar, en paralelo y sin instalar nada, a todos los orígenes de programas del equipo (WinGet, Microsoft Store, Chocolatey, Scoop, npm, pip, rustup, cargo; en Linux el gestor de la distro, AUR, Flatpak y Snap; en macOS Homebrew y la Mac App Store) | `true` |
| `packageUpdateMutedSources` | texto: orígenes de los que **no** avisa el aviso de actualizaciones de programas, ids separados por comas (`winget`, `msstore`, `choco`, `scoop`, `npm`, `pip`, `rustup`, `cargo`…; en Linux y macOS los suyos). A esos ni se les pregunta al arrancar. Se elige con casillas en Ajustes › Aplicación o con «No avisar de X» en el propio aviso | `""` (avisa de todos) |
| `packageUpdateAllSkip` | texto: orígenes que «Actualizar todo (todos los orígenes)» se salta, los mismos ids separados por comas. Su botón propio sigue funcionando. Se elige con casillas en Ajustes › Aplicación | `""` |
| `packageUpdateReminderHours` | 0–720: horas que «Más tarde» calla el aviso de programas y el de proyectos si no cambia lo pendiente. 0: hasta volver a abrir WTerminal | `24` |
| `lowDiskWarnGb` | 0–500: con menos de estos GB libres en el disco del sistema, las acciones que actualizan todo un origen piden confirmación. 0: nunca | `5` |
| `webview2Missing` | `ask`, `download`, `never`: qué hace el arranque de Windows si falta WebView2 | `ask` |
| `showSystemBanner` | booleano | `true` |
| `bannerHiddenItems` | lista de campos, guardada siempre en el orden del banner: ocultar y volver a mostrar un campo deja el ajuste como estaba | `host,kernel,environment,motherboard,gpu,storage,datetime` (**Solo esencial**, 5–8 líneas) |
| `bannerImage` | booleano: imagen a la izquierda del banner | `true` |
| `bannerImageColumns` | 8–40: columnas de la imagen (más 2 de separación) | `20` |
| `bannerImagePath` | ruta absoluta de una imagen propia; vacío = logo de la app | `""` |
| `handoffBanner` | booleano: el banner también en las consolas que Windows traspasa a WTerminal cuando es la terminal predeterminada | `true` |
| `scriptsHereDepth` | 0–10 | `3` |
| `autoStartDocker` | booleano | `false` |
| `exclusiveAccordionGroups` | booleano | `true` |
| `autoOpenFirstGroup` | booleano | `false` |
| `fileManagerId` | gestor de archivos con el que se abren las carpetas (`nautilus`, `dolphin`, `thunar`, `nemo`, `caja`, `pcmanfm`…). Se elige en Ajustes › Aplicación si hay más de uno, o con ★ en el Explorador | `""` (el del sistema) |
| `viewportCols` | 20–1000 | `80` |
| `viewportRows` | 5–500 | `24` |
| `defaultScriptEnvironmentId` | id de entorno | `""` (automático) |
| `shellAssistSuggestionColor`, `shellAssistCommandColor`, `shellAssistArgumentColor`, `shellAssistErrorColor` | `#rrggbb` o vacío (el de cada herramienta) | `""` |
| `shellAssistSuggestionItalic` | booleano | `false` |
| `shellAssistSyntax` | booleano: colorear órdenes y argumentos | `true` |
| `shellAssistListView` | booleano: predicciones en lista en PowerShell (sin PSReadLine 2.2+ no hace nada) | `true` |
| `toolchainStoreEnabled` | booleano: carpeta propia `entornos` | `true` |
| `toolchainStoreDir` | ruta absoluta o vacía (la de fábrica) | `""` |
| `toolchainStoreDownloads`, `toolchainStoreAiModels` | booleanos: categorías activas de la carpeta propia | `true` |
| `toolchainStoreTools`, `toolchainStoreReplHistory` | booleanos: herramientas nuevas (con sus `bin` en el PATH) e historial de los REPL en la carpeta propia | `true` |
| `toolchainStoreToolchains` | booleano: toolchains completas (rustup, cargo, GOPATH, Gradle, .NET, Android) en la carpeta propia, solo si no estaban instaladas | `true` |
| `clearReprintBanner` | booleano: `clear`/`cls` vuelve a pintar el mismo banner (fastfetch) tras limpiar la pantalla | `true` |
| `showDependenciesPanel` | booleano: botón de Entorno y dependencias en la barra | `true` |
| `showProjectsPanel` | booleano: botón de Proyectos en la barra | `true` |
| `showScriptsPanel` | booleano: botón de la Biblioteca en la barra | `true` |
| `ltoolsEnabled` | booleano: integración experimental de LTools en la Biblioteca | `false` |
| `showExplorerPanel` | booleano: explorador de archivos lateral | `true` |
| `showTabBar` | booleano: fila de pestañas | `true` |
| `showEnvironmentSelector` | booleano: selector de entorno de la barra | `true` |
| `showRefreshButton` | booleano: botón ⟳ de volver a detectar entornos | `true` |
| `showLanguageButton` | booleano: botón de idioma de la barra | `true` |
| `terminalOnlyMode` | booleano: modo de pantalla limpia: solo la terminal, sin barras (se sale con su atajo o `:settings`) | `false` |
| `showTerminalOnlyGuide` | booleano: la guía del modo de pantalla limpia con su atajo de salida; su «No volver a mostrar» la apaga y se vuelve a encender con su casilla («Guía visible en pantalla limpia») o desde Ajustes › Aplicación | `true` |
| `showFirstSteps` | booleano: la guía de primeros pasos sale al arrancar; terminarla o saltarla lo apaga | `true` |
| `startMaximized` | booleano: la ventana arranca maximizada | `false` |
| `startAsAdmin` | booleano: solo Windows: al arrancar sin permisos de administrador, se relanza con el UAC; si se cancela, sigue sin elevar | `false` |
| `manualAliasesText` | texto: alias propios, uno por línea (`nombre=orden`) | `""` |
| `favoriteReplIds` | ids de REPL separados por comas que salen arriba en el selector | `""` |
| `hiddenEnvironmentIds` | ids de entorno separados por comas que no salen en el selector | `""` |
| `shortcutCommandPalette` | atajo: Abrir la paleta de comandos (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Shift+P` |
| `shortcutNewTab` | atajo: Nueva pestaña (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Shift+T` |
| `shortcutNextTab` | atajo: Pestaña siguiente (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Tab` |
| `shortcutPreviousTab` | atajo: Pestaña anterior (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Shift+Tab` |
| `shortcutCyclePanes` | atajo: Dividir terminales (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Shift+Backslash` |
| `shortcutToggleExplorer` | atajo: Mostrar explorador (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Shift+E` |
| `shortcutToggleTerminalOnly` | atajo: Modo terminal limpia (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Shift+M` |
| `shortcutPaneLeft` | atajo: Foco a la izquierda (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Alt+ArrowLeft` |
| `shortcutPaneRight` | atajo: Foco a la derecha (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Alt+ArrowRight` |
| `shortcutPaneUp` | atajo: Foco arriba (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Alt+ArrowUp` |
| `shortcutPaneDown` | atajo: Foco abajo (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Alt+ArrowDown` |
| `shortcutOpenSettings` | atajo: Abrir ajustes (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Comma` |
| `shortcutOpenProjects` | atajo: Abrir proyectos (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `""` |
| `shortcutOpenScripts` | atajo: Abrir biblioteca (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `""` |
| `shortcutOpenDependencies` | atajo: Abrir entorno y dependencias (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `""` |
| `shortcutClosePanel` | atajo: Cerrar panel (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `""` |
| `shortcutRefreshEnvironments` | atajo: Volver a detectar entornos (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `""` |
| `shortcutExplorerFollow` | atajo: Seguir la ruta de la terminal (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `""` |
| `shortcutExplorerCd` | atajo: Llevar la terminal a esta carpeta (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `""` |
| `shortcutClearTerminal` | atajo: Limpiar terminal (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `""` |
| `shortcutSearchTerminal` | atajo: Buscar en el historial de la terminal (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Shift+F` |
| `shortcutSearchHistory` | atajo: Buscar en las órdenes escritas (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Shift+R` |
| `shortcutPreviousCommand` | atajo: Ir a la orden anterior (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Shift+ArrowUp` |
| `shortcutNextCommand` | atajo: Ir a la orden siguiente (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Shift+ArrowDown` |
| `shortcutUiScaleUp` | atajo: Aumentar el tamaño de la interfaz (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Alt+Equal` |
| `shortcutUiScaleDown` | atajo: Reducir el tamaño de la interfaz (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Alt+Minus` |
| `shortcutUiScaleReset` | atajo: Tamaño de la interfaz al 100 % (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Alt+0` |
| `shortcutOpenSystemExplorer` | atajo: Abrir en el explorador del sistema (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `""` |
| `shortcutCloseTab` | atajo: Cerrar la pestaña (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Shift+W` |
| `shortcutRenameTab` | atajo: Renombrar la pestaña (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `""` |
| `shortcutCopyLastOutput` | atajo: Copiar la salida de la última orden (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `""` |
| `shortcutSaveTerminalOutput` | atajo: Guardar la salida en un archivo (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `""` |
| `shortcutTerminalFontUp` | atajo: Agrandar la letra de la terminal (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Equal` |
| `shortcutTerminalFontDown` | atajo: Achicar la letra de la terminal (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Minus` |
| `shortcutTerminalFontReset` | atajo: Letra de la terminal a su tamaño de fábrica (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+0` |
| `shortcutToggleAgentChat` | atajo: Mostrar u ocultar el chat de agentes (vacío = sin tecla; ver [Atajos de teclado](../atajos/README.md#atajos-de-teclado)) | `Ctrl+Shift+A` |
| `shortcutGoToTab` | atajo: Ir a la pestaña 1; con los mismos modificadores, 2…9 van a las pestañas 2 a 9 y 0 a la 10 (vacío = sin tecla) | `Ctrl+Shift+1` |
| `uiBackgroundColor` | `#rrggbb`: fondo de la interfaz (lo rellena el tema; se puede retocar) | `#080808` |
| `uiSurfaceColor` | `#rrggbb`: superficie de paneles y barras | `#191919` |
| `uiSurfaceAltColor` | `#rrggbb`: superficie alternativa (filas, cajas) | `#111111` |
| `uiBorderColor` | `#rrggbb`: bordes | `#3b3d40` |
| `uiTextColor` | `#rrggbb`: texto | `#d7d7d7` |
| `uiMutedColor` | `#rrggbb`: texto secundario | `#8b8e92` |
| `accentSoftColor` | `#rrggbb`: fondo de lo activo (pestaña, botón o tema elegidos) | `#34383d` |
| `uiDangerColor` | `#rrggbb`: errores | `#e06c75` |
| `uiWarningColor` | `#rrggbb`: avisos | `#e5c07b` |
| `uiSuccessColor` | `#rrggbb`: correcto | `#4ec9b0` |
| `uiFavoriteColor` | `#rrggbb`: favoritos | `#f2c94c` |
| `uiOnlineColor` | `#rrggbb`: «disponible» | `#54d6b0` |
| `terminalSelectionColor` | `#rrggbb`: fondo de la selección en la terminal | `#4b5056` |
| `suggestMissingTools` | booleano: si una orden no existe y WTerminal sabe instalarla, un aviso abajo lo ofrece (nunca instala solo); su «No volver a mostrar» lo apaga. Si lo que falta lo pide un panel (clonar sin Git, entrar en GitHub sin `gh`), sale un popup con «Sí» (instala en una pestaña, a la vista), «No», «Más tarde» (no vuelve en esta sesión) y «No volver a mostrar» (`MissingToolDialog.svelte`). Casilla: Terminal › «Ofrecer instalar las órdenes que faltan» | `true` |
| `autoDetectAfterInstall` | booleano: al terminar una instalación lanzada desde la app (Entorno y dependencias, el popup o el aviso), se vuelve a detectar esa herramienta y los entornos, sin tener que pulsar «Detectar» | `true` |
| `checkWslVirtualization` | booleano, solo Windows: al abrir una pestaña de WSL, avisa si algo impide virtualizar (la plataforma de máquina virtual activada sin virtualización por hardware, o una distro WSL2 sin la plataforma); su «No volver a mostrar» lo apaga ([Avisos](avisos.md)) | `true` |
| `offerPortableProfile` | booleano: si hay ajustes propios y ningún perfil en `<carpeta propia>/configuracion/perfiles`, un aviso sugiere guardar uno ([Perfiles portables](../perfiles-y-plugins/perfiles-portables.md#1-perfiles-portables)) | `true` |
| `offerProfileUpdate` | booleano: al cerrar Ajustes con cambios, si ya hay un perfil, un aviso ofrece guardarlos en él o en uno nuevo ([Perfiles portables](../perfiles-y-plugins/perfiles-portables.md#13-guardar-los-ajustes-que-cambias-21-11)) | `true` |
| `profileAutoSave` | booleano: cada cambio de ajustes se guarda solo en un perfil automático fijo de la carpeta de los perfiles | `true` |
| `profileParts` | texto: las partes que guarda un perfil, separadas por comas, de `settings`, `plugins`, `programs`, `projects` y `library`; nunca queda vacío ([qué guarda un perfil, por partes](../perfiles-y-plugins/perfiles-portables.md#15-qué-guarda-un-perfil-por-partes-20-12)) | `"settings,plugins,programs,projects,library"` |
| `profileSettingsKeys` | texto: de los ajustes, solo estas claves (las de los apartados elegidos); vacío = todos | `""` |
| `toolchainStorePrograms` | booleano: categoría «Programas» (WinGet con `--location`) dentro de la carpeta propia | `true` |
| `toolchainStoreProjects` | booleano: categoría «Proyectos de GitHub» dentro de la carpeta propia | `false` |
| `toolchainStoreConfig` | booleano: categoría «Configuración» (REPL como IPython y Jupyter, y los perfiles portables en `configuracion/perfiles`) | `true` |
| `toolchainStorePlugins` | booleano: categoría «Plugins» de las shells (caché de starship y el perfil de Clink propio) | `true` |
| `toolchainStoreCategoryDirs` | texto: carpeta propia de cada categoría, `categoría=carpeta` por línea; las que no salen van en la carpeta propia | `""` |
| `toolchainStoreDisabled` | ids de entradas apagadas una a una (separados por comas) aunque su categoría siga activa | `""` |
| `regenerableAutoClean` | booleano: limpiar solo, cada cierto tiempo, los archivos que se pueden volver a generar | `false` |
| `regenerableAutoCleanDays` | 1–365: cada cuántos días | `30` |
| `regenerableCleanCaches` | booleano: esa limpieza incluye las cachés de la carpeta propia | `true` |
| `regenerableCleanDownloads` | booleano: … las descargas del panel | `true` |
| `regenerableCleanDetection` | booleano: … la caché de detección | `true` |
| `regenerableCleanLogs` | booleano: … la copia rotada del registro | `true` |
| `shellAssist` | booleano: sugerencias del historial y colores en la línea de órdenes (Clink, PSReadLine, ble.sh o plugins de zsh) si están instalados | `true` |
| `shellAssistCmd` | booleano: lo mismo, solo en cmd (Clink) | `true` |
| `shellAssistPowershell` | booleano: lo mismo, solo en PowerShell (PSReadLine) | `true` |
| `shellAssistBash` | booleano: lo mismo, solo en bash (ble.sh) | `true` |
| `shellAssistZsh` | booleano: lo mismo, solo en zsh (sus plugins) | `true` |

---

[← Metadatos del paquete](metadatos-del-paquete.md) · [Temas →](temas.md)
