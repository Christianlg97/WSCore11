# `tests/e2e/smoke.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `tests/e2e/smoke.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Orquestador WebDriver sobre el binario indicado por `E2E_BINARY`; produce JSON, capturas y vídeo.

*JavaScript (Node) · 24250 líneas · lo ejecuta `npm run e2e`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `wsl1Distros` | función | Ronda sin WSL (17-11: la VM se quedó sin hipervisor y Romen decidió no probar WSL en esa build): E2E_SKIP_WSL=1 deja fuera todas las distros de WSL, como en un equipo que no lo tiene. Las demás shells se prueban igual y el informe lo apunta (`environment-probe-skipped` con el motivo). 23-12 (Romen: «quitar las pruebas de wsl1, y advertir que pasa con ellas y por qué, ponerlas en una suite a parte»): una distro en WSL1 también deja fuera WSL salvo con E2E_ALLOW_WSL1=1 (la suite opcional `wsl1`). En la VM de pruebas, el controlador de WSL1 (LXCORE.SYS 10.0.26100.8521) tumbó Windows siete veces en dos días con un pantallazo azul KMODE_EXCEPTION_NOT_HANDLED (0x1E, c0000005 en LXCORE+0x8dd7d, proceso «dash»), siempre mientras los E2E abrían pestañas y REPL de Ubuntu. El minidump del 22-12 lo confirma. Con la distro en WSL2, que no usa LXCORE, no se ha vuelto a caer. |
| `resolveTauriDriver` | función | npm/build shells on Windows do not always inherit the Cargo bin directory. Resolve the installed driver from Cargo's bin (CARGO_HOME, then the standard per-user location) before falling back to PATH, so an E2E run is reproducible from a clean terminal. 28-11: with CARGO_HOME in WTerminal's own folder, `cargo install tauri-driver` left it there and the E2E looked only in ~/.cargo/bin (ENOENT). |
| `windowsFeatureAlreadyEnabled` | función | `true` si Windows dice que la característica de esa acción ya está activada. Sin administrador. |
| `applicationProcessIds` | función | tauri-driver puede dejar la aplicación nativa desacoplada de su árbol de procesos. `tasklist` es inmediato y no abre PowerShell visible; el conjunto inicial de PID evita tocar una WTerminal que el usuario ya tuviera abierta. |
| `writeAdminCompatValue` | función | — |
| `adminCompatEnabled` | función | — |
| `temporaryFolder` | función | — |
| `windowsElevationIsSilent` | función | ¿Eleva Windows sin preguntar en este equipo? Lee la directiva de UAC y si el usuario es del grupo Administradores (aunque su token esté filtrado). Solo lee: no cambia nada del sistema. |
| `bridgeWebView2DevToolsActivePort` | función | Algunas versiones de WebView2 escriben DevToolsActivePort dentro de <UDF>\EBWebView, pero EdgeDriver sigue buscándolo en <UDF>. Mientras se crea la sesión reflejamos el archivo en la ubicación que espera el driver. No se modifica el perfil real y ambos archivos desaparecen con la UDF temporal. |
| `resetWebViewDevToolsPort` | función | Antes de reintentar la sesión: un DevToolsActivePort del intento fallido haría que EdgeDriver se conectara a un puerto muerto. El perfil temporal propio se vacía entero; uno fijado por E2E_WEBVIEW2_USER_DATA_FOLDER no se toca salvo esos dos archivos. |
| `webDriverSessionNotCreated` | función | Builds 96 («chrome not reachable») y 97 («DevToolsActivePort file doesn't exist»): una vez de cada ~140 arranques EdgeDriver no llega a conectar con el WebView2, la sesión no se crea y la prueba ni empieza. En Windows se reintenta una sola vez, tras cerrar la app que dejó el intento: si la app de verdad no arranca, el segundo intento falla igual y el error se ve. E2E_SIMULATE_SESSION_NOT_CREATED=1 simula el primer fallo para probarlo. |
| `createWebDriverSession` | función | — |
| `printLinesCommand` | función | Escribe `lines` en un archivo temporal y devuelve la orden que las imprime desde la shell de la pestaña. En Windows es `type` sobre un .txt CRLF: es interno de cmd (y alias de Get-Content en PowerShell) y no arranca otro proceso. Con `powershell.exe -File`, el arranque de Windows PowerShell pasó de 15 s mientras la VM de WSL se apagaba o volvía a arrancar, y la prueba no vio ninguna línea (builds 105 y 107). La prueba mide el reflow de xterm, no lo que tarda en arrancar otra shell. |
| `pauseWindowVideo` | función | — |
| `resumeWindowVideo` | función | — |
| `pngDimensions` | función | — |
| `startNativeWindowPrelude` | función | — |
| `stopNativeWindowPrelude` | función | — |
| `startDesktopVideo` | función | — |
| `resolveFfmpeg` | función | Winget puede añadir el alias de ffmpeg a WindowsApps sin actualizar el entorno del proceso Node que ya estaba abierto. Resolver también el binario instalado en el almacén evita que una instalación correcta se reporte como ausente hasta reiniciar la terminal. |
| `stopDesktopVideo` | función | — |
| `extendVideoThroughE2eTeardown` | función | El cierre del driver y del proceso aislado puede tardar mientras Windows libera WebView2. No hay una interacción nueva que grabar durante ese teardown. No rellenar ese intervalo clonando el último frame: hacerlo convierte una espera de limpieza en una falsa congelación y hace parecer que se perdieron minutos de vídeo. El informe conserva la brecha real. |
| `hideWebView2DiagnosticWindows` | función | — |
| `startDiagnosticWindowHider` | función | — |
| `setRunnerConsoleVisible` | función | — |
| `recordEvent` | función | — |
| `buildTimingReport` | función | — |
| `markPhase` | función | — |
| `request` | función | — |
| `controlStyleOutliers` | función | Las comprobaciones DOM confirman el estado lógico, pero no detectan una trama parcialmente repintada en xterm. Guardamos capturas PNG en los puntos de transición que históricamente daban problemas y las enlazamos al informe para poder inspeccionarlas después de una ejecución real. Controles que desentonan en lo que se ve: con el aspecto de fábrica del navegador, o un botón de texto distinto de los de su misma fila. El botón de importar perfil .ps1 llevaba así varias versiones y ninguna prueba lo miraba (26-12). Se revisa en cada captura y, si hay alguno, la pasada falla. |
| `captureScreenshot` | función | — |
| `recordVideoVisualCheckpoint` | función | — |
| `verifyCompactSettingsFooterLayout` | función | — |
| `waitForDriver` | función | — |
| `processGroupExists` | función | — |
| `processGroupMembers` | función | — |
| `processGroupHasLiveProcess` | función | — |
| `stopApplicationProcessTree` | función | — |
| `stopDriverProcessTree` | función | — |
| `find` | función | — |
| `findAll` | función | — |
| `findAllWithin` | función | — |
| `parentOf` | función | — |
| `scrollIntoView` | función | — |
| `clickInView` | función | — |
| `focusTerminal` | función | — |
| `pointerClickInView` | función | — |
| `attribute` | función | — |
| `property` | función | — |
| `setSelectValue` | función | — |
| `loadLocaleCatalog` | función | — |
| `readLanguageAnchors` | función | — |
| `installPageErrorCollector` | función | Recoge en la página los errores no capturados (también las promesas rechazadas de un `void saveDraft()`), para explicar un guardado atascado. |
| `waitForSettingsAutosave` | función | — |
| `toggleCheckboxAndWait` | función | — |
| `assertLanguageAnchors` | función | — |
| `exerciseLanguageSweep` | función | Barrido de idiomas (13-12, Romen: «veria logico hacerla en todos los idiomas»): pone cada idioma del selector, recorre todas las pestañas de Ajustes (y sus subpestañas) y la barra de la ventana, y busca lo que se quedó sin traducir: textos del catálogo español en otro idioma, palabras en «-ción» fuera del español, claves del catálogo a la vista y marcadores «{nombre}» sin rellenar. La terminal (xterm) no cuenta: es de la shell. |
| `exerciseLanguageSwitch` | función | — |
| `textOf` | función | — |
| `contentGeometry` | función | — |
| `waitUntil` | función | — |
| `findWhenReady` | función | — |
| `settingsTabOf` | función | — |
| `openSettingsTabOf` | función | Si `css` es un control de Ajustes y su pestaña no es la abierta, la abre. |
| `click` | función | Un pie sticky (el de Ajustes con «Guardar») puede tapar un control que sigue dentro de la ventana: WebDriver lo da por visible, no desplaza nada y el clic se lo lleva el pie («element click intercepted»). Una persona desplazaría hasta verlo: se centra en su scroll y se pulsa una vez más. Si algo lo sigue tapando (un diálogo encima), el error se mantiene. |
| `clickWhenReady` | función | Svelte puede rehacer un nodo entre que se localiza y se pulsa (un panel aún montándose o un estado nuevo que vuelve a pintar la lista). WebDriver responde entonces «stale element reference» y el clic no llegó a ocurrir: se vuelve a localizar por el mismo selector y se pulsa de nuevo. |
| `clickByPointerActions` | función | — |
| `clickPaneControl` | función | Svelte puede reemplazar el botón de división al recomponer la tira de pestañas después de crear/cerrar una terminal. Reubicar el nodo justo antes de cada gesto evita que WebKitGTK/tauri-driver conserve una referencia DOM obsoleta durante una transición de paneles. |
| `doubleClick` | función | Reproduce el doble clic de un ratón sobre el nodo real, no dos llamadas DOM a `.click()`. Las dos pulsaciones pasan por el protocolo WebDriver y permiten detectar si el primer clic desmonta el elemento antes de que el segundo llegue a su destino. |
| `exerciseExplorerDoubleClick` | función | Comprueba la interacción específica del Explorador que antes no tenía cobertura E2E: un doble clic real sobre una carpeta no debe saltar dos niveles ni reutilizar el nodo que Svelte acaba de desmontar. |
| `createTabAndCloseImmediately` | función | Reproduce dos intenciones humanas consecutivas sin dejar que WebDriver conserve una referencia a un nodo que Svelte puede actualizar entre ambas. Los dos `click()` atraviesan los manejadores reales de la interfaz; solo se agrupan en una misma tarea del navegador para garantizar que "inmediatamente" describe a la aplicación y no el tiempo de ida y vuelta del driver. |
| `closeEnvironmentMenu` | función | — |
| `sendWindowShortcut` | función | — |
| `dispatchAppShortcut` | función | — |
| `hyprlandActiveWindow` | función | — |
| `prepareWindowManagerForResize` | función | — |
| `waitForHyprlandState` | función | — |
| `exerciseWindowManagerStates` | función | — |
| `waitForPaneStartup` | función | Espera a que el panel termine su arranque visual (`startupReady`). Para shells lentas en frío, antes de que `sendTerminalKeys` aplique su margen general. |
| `exerciseStartupInput` | función | Una pestaña nueva acepta teclas en cuanto enseña su prompt: en cualquier idioma, con filas del banner ocultas y en una carpeta que se llame como la app. Reconocer mal el banner retenía el teclado hasta el seguro de 35 s. |
| `sendTerminalKeys` | función | — |
| `sendTerminalLine` | función | — |
| `assertPromptReadyForInput` | función | — |
| `sendLineAndAssertPrompt` | función | — |
| `sendTerminalInternalLine` | función | — |
| `probeInternalCommandInput` | función | — |
| `activeTerminalRowSnapshot` | función | — |
| `terminalOutputRefreshSnapshot` | función | — |
| `terminalRowSnapshot` | función | — |
| `assertVisiblePanesKeepCommandEcho` | función | — |
| `detachedCommandEchoes` | función | — |
| `assertNoDetachedCommandEcho` | función | — |
| `terminalHorizontalSnapshot` | función | — |
| `visibleHorizontalTextAtEnd` | función | Lleva la barra al extremo (o a la fracción `move` del recorrido) y mide lo que se ve; con `move: false` solo mide. |
| `missingTailNumbers` | función | Busca los números `tailStart..upper` en orden dentro del texto visible y devuelve los que faltan. |
| `visibleHorizontalTextAtFinalRowEnd` | función | Cuando una salida más ancha que la rejilla se parte en varias filas, la última fila (la que acaba en el número final) puede ser más corta que una anterior. El tope derecho del scroll enseña entonces el final de la fila más ancha, que es lo correcto, y el último número queda a la izquierda de la vista. Esta medida desplaza hasta el final de esa última fila y devuelve lo que se ve de ella. `shorterThanWidest` solo es cierto si de verdad hay otra fila que llega más a la derecha: si no, el número final tenía que verse en el tope y su ausencia es un corte real. |
| `progressCommand` | función | Simula la salida de un instalador sin ejecutar ningún gestor de paquetes. Las actualizaciones reales suelen pintar varias fases sobre la misma fila usando `\r`; la barra larga se genera dentro de la shell para que el propio comando no sea la línea que provoque el desbordamiento. |
| `progressClearCommand` | función | — |
| `waitForProgressMarker` | función | — |
| `exerciseProgressOutputLayout` | función | — |
| `openFreshTab` | función | Comprueba una línea horizontal larga con tokens numerados. Las barras de progreso cubren el ancho, pero no detectan un hueco en mitad de una salida arbitraria; esta sonda exige que el primer, último y todos los números sigan presentes después de reducir y recuperar la ventana. |
| `exerciseHorizontalReadingHold` | función | Lo que el usuario deja a la vista con la barra horizontal sigue ahí. Build 31 (27-12): la app vuelve a medir la salida hasta 4 s después y, según el instante, devolvía la vista a la izquierda (4 de 8 veces) o la dejaba en blanco, pasado el texto (2 de 8). Por eso se desplaza a distintos momentos. A mitad, además, un gesto que caía justo tras una recolocación de la app se tomaba por suyo y se deshacía. |
| `exerciseHorizontalGestureDuringFit` | función | El gesto justo entre un recálculo de columnas y su recolocación, que dura dos fotogramas: con esperas sueltas solo salía a veces (27-12, 2 de 9). La página mueve la barra nada más colocarla la app. |
| `exerciseHorizontalTypingSteady` | función | Con líneas anchas a la vista, escribir una orden corta no mueve nada: la primera columna no se corta. Una grabadora dentro de la página mira cada fotograma: una captura suelta casi nunca lo pilla. Se teclea sin el clic de `sendTerminalLine`: ese clic del controlador de WebDriver centra la rejilla, más ancha que la ventana, y mueve la vista 3 píxeles por su cuenta. |
| `exerciseHorizontalSequenceIntegrity` | función | — |
| `exerciseSettingsVisualAudit` | función | Recorre el panel de Ajustes completo y comprueba la geometría fija de su cabecera mientras el contenido sube y baja. El E2E de dependencias no debe afirmar cobertura visual de toda la aplicación sin pasar por esta ruta. |
| `exerciseLongCommandInputIntegrity` | función | — |
| `exercisePaneVisualAudit` | función | — |
| `exerciseComprehensiveVisualAudit` | función | — |
| `normalizedTerminalText` | función | — |
| `helpLineFound` | función | — |
| `scanTerminalScrollbackForHelp` | función | — |
| `assertTerminalFragmentsIntact` | función | — |
| `assertLongHelpLineIntact` | función | — |
| `assertClearKeepsInputOnPromptRow` | función | `clear` debe borrar pantalla e historial sin desincronizar el cursor visual de xterm y el cursor real de la shell. La regresión se observa al escribir sin Enter: el prompt queda en una fila y la entrada aparece en la siguiente. |
| `assertPromptReflowsAfterResize` | función | Si la app reescribe el prompt mientras una casilla es muy estrecha, al recuperar ancho debe recomponerlo. Dejar dos filas de 15 columnas dentro de una terminal que ya admite 40+ es un residuo gráfico, no un wrap válido. |
| `sendAndWaitForMarker` | función | La activación de una pestaña y el focus de xterm llegan en frames distintos en WebView2 reducido. Un único reintento cubre esa ventana sin convertir una respuesta ausente en un falso verde: el marcador sigue siendo obligatorio y se comprueba en la casilla visible después de cada envío. |
| `rightClick` | función | — |
| `dispatchContextMenu` | función | — |
| `visiblePanes` | función | — |
| `assertToolbarLayout` | función | — |
| `visiblePaneCount` | función | — |
| `visiblePaneCountWithTimeout` | función | — |
| `activeTerminalCell` | función | — |
| `waitForPreference` | función | Espera a que un ajuste esté guardado y lo use la interfaz. El backend lo tiene unas décimas antes que ella (rehace banners y ayuda antes de contestar): lo que se prueba en la ventana justo después aún seguía el de antes (build 27). |
| `themeHelpers` | función | Lo que comparten las pruebas de temas instalables y la de su editor. |
| `exerciseSkinEditor` | función | El editor de temas: cada opción cambia lo suyo en la vista previa, se deshace, y lo guardado es lo que se veía (en la ventana, al exportar y al reinstalar). |
| `exerciseSimultaneousStarts` | función | Las ventanas de WTerminal comparten el proceso de WebView2: abiertas en el mismo instante, alguna no cargaba la interfaz y se quedaba sin enseñarse. Son copias aparte, con su carpeta de WebView2 y sin WebDriver, que se cierran solas al verse su ventana: la que no llega a verse no termina. |
| `exerciseDefaultTerminal` | función | — |
| `expectBannerImageIn` | función | El último banner con ese margen: imagen encima del margen, desde el título hasta su última línea y centrada en él, con el mismo hueco (BANNER_IMAGE_GAP celdas) contra el borde que contra el texto. |
| `bannerLooksReady` | función | — |
| `latestBannerBlock` | función | Devuelve el bloque de banner más reciente del scrollback. |
| `visualBannerTexts` | función | — |
| `rawTerminalTexts` | función | — |
| `rawTerminalTextWithin` | función | — |
| `fullTerminalTextWithin` | función | — |
| `scrollbackTerminalTextWithin` | función | — |
| `dispatchTerminalWheel` | función | — |
| `promptStates` | función | — |
| `promptDiagnostics` | función | — |
| `promptBannerGeometry` | función | — |
| `waitForBannerPanes` | función | — |
| `firstNonEmptyTerminalLine` | función | — |
| `creditLines` | función | — |
| `creditHasOwnTitleRow` | función | — |
| `creditTitleLeakedIntoPrompt` | función | — |
| `promptLooksVisible` | función | — |
| `promptLooksVisibleWithWrap` | función | — |
| `snapshotPromptVisible` | función | — |
| `snapshotPromptAtCursor` | función | El prompt en la fila del cursor, la que recibe lo que se teclea. Tras una salida que la app escribe directamente en xterm (`:terminal list`), el prompt anterior sigue a la vista encima de ella hasta que la shell dibuja el nuevo; «algún prompt a la vista» daba por listo ese hueco (build 104). La fila de encima solo cuenta si el prompt se partió en dos filas: la del cursor tiene que llevar su final. |
| `bannerTextAnomalies` | función | — |
| `inputInsideBanner` | función | — |
| `assertBannerHeaders` | función | Comprueba la evidencia visual que el smoke anterior dejaba pasar como «partial»: una casilla que empieza por GPU/Uptime puede contener datos correctos, pero está mostrando la cola de un banner desplazado. En una rejilla estable todas las casillas deben empezar por su propia cabecera. |
| `assertPaneOutputStable` | función | Verifica una rejilla después de un resize sin exigir que el banner vuelva a imprimirse. El contrato actual imprime el banner una sola vez; las pestañas existentes conservan su scrollback y solo las nuevas pueden traer un bloque inicial. Se comprueba el prompt y, cuando hay banner visible, que no tenga líneas mezcladas. |
| `assertNoTinyFragmentRuns` | función | Detecta la regresión visual que puede pasar los checks de prompt/banner: durante una transición el host ya mide decenas de píxeles, pero xterm ha recibido temporalmente 1-3 columnas y cada fragmento de una ruta queda en una fila independiente. Una secuencia de cinco o más filas no vacías de hasta tres caracteres en un panel que ya tiene espacio es una matriz transitoria, no una salida normal de la shell. |
| `assertTinyPanesStable` | función | — |
| `assertWindowBounds` | función | — |
| `assertResponsiveMinimum` | función | — |
| `responsiveMinimumForScreen` | función | — |
| `setExplorerVisible` | función | — |
| `waitForPaneCount` | función | — |
| `assertPaneGeometry` | función | — |
| `resizeWsl1Window` | función | — |
| `resizeWindow` | función | — |
| `resizeWindowWithoutVideoPolicy` | función | — |
| `maximizeNativeWindowForE2E` | función | EdgeDriver no implementa de forma consistente el comando WebDriver `/window/maximize` para ventanas Tauri/WebView2 y devuelve «invalid argument». El fallback solo afecta al arnés E2E: maximiza el toplevel real mediante Win32 para que la regresión de pestañas pruebe la ventana nativa. |
| `showNativeWindowForE2E` | función | `ShowWindowAsync` sobre la ventana real de la app: 3 maximiza, 6 minimiza y 9 restaura. El escenario `hidden-enter` minimiza para comprobar que una orden se ejecuta aunque la ventana no se vea. |
| `resizeDimensionsChanged` | función | — |
| `viewportDimensionsChanged` | función | — |
| `ptyDimensionsChanged` | función | — |
| `resizeWindowAndAssertTransition` | función | Prueba el redimensionado nativo real, no solo el valor que devuelve el endpoint de WebDriver. En Windows y Linux el compositor puede aceptar la petición y devolverla sin haber actualizado todavía la ventana; por eso se espera a que cambien simultáneamente el rect nativo, el viewport del WebView y las dimensiones del PTY. Esto detecta precisamente el caso «cambia el viewport pero no la ventana» (o al revés). |
| `waitForEchoedMarkerOutput` | función | Tras `echo MARCADOR`, espera a que se vea la SALIDA y no solo la orden tecleada: las dos filas con el marcador y la última quieta en dos lecturas seguidas. En la 76 (VM lenta) la prueba del arrastre midió la fila de la orden antes de que saliera la respuesta; el arrastre seleccionó bien esa fila, pero la comprobación miró la de la salida, que llegó después. |
| `verifyMouseDragSelection` | función | — |
| `exerciseMaximizedTabPersistence` | función | Regresión Windows: revelar una pestaña nueva o reconstruir el xterm al cambiar a un REPL no debe reaplicar `startMaximized=false` sobre el toplevel que el usuario ya maximizó. `frontend_reveal` se ejecuta en cada TerminalPane y antes de esta comprobación ese segundo reveal devolvía la ventana a 980x640. |
| `realInstallPrompt` | función | La pregunta con la que una acción del catálogo espera respuesta (Read-Host) al final de su salida, y qué contestar. 28-11, VM nueva: Nushell se quedó 25 min esperando el «(s/N)» de moverlo a la carpeta propia, y cada instalador que no respeta la carpeta (Octave, .NET, Julia, Swift, MySQL…) habría agotado los 45 min de su plazo. `ai-ollama-pull-any` pide un modelo: vacío no descarga nada. Cualquier otro «(s/N)», su valor por defecto. Los instaladores de terceros con `-Interactive` (GHCup) preguntan con `PromptForChoice` («(default is "C"):», en español «(el valor predeterminado es "S"):») y con «Press enter to accept the default [C:\]:»: Intro, su valor por defecto. |
| `realPythonOnPath` | función | `python` de verdad en el PATH de Windows. En un equipo sin Python solo está el alias de la Microsoft Store (`WindowsApps\python.exe`), que no abre ningún REPL: `python-width` esperaba su `>>>` y fallaba (28-11, VM nueva). |
| `installedWslDistroNames` | función | — |
| `switchToEnvironment` | función | Cambia la pestaña activa al entorno `id` desde el selector y espera a que el botón superior muestre su nombre. Devuelve ese nombre. |
| `exerciseShellMatrix` | función | — |
| `exerciseAdbRefreshWithoutLayout` | función | — |
| `readCurrentLog` | función | — |
| `waitForStartupPrefetch` | función | La precarga del catálogo de Dependencias lanza decenas de sondas (WinGet, PowerShell) en el arranque. En un equipo de 2 CPU satura el procesador durante más de un minuto y una pestaña nueva tarda en ejecutar su init. Las pruebas que miden el arranque de una pestaña la esperan antes. |
| `panelEdgeViolations` | función | Controles pegados al borde de su panel (punto 11 del plan de mejoras). Mide con getBoundingClientRect cada botón, campo y desplegable visible de los paneles abiertos; con densidad cómoda deben quedar a ≥ 8 px del borde y con compacta a ≥ 4 px (con 1 px de tolerancia por el redondeo del zoom). |
| `assertCurrentLog` | función | — |
| `readLToolsCatalogForE2E` | función | — |
| `setLToolsEnabledForE2E` | función | — |
| `exerciseLToolsIntegration` | función | E2E optativa para el contrato real LTools. No conoce una lista de acciones: descubre el JSON, abre el selector, elige una acción segura publicada por el CLI y comprueba que la interfaz escribe el ID canónico en una terminal. |
| `exerciseLToolsSettingsRoute` | función | — |
| `currentProcessIsElevated` | función | — |
| `terminalPhraseRect` | función | Rectángulo en pantalla de `phrase` dentro de la última fila visible que contiene `rowMarker`. Recorre los nodos de texto de la fila (los colores de la shell la parten en varios) y trata el espacio duro como espacio. |
| `stablePhraseRect` | función | La posición de `phrase` cuando la terminal ya no se mueve: dos medidas seguidas iguales. Justo tras cambiar de shell, con el equipo cargado, la terminal aún se recolocaba y el arrastre con la medida vieja seleccionaba desde la esquina de arriba (15-11, larga 64, pwsh tras powershell). |
| `selectPhrase` | función | Selecciona `phrase` con un arrastre real del ratón y abre el menú contextual encima. Devuelve el estado de sus opciones. |
| `selectPhraseAndOpenMenu` | función | — |
| `systemClipboardText` | función | — |
| `setSystemClipboardText` | función | — |
| `pressTerminalKey` | función | — |
| `firstStepsState` | función | Cómo está la guía de primeros pasos: si se ve, en qué paso, cuándo salió (ms desde que arrancó el frontend), su texto, dónde cae y qué la tapa. |
| `exerciseInputSelection` | función | Una shell: cortar del menú una parte interior de lo escrito, comprobar el portapapeles y que el cursor de la shell quedó donde estaba la selección, y borrar otra parte con Supr. |
| `uacPolicy` | función | Directiva de UAC del equipo: con `ConsentPromptBehaviorAdmin=0` (o el UAC apagado) Windows eleva sin preguntar. Sin el valor, Windows usa el de fábrica (5: pedir permiso). |
| `exerciseOptionalEnvironments` | función | 06-12, Romen: «añade los omitidos, aunque la ganancia sea poca, indica que son opcionales, y el coste». Los entornos que el recorrido completo omite (16 en la VM de la build 110: gsudo y NSudo, los asistentes de IA, los clientes de bases de datos y k9s) se abren uno a uno con la sonda de `optionalEnvironmentProbe`: arrancan, enseñan lo que tienen que enseñar y se cierran. Nunca se escribe una credencial. De los asistentes de IA no se guarda ni su texto ni una captura: su pantalla puede llevar la cuenta de quien los usa. Suite `entornos-opcionales` (~10 min en la VM). |
| `exerciseAdminActions` | función | 05-12, Romen: «no probaste las acciones elevadas, pese a que en esta sesión no pedirá UAC y se podrían ejecutar, así como que la terminal tiene gsudo para estos casos». Con WTerminal SIN elevar: 1. `gsudo` tecleado en una pestaña de cmd y en una de PowerShell da administrador, y la misma orden sin él no lo da; 2. cada acción de Dependencias que necesita administrador se pulsa desde su botón, con su aviso «Necesita administrador» a la vista: la app la lanza con gsudo, Windows la eleva sin preguntar, su salida llega a la pestaña y acaba con ✔ sin quejarse de permisos. Las actualizaciones, todas; desinstalar e instalar, ida y vuelta con Ant y Maven (Chocolatey) y con el cliente SSH de Windows (una capacidad de Windows), y la comprobación de cada herramienta tiene que verlo; 3. ninguna acción de administrador del catálogo queda sin clasificar: lo que no se ejecuta sale en el informe con su motivo. Solo donde elevar no pregunta (la VM de pruebas): con un UAC que pide permiso nadie podría contestarlo y la prueba lo dice en vez de colgarse. |
| `exerciseRealInstall` | función | 22-11, Romen: «haz pruebas reales… que instale todas las aplicaciones no instaladas o actualizaciones, dar mensajes de error claros». En la app de verdad y con la carpeta propia de verdad: pulsa Instalar en todo lo que la detección da por no instalado y Actualizar en lo que tiene actualización pendiente, una a una, espera el ✔ o el ✘ del marco, guarda la salida (y una captura si falla) y al final repite la detección: lo que acabó con ✔ tiene que verse instalado. Variables: E2E_REAL_INSTALL_DRY=1 solo lista lo que haría; E2E_REAL_INSTALL_IDS=a,b solo esas acciones; E2E_REAL_INSTALL_SKIP=a,b además de las que no caben (Visual Studio); E2E_REAL_INSTALL_LIMIT=n como mucho n; E2E_REAL_INSTALL_STORE carpeta propia (E:\WTerminal\entornos); E2E_REAL_INSTALL_MIN_FREE_GB para si C: baja de esto (1,5); E2E_REAL_INSTALL_VERIFY_INSTALLED=1 pulsa también «Ver versión» de todo lo ya instalado (lo recién instalado se comprueba siempre: detectado ≠ utilizable); E2E_REAL_INSTALL_MOVE=n no mover a la carpeta propia lo que el instalador dejó fuera (de serie se contesta s); E2E_REAL_INSTALL_ADOPT=a,b al final, «Traer lo ya instalado» de los programas cuyo nombre contiene a o b (p. ej. GHCup): copia, unión en su sitio y comprobación. |
| `pressShortcut` | función | Pulsa un atajo tal como lo guarda la app («Ctrl+Shift+P»), con teclas reales de WebDriver y el foco en la terminal activa. |
| `exerciseAllShortcuts` | función | 22-11 (Romen: «ir diseñando nuevos test… atajos, ajustes»). Cada atajo con efecto visible, pulsado de verdad: los de fábrica y los que vienen vacíos, a los que se les pone una combinación como haría el usuario. Al final todo vuelve como estaba. |
| `exerciseSettingsEffects` | función | 26-12, Romen: «si cambio algo, ¿de verdad cambia?». Cada ajuste que se ve en la ventana se cambia y se mira la pantalla, no lo guardado: el botón que desaparece, el color que pinta la interfaz, lo que usa xterm. Al devolverlo, la pantalla vuelve a como estaba. Que la casilla guarda su ajuste lo prueba `settings-roundtrip`. |
| `exerciseSettingsRoundtrip` | función | 22-11. Todas las casillas de Ajustes, una a una: se guarda, cambia SOLO su ajuste y al desmarcarla todo queda como estaba. Las que tocan Windows (PATH, registro, arranque, administrador, carpeta propia) no se tocan. |
| `invokeJsonLong` | función | Como `invokeJson`, para órdenes que tardan minutos (la detección completa): WebDriver corta un script a los pocos segundos, así que la respuesta se deja en la página y se va mirando. |
| `invokeJson` | función | — |
| `verifyAdminPermissions` | función | — |
| `verifyGsudoRoute` | función | Sin administrador ni gsudo: aparece un gsudo en el PATH, «Repetir detección» lo encuentra, NSudo pasa a abrirse a través de él (disponible, `gsudo NSudoLC.exe …` y nota del UAC) y Ajustes deja de ofrecer instalarlo; al quitarlo todo vuelve a como estaba. |

## Eventos

- `winslim:terminal-output-busy` (escucha)
- `winslim:terminal-output-refreshed` (escucha)
- `wterminal-admin-needed` (emite)
- `wterminal-open-first-steps` (emite)

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`bannerImagePath`, `copyOnSelect`, `hiddenEnvironmentIds`, `lowPowerMode`, `packageUpdateMutedSources`, `pythonReplVisibleWidth`, `shortcutOpenSettings`, `showFirstSteps`, `startAsAdmin`, `suggestMissingTools`, `suggestRepositoryImport`, `terminalScrollSensitivity`, `toolchainStoreDisabled`, `toolchainStoreTools`, `uiScale`

## Relaciones

**Usa:** [`scripts/e2e-environment-probes.mjs`](../../scripts/e2e-environment-probes.mjs.md), [`scripts/e2e-native-driver.mjs`](../../scripts/e2e-native-driver.mjs.md), [`scripts/prepare-e2e-shell-tools.mjs`](../../scripts/prepare-e2e-shell-tools.mjs.md), [`tests/e2e/default-terminal-guard.mjs`](default-terminal-guard.mjs.md), [`tests/e2e/footer-paint.mjs`](footer-paint.mjs.md), [`tests/e2e/free-port.mjs`](free-port.mjs.md), [`tests/e2e/powershell-env.mjs`](powershell-env.mjs.md), [`tests/e2e/terminal-url-matcher.mjs`](terminal-url-matcher.mjs.md), [`tests/e2e/toolbar-layout.mjs`](toolbar-layout.mjs.md), [`tests/e2e/windows-path-guard.mjs`](windows-path-guard.mjs.md)

## Textos traducidos

Usa 1 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`([^`

</details>
