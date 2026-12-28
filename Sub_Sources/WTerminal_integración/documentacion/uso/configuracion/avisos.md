# WTerminal · Avisos

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Configuración](README.md)

## 12. Avisos

### 12.1 Qué son

Los avisos son las barras que WTerminal saca por su cuenta para ofrecer algo:
una actualización, instalar lo que falta, guardar un perfil… Nunca hacen nada
solos: el botón principal lleva a donde se ve y se confirma lo que se va a
hacer.

### 12.2 Cómo se ven

Desde el 17-11 todos los avisos de abajo usan la misma barra que el de las
actualizaciones de WinGet. Antes, el que ofrecía instalar Clink, PSReadLine o
ble.sh (y el de gsudo) era una caja flotante arriba a la derecha.

- **Orden:** los que ofrecen instalar algo (gsudo y el ayudante de la shell) van
  encima del de WinGet; si coinciden, se apilan.
- **Uno cada vez:** los que solo sugieren algo (bajo consumo, importar un
  repositorio, guardar un perfil) esperan a que no haya otro abajo.

### 12.3 Mismos botones en todos (22-11)

Todos los avisos llevan, por este orden, su botón principal, **Ahora no** (`…-dismiss`)
y **No volver a mostrar** (`…-never`). La guía de la terminal limpia decía «Cerrar
esta vez» y «No mostrar nunca más», y el de guardar en el perfil, «Cerrar»: ya
no. «No sugerir este» del de importar se queda, porque solo apaga ese
repositorio. La prueba `notices` (suite `nuevas`) saca a la fuerza los que en
las pruebas no salen solos (`window.__wtE2eForceNotice`, solo con
`e2eTesting`) y pulsa sus botones.

### 12.4 «No volver a mostrar»

Cada aviso tiene su botón «No volver a mostrar», que apaga su ajuste:

| Aviso | Ajuste |
|---|---|
| Falta el ayudante de la shell (Clink, PSReadLine, ble.sh) | `offerShellAssist` |
| Actualizaciones de los programas (todos los orígenes: ver 12.8) | `checkPackageUpdatesOnStartup` |
| Versiones nuevas de tus proyectos de GitHub (releases y clones; ver [Releases](../proyectos-y-github/releases.md)) | `checkProjectUpdatesOnStartup` |
| Versión nueva de WTerminal | `checkUpdatesOnStartup` |
| Una orden necesita una herramienta que no está instalada | `suggestMissingTools` |
| Algo impide virtualizar al abrir WSL (solo Windows; ver más abajo) | `checkWslVirtualization` |
| Preguntar a la IA cuando falla una orden (en la pestaña) | `agentChatAdvisor` |
| Una IA pide su clave de API (en la pestaña) | `aiKeyOffer` |
| No tienes ningún perfil portable guardado | `offerPortableProfile` |
| Añadir a Proyectos el repositorio de la carpeta | `suggestRepositoryImport` |
| Modo de bajo consumo en equipos modestos | `lowPowerSuggest` |
| gsudo para abrir las pestañas de NSudo (solo Windows) | `offerGsudo` |
| Guía del modo de pantalla limpia | `showTerminalOnlyGuide` |
| Guardar los ajustes cambiados en tu perfil | `offerProfileUpdate` |
| Guía de primeros pasos (no tiene el botón: terminarla o saltarla lo apaga) | `showFirstSteps` |

«Ahora no» (o «Descartar») solo lo cierra esa vez. Importar un repositorio
tiene además «No sugerir este», que olvida solo ese repositorio.

La petición de permiso de una IA (`wterminal --ctl`) no está en la lista a
propósito: no es un aviso, es una pregunta que la IA espera, y apagarla sería
conceder o negar sin preguntar.

### 12.5 Recuperarlos

Cada aviso tiene **una sola casilla** en Ajustes, en su sitio:

