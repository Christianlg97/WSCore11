# WTerminal · Instalador modular

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 3. Instalador modular

El asistente usa una plantilla propia,
`src-tauri/windows/installer/installer.nsi`: la de Tauri 2.11.5 con cuatro
cambios marcados con «WTerminal:» (al actualizar la CLI de Tauri hay que volver
a partir de la suya). El recorrido entero, en [su
diagrama](../../arquitectura/diagramas/instalador-y-desinstalador.md).

### Qué se puede elegir al instalar

Tras elegir la carpeta sale la página de **componentes**, con seis grupos:

| Grupo | Qué trae | De fábrica |
|---|---|---|
| Integración con Windows | El PATH, el menú del Explorador con `wterminal://`, la terminal predeterminada y sus consolas de administrador | Todo marcado |
| Ajustes | Diez preferencias: la carpeta propia, los ajustes de fábrica de los programas, la ayuda al escribir, los avisos de herramientas que faltan, el chat y el control de las IA, los avisos de versión nueva de WTerminal y de los programas, los primeros pasos y empezar maximizada | Como en WTerminal |
| Shells | PowerShell 7, Git Bash, Clink, Nushell, Xonsh y Elvish | Sin marcar |
| Lenguajes | Python, Node.js, Deno, Bun, Rust, Go, .NET, Java, PHP, Ruby, Perl, Lua, Julia y R | Sin marcar |
| Sistema y herramientas | gsudo, GitHub CLI, ripgrep, fd, fzf, bat, eza, jq y SQLite | Sin marcar |
| Inteligencia artificial | Claude Code, Codex, Gemini, Copilot, opencode, Ollama y LM Studio | Sin marcar |

- **Los programas marcados se instalan al abrir WTerminal**, no en el asistente:
  uno tras otro, cada uno en su pestaña, con la misma acción «Instalar» de
  Entorno y dependencias y en la carpeta propia. Abajo sale qué se está
  instalando, con «Siguiente» y «Parar la cola». Si se cierra WTerminal a medias,
  sigue con los que falten al volver a abrirla. Lo que ya esté en el equipo no
  se instala otra vez.
- **De los ajustes solo se guardan los que cambias.** Una casilla que se deja
  como viene no pisa lo que ya tuvieras de otra instalación
  (`first_run::settings_patch`).
- Las listas están en `hooks.nsh` (`WT_SETTINGS`, `WT_SHELLS`, `WT_LANGUAGES`,
  `WT_TOOLS` y `WT_AI`), una línea por casilla. Una prueba comprueba que cada
  programa existe en el catálogo y que cada ajuste sale con su valor de fábrica.
- Los textos salen del catálogo de idiomas de la app: `node
  scripts/installer-strings.mjs` escribe `strings.nsh`, y `npm run check` avisa
  si no está al día.

### Lo que hace por debajo

- Lo elegido queda en `first-run.json` junto al ejecutable (`hooks.nsh`), y cada
  usuario lo aplica una vez en su primer arranque: los ajustes antes de leerlos
  (`Pending::apply_settings`), el PATH antes de la primera pestaña y los menús y
  la terminal predeterminada con la ventana ya a la vista (`app/startup.rs`).
- La **terminal predeterminada** (15-12) abre cmd, PowerShell y las demás
  consolas en una pestaña de WTerminal ([el traspaso de
  consolas](../../sistema/integracion-con-windows/terminal-predeterminada-el-traspaso-de-consolas.md)).
  Lo del usuario lo aplica el primer arranque (`defaultTerminal` en
  `first-run.json`); las consolas de administrador las registra el propio
  instalador, que ya está elevado (`integration set default-terminal-admin
  on`), y su casilla se quita sola si se desmarca la terminal predeterminada.
  También va **de fábrica** en silencio si no se había elegido otra terminal.
  Una copia sin instalar lo pregunta en la guía del primer arranque, marcado, y
  sin las consolas de administrador. Se cambia en Ajustes y desinstalar la quita, devolviendo lo que
  había.
- El instalador lleva también `WTerminalHandoffProxy.dll`, el proxy COM del
  traspaso (`hooks.nsh`, fuera de los recursos de Tauri porque la build
  cruzada desde Linux no lo puede compilar), y el desinstalador lo borra.
- **Actualizar con la terminal predeterminada encendida** (16-12): antes de
  copiar, el instalador la aparta (y la devuelve al terminar) y lo que una
  consola tenga en uso (`OpenConsole.exe`, el proxy, `conpty.dll`) pasa a
  `.old`, que se borra al reiniciar, con una copia libre en su sitio. Antes
  salía «Error abriendo archivo para escritura» sobre `OpenConsole.exe`.
- **La página final avisa si no vas a abrir WTerminal** (25-12): los ajustes y
  la integración con Windows (PATH, menús del Explorador y terminal
  predeterminada) los pone la propia WTerminal al abrirse. Al desmarcar
  «Ejecutar WTerminal» sale el aviso debajo de las casillas (`WtFinishShow`, en
  los 15 idiomas). En silencio o en pasivo no hay página: vale lo mismo, hasta
  abrirla no se registra nada.