| Aviso | Dónde está su casilla |
|---|---|
| Ayudante de la shell | Terminal › «Ofrecer instalarlo si falta», bajo el ayudante |
| Herramienta que falta | Terminal › «Ofrecer instalar las órdenes que faltan» |
| Preguntar a la IA | Terminal › «Modo consejero» |
| Clave de API de una IA | Terminal › «Ofrecer la clave de API cuando una IA la pida» |
| Actualizaciones de las aplicaciones y versión nueva | General › Privacidad y red |
| Bajo consumo | General › «Sugerir el modo de bajo consumo» |
| Importar un repositorio | General › «Sugerir importar repositorios» |
| Guía de pantalla limpia | General › «Guía visible en pantalla limpia» |
| gsudo | Sistema › Permisos de administrador |
| Perfil portable y guardar los ajustes cambiados | Sistema › Perfiles portables |
| Primeros pasos | General › «Guía de primeros pasos al arrancar» |

Ajustes › Aplicación › **Avisos** (`data-testid="settings-notices"`) no
repite esas casillas:

- **Lista los apagados:** solo los que están apagados ahora, cada uno como un
  botón (`settings-notice-<id>`). Al pulsarlo, Ajustes cambia de pestaña,
  baja hasta su casilla y la resalta un momento.
- **«Volver a mostrar todos los avisos»:** los enciende todos y además olvida lo
  que se dejó «para luego»: la versión de WTerminal descartada y el
  recordatorio de 24 h de WinGet.

La lista sale de `src/lib/notices.ts`, la misma que usan los botones de los
avisos. Allí cada aviso dice en qué pestaña y en qué casilla está su ajuste.

### 12.6 La ventana de instalar lo que falta (20-12)

Si lo que falta lo pide un **panel** (clonar o actualizar un proyecto sin Git,
entrar en GitHub sin `gh`, una acción de Entorno y dependencias que necesita
otra herramienta), en vez del texto de error sale una ventana
(`MissingToolDialog.svelte`) que dice qué falta y para qué, con cuatro
botones:

| Botón | Qué hace |
|---|---|
| **Sí** | Instala en una pestaña nueva, a la vista, con la misma acción que Entorno y dependencias. |
| **No** | La cierra. Si vuelve a hacer falta, volverá a preguntar. |
| **Más tarde** | No vuelve a preguntar por esa herramienta en esta sesión. |
| **No volver a mostrar** | Apaga `suggestMissingTools`, el mismo ajuste que el aviso de abajo. |

«Más tarde» y «No volver a mostrar» valen para lo que WTerminal ofrece por su
cuenta. Si es el usuario quien pulsa un botón que necesita la herramienta
(por ejemplo «Clonar»), la ventana sale igual (`offerToolInstall` con
`asked`): se acaba de pedir y lo contrario sería no responder.

Cuando la orden que falta se escribe a mano en la terminal, sigue saliendo el
aviso de abajo, no la ventana: una barra estorba menos mientras se escribe.

**Tras instalar se vuelve a detectar (20-12).** Al terminar una instalación
lanzada desde la app (la ventana, el aviso o Entorno y dependencias), WTerminal
vuelve a buscar esa herramienta y los entornos sin tener que pulsar
«Detectar»: lee el PATH nuevo del registro, así que lo instalado se ve sin
reiniciar. Se apaga con `autoDetectAfterInstall`.

**Algo impide virtualizar al abrir WSL (21-12).** Romen: «tenía
deshabilitado el hipervisor de Windows, y no se estaba comprobando, dando
fallos durante la virtualización». Al abrir la primera pestaña de cada distro
en la sesión, WTerminal mira dos cosas y avisa abajo si se cumple alguna:

| Lo que ve | Qué pasa | Qué dice el aviso |
|---|---|---|
| La plataforma de máquina virtual activada (o la distro es WSL2) y el equipo sin virtualización por hardware (VT-x/AMD-V con SLAT) | El hipervisor de Windows no arranca: WSL2 no funciona y lo que lo use puede fallar | En una VM, activar la virtualización anidada en el anfitrión y apagarla del todo antes de encenderla; en un equipo físico, la BIOS/UEFI |
| La distro es WSL2 y la plataforma está desactivada | La distro no arranca | Activarla en Entorno y dependencias › Virtualización, o pasar la distro a WSL1 con `wsl --set-version <distro> 1` |

Una distro WSL1 sin la plataforma no necesita virtualizar y no avisa. Lo que
no se puede averiguar tampoco avisa. La virtualización por hardware se lee de
Device Guard («compatibilidad con la virtualización base»), no de
`HypervisorPresent`, que en cualquier VM dice que sí por el hipervisor de
fuera. Así sale en la VM de pruebas: VMware sin la virtualización anidada,
con el hipervisor configurado (`hypervisorlaunchtype Auto`) pero sin poder
arrancar. Se apaga con la casilla **Comprobar la virtualización al abrir WSL**
(Ajustes › Terminal) o con su «No volver a mostrar». Lo comprueba el comando
`wsl_virtualization_check`; la prueba `notices` lo saca a la fuerza
(`wslVirtualization`), mira que el texto diga qué hacer y pulsa sus botones.

La prueba `notices` abre la ventana a la fuerza (`missingTool`) y pulsa No,
Más tarde y No volver a mostrar. Comprueba que el ajuste se guarda apagado y
lo deja como estaba. «Sí» no se pulsa en esa prueba porque instalaría de
verdad: lo cubre la suite `real-install`.

### 12.7 Primeros pasos (21-11)

Romen, 21-11: «al abrir la app por primera vez, el usuario va a tener que ver
todos los popup, ¿por qué no hacer un tour?». La **guía de primeros pasos**
(`FirstSteps.svelte`, pasos en `src/lib/first-steps.ts`) sale sola al arrancar
mientras `showFirstSteps` esté encendido:

- **Diez pasos** (ampliada el 04-12, Romen: «la veo un pelín básica»):
  bienvenida, pestañas, shells y REPL, explorador de archivos, paleta de
  comandos, atajos que ahorran tiempo, órdenes internas, Entorno y
  dependencias, chat con IA, y Ajustes y avisos. Cada uno resalta el botón del
  que habla si está a la vista.
- **Los atajos son los tuyos:** los textos llevan `{shortcutNewTab}` y
  parecidos, y `fillShortcuts` los rellena con lo que tiene el usuario en
  Ajustes › Personalización › Atajos de teclado (formateado como en la paleta). Si uno está vacío, dice «sin
  atajo». `verify-i18n` exige que cada idioma conserve los mismos marcadores
  que el español, y `test-frontend-logic` que cada uno sea un atajo real de
  `default_settings.toml`.
- **Botones:** «Siguiente» (o Intro/→), «Atrás» (←), «Saltar» (o Esc) y
  «Empezar» en el último. Sin «No volver a mostrar» (21-11, Romen: «mejor
  quedarse solo con siguiente, atrás y saltar»): **terminarla o saltarla apaga
  sola `showFirstSteps`**, y vuelve a salir al arrancar solo si se enciende otra
  vez su casilla. Intro siempre avanza, también después de pulsar un botón de
  la guía; un botón con el foco se pulsa con Espacio.
- **Los avisos esperan:** mientras se ve, las barras de abajo no se muestran
  (siguen en su estado) y salen al cerrarla.
- **Volver a verla:** Ajustes › Aplicación › «Ver los primeros pasos
  ahora», o «Ver los primeros pasos» en la paleta de comandos. Su casilla
  («Guía de primeros pasos al arrancar») también está en Avisos.
- **Sale la primera, nada más abrir (04-12).** Romen: «tarda mucho en aparecer,
  debería ser lo primero que veas». Estaba dentro del panel de Ajustes, así
  que en un primer arranque no salía hasta abrir Ajustes, y la paleta tampoco la
  abría. Ahora va montada siempre (sin activar no pinta nada). Se activa en
  cuanto llegan los ajustes y la información de la app, unos 80 ms después de
  montar el frontend y antes de que se muestre la ventana. Apunta cuándo se vio
  (`first-steps.visible` en `main.log` y `data-shown-ms` en el DOM).