- En silencio (`/S`), en pasivo (`/P`) o al actualizar no hay página ni
  `first-run.json`: queda lo de fábrica, y la suite del instalador no cambia.
  De fábrica va **toda la integración**. Al arrancar, `windows_integration::ensure_default_enabled` registra
  los menús «Abrir WTerminal aquí», App Paths y `wterminal://` en HKCU si no
  hay nada registrado (tampoco de otra copia, que se queda como está) y nadie
  los ha apagado. Apagarlos en Ajustes o desmarcar su casilla del instalador
  se apunta en `HKCU\Software\WTerminal\WindowsIntegration` (`AutoEnable`) y ya
  no vuelven solos; desinstalar borra esa preferencia, como la del PATH. Las
  E2E y el smoke de la build nunca registran su ejecutable temporal.

### Qué se puede quitar al desinstalar

WTerminal se quita siempre. La página **Qué se borra** ofrece lo demás, todo sin
marcar y con lo que ocupa, según `wterminal.exe --wterminal-uninstall-report`:

- **Los datos de la aplicación**: ajustes y registros.
- **La carpeta propia, por apartados**: cachés, descargas, modelos de IA,
  herramientas, historial de los REPL y plugins. Solo si es la de fábrica o lleva
  la marca `LEEME-carpeta-propia-WTerminal.txt`, que WTerminal deja solo en una
  raíz que crea él (no existía o estaba vacía) y nunca en una raíz de disco
  (`toolchain_store::prepare_root`). Una carpeta elegida a mano que no sea suya
  (una raíz de disco, una carpeta con otras cosas) nunca se ofrece borrar.
- **Los programas instalados con WTerminal**, uno por uno: los de la carpeta
  propia que el catálogo sabe desinstalar (`first_run::installed_programs`). Cada
  uno marcado se quita antes que WTerminal con su acción de Entorno y
  dependencias (`--wterminal-uninstall-program`); si alguno falla, el asistente
  lo dice en sus detalles y sigue con el resto. Los de Chocolatey no salen:
  comparten carpeta.

Toolchains, programas sin marcar, proyectos, la configuración de los REPL y lo
traído con «Traer lo ya instalado» se quedan, y la página lo dice abajo, junto a
dónde están los perfiles portables. En silencio (`/S`) no se borra ningún dato.

- Medir se corta a los 10 s para la carpeta propia y otros 10 para los programas
  (`MEASURE_BUDGET`): una de 185 GB tardaba 7 min sin que se viera nada. Entonces
  la casilla dice lo contado como mínimo, «≥ 120.3 GB», sin palabras para que
  valga en cualquier idioma. Mientras mide sale «Calculando el espacio…».
- La suite `installer` recorre de forma visible los dos asistentes
  (`scripts/capture-installer-pages.ps1`), con una captura de cada página que va
  al informe. Comprueba entre medias que marcar un programa llega a
  `first-run.json`, que el primer arranque lo aplica, que el desinstalador
  enseña todo lo del informe, que sin marcar nada la carpeta propia se queda y
  que la carpeta del programa no sigue en el PATH del usuario.

### Lo que deshace

Al desinstalar, el propio `wterminal.exe`
(`--wterminal-uninstall-cleanup`, `platform::uninstall_cleanup`) deshace lo que
registró en el perfil del usuario: su carpeta del PATH de HKCU, los menús «Abrir
con WTerminal», App Paths, el protocolo `wterminal://` y la marca RUNASADMIN;
antes quedaban apuntando a un ejecutable borrado. La carpeta de la copia que se
desinstala sale del PATH aunque no conste quién la añadió; el resto del PATH
queda idéntico, también un `;` final. Las `bin` de herramientas que
añadió al PATH y sus variables (`CARGO_HOME`, `RUSTUP_HOME`, `PYTHONUSERBASE`…)
se quitan solo si apuntan a algo que el desinstalador va a borrar o que ya no
existe (`path_integration::survives_uninstall`). Con algo marcado de la carpeta
propia, el gancho pasa `--wterminal-delete-store cache,ia,…` y se quitan las de
las subcarpetas que se borran (`first_run::store_deletions`, el mismo plan del
informe). Sin marcar nada, o en silencio (`/S`), se quedan todas: las toolchains
siguen en la carpeta propia y Rust tiene que seguir funcionando fuera de
WTerminal. Antes se quitaban siempre y había que volver a abrir WTerminal
(29-11, VM nueva). Lo que se queda sigue apuntado como propio en
`HKCU\Software\WTerminal\PathIntegration`, para que una reinstalación lo
reconozca y una desinstalación que borre la carpeta propia lo quite. Lo que
registró otra copia que sigue existiendo (un portable junto a la instalada) se
queda como está; lo que apunta a la copia que se desinstala (su carpeta del
PATH, sus menús, verbos y doble clic) se quita igual, y la ficha de
Aplicaciones predeterminadas pasa a enseñar el icono de la que se queda. La casilla **Borrar los datos de la aplicación** borra
además `%APPDATA%\wterminal` (ajustes y registros) y `%LOCALAPPDATA%\WTerminal`
(perfil de Clink y caché del portable) **menos** la carpeta propia de fábrica
(`entornos`), que tiene sus propias casillas. En una actualización (`/UPDATE`) no se
deshace nada (`src-tauri/windows/installer/hooks.nsh`).

---

[← Windows instalable](windows-instalable.md) · [Linux →](linux.md)