- **Nunca en E2E** salvo que la prueba la abra o sea la del primer arranque:
  un aviso que no esperan movería la terminal.

**Guía avanzada (04-12).** Romen: «un tutorial avanzado, opcional, que explique
con mucho más detalle comandos, usos, ajustes, apps» y «mostrará comandos,
ajustes, órdenes internas, ofrecerá las tools». Tiene 16 pasos
(`ADVANCED_STEPS` en `src/lib/first-steps.ts`):

| Paso | Qué explica | Qué ofrece |
|---|---|---|
| Guía avanzada | Qué trae y cómo se usa | — |
| Pestañas y terminales a la vista | Atajos de pestañas, `:panes`, mover el foco | `:panes 2`, `:panes 4`, `:panes cycle`, `:panes 1` |
| Shells, REPL y WSL | La lista de entornos, `:shell`, `:repl`, `:reload` | `:shell list`, `:shell powershell`, `:repl python`, `:reload` |
| Órdenes internas | `:help`, `:alias`, `:panel`, `:chat`, `:explorer-here` | Las cinco, para copiar |
| Ajustes desde la terminal | `:set list`, `:set <ajuste> <valor>`, `:terminal list`, `:theme`, `:font`, `:language` | Las seis, para copiar |
| El banner de inicio | Campos, `:banner hide/show`, presets | Órdenes y «Abrir Ajustes › Terminal» |
| Marcas de orden | Margen, saltos, copiar la salida, aviso de orden larga | — |
| Buscar, copiar y enlaces | Búsqueda en la salida y en el historial, menú, Ctrl+clic | — |
| Explorador de archivos | Menú del explorador y su atajo | `:explorer-here` |
| Entorno y dependencias | Catálogo, orden visible, gsudo, carpeta propia | `:panel deps` y «Abrir Entorno y dependencias» |
| Biblioteca y LTools | Scripts, LTools, fijar en la paleta | `:ltools` y «Abrir la Biblioteca» |
| Proyectos y GitHub | gh, clonar, ramas, PR, issues, Actions | «Abrir Proyectos» |
| Inteligencia artificial | IA de terminal, chat lateral, permisos | `:chat` y «Abrir Ajustes › IA» |
| Ajustes que conviene conocer | Qué hay en cada pestaña de Ajustes | «Abrir Ajustes › Personalización» |
| Modos y perfiles | Terminal limpia, tamaño de la interfaz, bajo consumo, perfil portable | «Abrir Ajustes › Integración» |
| Ya lo tienes | `:help`, la paleta y dónde volver a ver la guía | `:help` |

- **Se abre** desde el último paso de la básica («Ver la guía avanzada», que
  cuenta la básica como hecha), desde Ajustes › Aplicación («Ver la guía
  avanzada») o desde la paleta (`openAdvancedGuide`). No sale sola nunca.
- **Órdenes para copiar:** cada orden es un botón (`first-steps-command`) que la
  copia al portapapeles (`api.writeClipboard`) y dice «Copiado».
- **Abre la herramienta:** el botón del paso (`first-steps-action`) lanza
  `winslim:open-panel` con el panel y, si es Ajustes, la pestaña (`section`, que
  `SettingsPanel.showSection` abre después de cargar). La guía se aparta, y al
  volver a abrirla sigue en ese mismo paso. Si se terminó, empieza por el
  primero.
- **Textos en los 15 idiomas,** con los nombres que ya usa cada uno en la
  interfaz (Ajustes, Biblioteca, pestañas…). `test-frontend-logic` comprueba
  que el texto de fábrica de cada paso es el del catálogo español.

**E2E `first-start`** (suite `focused`, `E2E_FIRST_START_ONLY=1`). Con el
perfil vacío de cada E2E, la app saca la guía como en un primer arranque real
(`LTERMINAL_E2E_FIRST_STEPS=1` → `appInfo.e2eFirstSteps`). La prueba comprueba:

- que ya está, o sale en menos de 1 s, cuando se ve la barra;
- que salió en 1500 ms como mucho desde el arranque de la interfaz;
- que se ve entera dentro de la ventana, con el fondo oscuro y sin que nada la
  tape;
- que esconde los avisos y no ha hecho falta abrir Ajustes;
- que Intro avanza, ← vuelve y el paso 2 resalta el botón +.

Después recorre las dos guías enteras, comprobando que ningún paso deja un
`{atajo}` sin rellenar ni se sale de la ventana. En la avanzada copia una orden
y abre la Biblioteca desde su botón, y al reabrir la guía sigue en ese paso.
Al terminar la avanzada vuelve a empezar por el paso 1, Esc la cierra y queda
`showFirstSteps = false` para el siguiente arranque. Guarda capturas del primer
paso, del paso 2, del final de la básica, de las órdenes de la avanzada y de la
Biblioteca abierta desde la guía.

### 12.8 Actualizaciones de los programas, de todos los orígenes (21-12)

Antes el aviso solo preguntaba a WinGet (o, en Linux, al gestor de la
distribución). Romen: «un popup indicando al usuario cuándo instalar, como se
hace con winget, para todos los repo o stores» y «Chocolatey, pacman, apt,
paru, yay, todo». Ahora, al arrancar, `package_updates_check` pregunta **a
todos los orígenes que haya en el equipo, en paralelo**, cada uno con su
consulta de solo lectura y un tope de 45 s (`updater/package_updates.rs`):

| Sistema | Origen | Consulta (no instala nada) | «Actualizar» lanza |
|---|---|---|---|
| Windows | WinGet | `winget list --upgrade-available` (filas con origen `winget`) | `winget-upgrade` |
| Windows | Microsoft Store | la misma consulta, filas con origen `msstore` | `msstore-upgrade` |
| Windows | Chocolatey | `choco outdated --limit-output --ignore-pinned --ignore-unfound` | `choco-upgrade-all` (como administrador) |
| Windows | Scoop | `scoop status` | `scoop-update-all` |
| Linux | APT, DNF, pacman, zypper, apk | `apt-get -s upgrade`, `dnf check-update`, `pacman -Qu`, `zypper list-updates`, `apk version -l <` | `pkg-update` |
| Linux | AUR (paru o yay) | `paru -Qua` / `yay -Qua` | `aur-update` |
| Linux | Flatpak | `flatpak remote-ls --updates` | `flatpak-update` |
| Linux | Snap | `snap refresh --list` | `snap-refresh` |
| macOS | Homebrew | `brew outdated --quiet` | `brew-update` |
| macOS | Mac App Store | `mas outdated` | `mas-upgrade` |
| Todos | npm (globales) | `npm outdated --global --json` | `npm-upgrade` (23-12) |
| Todos | Rust | `rustup check` | `rustup-upgrade` (23-12) |
| Todos | cargo install | `cargo install-update --list` (si está cargo-update) | `cargo-upgrade` (23-12) |
| Todos | pipx | `pipx list --json` y la última versión de cada una en PyPI; fuera las fijadas con `pipx pin` | `pipx-upgrade` (23-12) |
| Todos | .NET (herramientas globales) | `dotnet tool list --global` y la última estable de cada una en NuGet | `dotnet-upgrade` (23-12) |
| Todos | Composer (paquetes globales) | `composer global update --dry-run`: simula lo que haría su botón, sin cambiar nada | `composer-upgrade` (23-12) |
| Todos | GHCup | su versión y la `latest` de `ghcup list`; no GHC ni Cabal | `ghcup-upgrade` (23-12) |
| Windows | MSYS2 | `pacman -Qu` contra unos índices bajados a una carpeta temporal; los de MSYS2 no se tocan | `msys2-upgrade` (23-12) |
| Windows | Descargas oficiales (Kotlin, ADB, Composer) | la versión instalada por WTerminal y la publicada por JetBrains, Google y getcomposer.org | `official-upgrade` (23-12) |
| Linux y macOS | pip | `python3` con un script que lista lo pendiente; con el Python del sistema (`EXTERNALLY-MANAGED`) contesta que nada, porque eso es del gestor de la distro (23-12) | `pip-upgrade` |
| Windows | pip | `python -m pip list --outdated --format=json` | «Actualizar todo con pip» (`pip-upgrade`, desde el 23-12; ver abajo) |

- **Qué se ve:** una sola barra, «Hay programas con versión nueva en WinGet (3),
  Chocolatey (1), npm (2).». Con un solo origen, «Actualizar» lanza su acción;
  con varios, «Actualizar todo» lanza «Actualizar todo (todos los orígenes)» y
  hay un botón por origen («Chocolatey · 1») para actualizar solo ese.
- **Las mismas órdenes que el panel:** el aviso no inventa comandos. Ejecuta, en
  una pestaña donde se ve, la misma acción de **Entorno y dependencias ›
  Actualizaciones**.
- **Un origen lento no retrasa a los demás.** Uno que no responde o cuya salida
  no se reconoce no avisa de nada; queda en el log como «No se pudo consultar
  el estado de actualizaciones de un origen».
- **Elegir de qué orígenes avisa** (23-12, Romen: «elegir qué herramientas te
  ofrecen actualizar y cuáles no, en vez de no mostrar nunca más el popup»):
  **«Elegir de qué avisar…»** abre en el aviso una fila con **«No avisar de
  X»** por cada origen, que quita solo ese y lo
  guarda en `packageUpdateMutedSources`; en **Ajustes › Aplicación**, debajo
  de «Buscar actualizaciones de programas al arrancar», una casilla por cada
  origen de este equipo (`package_update_sources`). A los desmarcados ni se
  les pregunta al arrancar; se siguen pudiendo actualizar desde Entorno y
  dependencias. «No volver a mostrar» sigue apagando el aviso entero.
- **Qué entra en «Actualizar todo»** (23-12): en Ajustes › Aplicación, otra
  casilla por origen. Los desmarcados (`packageUpdateAllSkip`) se saltan y el
  resumen lo dice; su botón propio sigue funcionando.
- **«Más tarde»** recuerda la lista de orígenes pendientes 24 h, o las horas de
  `packageUpdateReminderHours` (0: hasta volver a abrir). Si aparece un
  origen nuevo con algo pendiente, el aviso vuelve antes.
- **pip**, desde el 23-12, tiene su botón como WinGet y Chocolatey (Romen:
  «se ofrece actualizar todos los paquetes winget, todos los de Chocolatey,
  pero no todos los de pip, pese a que los detecta»), y entra en «Actualizar
  todo (todos los orígenes)» y en «Entorno y dependencias → Actualizaciones».
  pip no tiene un «actualizar todo» propio y hacerlo a ciegas rompe
  dependencias, así que va con red: **pip primero**, luego **cada paquete por
  separado** con `pip check` antes y después; si aparece algo roto que antes
  no estaba, el paquete **vuelve a su versión** y sale como «retenido» en el
  resumen. Con un Python que gestiona el sistema (PEP 668,
  `EXTERNALLY-MANAGED`, fuera de un venv) no toca nada y lo dice: eso va con
  el gestor de paquetes. Es el mismo script de Python en Windows, Linux y
  macOS (`PIP_UPGRADE_PY` en `packages/actions/updates.rs`).
- **Scoop** no tenía acción de actualizar; desde el 21-12 tiene «Actualizar todo
  con Scoop» y entra en «Actualizar todo (todos los orígenes)».

---

[← Privacidad y red](privacidad-y-red.md) · [Las pestañas de Ajustes →](las-pestanas-de-ajustes.md)
