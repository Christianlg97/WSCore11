# WTerminal · Flujo: instalar una herramienta

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Instalar una herramienta

> Desde Entorno y dependencias: de pulsar «Instalar» en una tarjeta a ver la
> herramienta instalada y disponible en las pestañas nuevas. Actualizar,
> desinstalar y reparar siguen el mismo camino.

## Lo que ve el usuario

1. Abre Entorno y dependencias (`:panel deps`), busca la herramienta (por
   ejemplo Python) y pulsa **Instalar**.
2. En la pestaña activa (o en otra de shell, si la activa es un REPL) aparece
   una cabecera con la orden **del catálogo** que se va a ejecutar, y la orden
   corre a la vista, con su progreso.
3. Al terminar, la pestaña dice el código de salida y espera un Intro.
4. Al terminar, WTerminal **vuelve a detectar** esa herramienta y los
   entornos por su cuenta (20-12, `autoDetectAfterInstall`): la tarjeta pasa a
   «Instalado», con «Actualizar» o «Desinstalar», sin pulsar «Detectar», y si
   era una shell o un REPL ya sale en el selector.

**La otra puerta: la ventana de lo que falta (20-12).** Si un panel necesita
una herramienta que no está (clonar sin Git, GitHub sin `gh`), sale la
ventana «Falta …» con Sí, No, Más tarde y No volver a mostrar
([La ventana de instalar lo que falta](../uso/configuracion/avisos.md#126-la-ventana-de-instalar-lo-que-falta-20-12)).
«Sí» sigue esta misma cadena desde el paso 2, en una pestaña nueva.

## La cadena, paso a paso

| # | Dónde | Qué pasa |
|---|---|---|
| 1 | [`DependenciesPanel.svelte`](../referencia/codigo/src/components/DependenciesPanel.svelte.md) | Al abrirse pide el catálogo (`api.loadInstallCatalog` → `install_catalog`): primero la parte estructural, al momento, y luego las sondas de cada familia en segundo plano (`api.checkInstallAction` → `install_check`). Cada tarjeta enseña solo las acciones que aplican a este equipo. |
| 2 | `DependenciesPanel.svelte` › `run` | Al pulsar Instalar: `api.runInstallAction(tabId, actionId)` → `install_run`. Anota la familia de la acción (`rememberRanFamily`) para volver a comprobarla al reabrir el panel. |
| 3 | [`packages/commands.rs`](../referencia/codigo/src-tauri/src/packages/commands.rs.md) › `install_run` | Comprueba que la pestaña sigue viva y **vacía las cachés de detección** (`invalidate_detection_caches`: la lista de WinGet y `which`), porque lo que se va a instalar las deja viejas. Después busca la acción **en la lista que el panel enseñó** (`state.install_actions`): se ejecuta exactamente lo que se ofreció, no una orden que llegue de la ventana. Si la lista ya no la tiene pero el catálogo completo sí, la ejecuta igualmente. |
| 4 | `install_run` | Si la acción necesita un comando que falta (`requires_cmd`: Composer para un framework de PHP, Ruby para una gema) y el catálogo tiene la acción que lo instala, **va primero, en la misma orden**. |
| 5 | `install_run` | Si la acción es de administrador y WTerminal no lo es, la envuelve con **gsudo** o con el sudo de Windows «en línea» (piden el UAC solo para ella); sin ninguno, instala gsudo en la misma orden y sigue ([elevación](../uso/entornos-y-shells/permisos-de-administrador-y-nsudo/README.md)). Si la shell de la pestaña no es la que la acción necesita, la pasa por `powershell -NoProfile -Command …`. |
| 6 | `install_run` › `shell_tab` | Elige la pestaña: la activa si es una shell de verdad; si no (un REPL, una IA), otra que lo sea o una nueva. |
| 7 | [`tabs.rs`](../referencia/codigo/src-tauri/src/terminal/tabs.rs.md) › `write_command_shown` | Escribe la orden en esa pestaña **a la vista**, como si la tecleara el usuario, con la cabecera que enseña la orden del catálogo (no la envoltura), y avisa con `pty-command-written` para que cuente como orden (marcas, chat, consejero). Se registra «Acción de instalación ejecutada» con la orden completa. |
| 8 | La shell | Ejecuta el gestor (WinGet, Chocolatey, Scoop, pip, npm, apt…). Las acciones que instalan en la [carpeta propia](../uso/instalacion/carpeta-propia-caches-descargas-modelos-herramientas.md) llevan sus variables (`PYTHONUSERBASE`, `CARGO_HOME`…). Al terminar, la pausa muestra el código y espera un Intro (`set_awaiting_pause`). |
| 9 | `install_run` | Olvida la lista autorizada (`forget_install_actions`): lo que el panel enseñe después saldrá de una comprobación nueva. |
| 10 | [`appState.svelte.ts`](../referencia/codigo/src/lib/appState.svelte.ts.md) › `trackInstall` / `noteCommandFinished` | La app apunta qué acción se lanzó en qué pestaña. Cuando esa orden termina (la marca de fin de orden de la shell llega a `onCommandFinished` en `TerminalPane.svelte`, que llama a `noteCommandFinished`), `redetectAfterInstall` repite `install_check` de esa acción (PATH persistente, carpetas de programas y `which` al día) y la lista de entornos, y avisa con `INSTALL_REDETECTED_EVENT` para que el panel abierto se ponga al día. Se apaga con `autoDetectAfterInstall` (20-12). |
| 11 | `DependenciesPanel.svelte` | Al volver a abrirse, vuelve a comprobar las familias que se tocaron (`recheckRanFamilies`) y muestra el estado real. Las pestañas **nuevas** ya ven la herramienta (PATH refrescado del registro, `program_paths`); las abiertas, con `:reload` o reabriéndolas. |

## Diagrama

### De extremo a extremo

```mermaid
---
config:
  sequence:
    width: 240
    actorMargin: 36
---
sequenceDiagram
    autonumber
    actor U as Usuario
    box rgba(219,234,254,0.14) Interfaz · WebView2
        participant D as DependenciesPanel.svelte<br/>o MissingToolDialog.svelte
        participant A as lib/api.ts<br/>runInstallAction
        participant S as lib/appState.svelte.ts<br/>trackInstall · noteCommandFinished
        participant P as TerminalPane.svelte
    end
    box rgba(255,237,213,0.14) Backend Rust
        participant C as packages/commands.rs<br/>install_run
        participant K as terminal/console_ui.rs<br/>decorate
        participant T as terminal/tabs.rs<br/>write_command_shown
    end
    box rgba(229,231,235,0.14) Sistema
        participant SH as Shell de la pestaña<br/>cmd · PowerShell · bash
        participant G as Gestor<br/>winget · choco · pip · npm…
    end

    D->>C: install_catalog · install_check por partes
    C-->>D: tarjetas con solo los caminos<br/>que existen en este equipo
    U->>D: pulsa «Instalar» (o «Sí, instalar X»<br/>en el aviso de que falta)
    D->>A: runInstallAction(tabId, actionId)
    A->>C: invoke("install_run", {tabId, actionId})
    C->>C: invalidate_detection_caches()<br/>program_paths · refresh_bin_dirs<br/>refresh_system_path · which
    C->>C: action_to_run, requisitos y elevación<br/>(ver el diagrama siguiente)
    alt la pestaña ya no existe, la acción ya no está o no hay shell
        C-->>A: {ok: false, error: texto traducido}
        A-->>D: aviso en la tarjeta: no se escribe nada
    else lista para lanzar
        C->>K: decorate(orden, aviso,<br/>tipo de shell, transporte)
        K-->>C: call ui-N-ini.cmd & orden<br/>& call ui-N-fin.cmd
        C->>T: write_command_shown(pestaña,<br/>orden decorada, orden del catálogo)
        T->>SH: la orden, tecleada a la vista
        C->>C: set_awaiting_pause · forget_install_actions
        C-->>A: {ok: true, tabId, actionId,<br/>created, elevated}
        A->>S: INSTALL_STARTED_EVENT →<br/>trackInstall(tabId, actionId)
        SH->>G: ejecuta
        G-->>SH: progreso, avisos y código de salida
        SH->>SH: ui-N-fin: guarda el código,<br/>refresca el PATH y trae las<br/>variables nuevas del registro
        SH-->>U: ✔ completado o ✘ terminó con error · «Pulsa Enter»
        P->>S: fin de la orden (marca de la shell)<br/>→ noteCommandFinished(tabId)
        opt autoDetectAfterInstall (de fábrica)
            S->>C: checkInstallAction(actionId)<br/>→ install_check
            S->>C: refreshEnvironments → lista de entornos
            C-->>S: «Instalado» y versión, o el estado real
            S-->>D: INSTALL_REDETECTED_EVENT:<br/>la tarjeta se actualiza sola
        end
    end
    U->>D: vuelve a abrir el panel
    D->>C: recheckRanFamilies:<br/>install_check de lo que se tocó
    C-->>D: el estado real de cada familia
```

### Dentro de install_run

```mermaid
---
config:
  flowchart:
    subGraphTitleMargin:
      top: 6
      bottom: 26
---
flowchart TD
    classDef rust fill:#ffedd5,stroke:#c2410c,color:#431407
    classDef dec fill:#fef9c3,stroke:#a16207,color:#422006
    classDef err fill:#fee2e2,stroke:#b91c1c,color:#450a0a
    classDef ok fill:#d1fae5,stroke:#047857,color:#022c22
    classDef data fill:#dcfce7,stroke:#15803d,color:#052e16
    classDef os fill:#e5e7eb,stroke:#374151,color:#111827

    IN(["invoke install_run<br/>{tabId, actionId}"]):::rust
    TAB{"¿sigue la pestaña?"}:::dec
    E1["«La pestaña ya no está disponible.»"]:::err
    INV["invalidate_detection_caches()<br/>· DETECTION_GENERATION + 1<br/>· program_paths::refresh<br/>· toolchain_store::refresh_bin_dirs<br/>· path_env::refresh_system_path<br/>· clear_which_cache"]:::rust
    FIND["action_to_run<br/>la lista autorizada (state.install_actions)<br/>y, si no está, el catálogo completo;<br/>«Actualizar todo», siempre recién hecha"]:::rust
    E2["«La acción ya no está disponible;<br/>refresca el panel.»"]:::err
    REQ{"¿requires_cmd?"}:::dec
    MISS["missing_requirement(acción)<br/>· module:python:pip → importa el módulo<br/>· powershell:script → lo ejecuta<br/>· si no → which(orden), sin WindowsApps"]:::rust
    PROV["requirement_provider<br/>la acción que instala ese requisito<br/>(sin instalar y con check_cmd igual)"]:::rust
    WITH["with_requirement<br/>«instalar requisito && instalar acción»<br/>hasta 2 niveles (Python → pip → Django)"]:::rust
    NUGET{"¿NuGet sin orígenes?"}:::dec
    NUGETW["nuget_user_config_lacks_sources()<br/>%APPDATA%\NuGet\NuGet.Config sin<br/>ningún add en packageSources"]:::rust
    NADD["with_nuget_source<br/>dotnet tool … --add-source<br/>api.nuget.org/v3/index.json"]:::rust
    SHELL{"shell_tab:<br/>¿es una shell?"}:::dec
    NEW["otra shell abierta o una pestaña nueva<br/>(created = true)"]:::rust
    E3["«No hay una shell disponible<br/>para ejecutar esta acción.»"]:::err
    ADM{"¿action.admin?"}:::dec
    LAUNCH{"admin_launcher()"}:::dec
    GS["with_gsudo_installed<br/>instala gsudo y sigue en la misma orden"]:::rust
    ELEV["elevated_command(launcher)<br/>gsudo o sudo de Windows en línea<br/>+ elevated_environment_prefix (variables propias)"]:::rust
    PS["wrap_powershell_command<br/>si la acción es de PowerShell"]:::rust
    PLAIN["la orden tal cual"]:::rust
    DEC["console_ui::decorate<br/>cabecera, marco ini/fin y pausa"]:::rust
    WRITE{"¿se escribió?"}:::dec
    E4["«No se pudo escribir en la terminal activa.»"]:::err
    DONE(["{ok: true, tabId, actionId, created, elevated}<br/>set_awaiting_pause · forget_install_actions"]):::ok
    CFG[("NuGet.Config")]:::data
    REGPATH[("Path del registro")]:::os

    IN -- "state.tabs.has_session" --> TAB
    TAB -- "no" --> E1
    TAB -- "sí" --> INV --> FIND
    FIND -- "no está" --> E2
    FIND -- "encontrada" --> REQ
    REQ -- "sí" --> MISS
    MISS -- "cumplido" --> NUGET
    MISS -- "falta X" --> PROV -- "hay quien lo instala" --> WITH --> NUGET
    PROV -- "nadie lo instala aquí" --> NUGET
    REQ -- "no" --> NUGET
    NUGET -- "sí" --> NADD --> SHELL
    NUGET -- "no" --> SHELL
    CFG -.-> NUGETW -.-> NUGET
    REGPATH -.-> INV
    SHELL -- "sí" --> ADM
    SHELL -- "no" --> NEW --> ADM
    SHELL -- "ninguna posible" --> E3
    ADM -- "no" --> PS
    ADM -- "sí" --> LAUNCH
    LAUNCH -- "NotNeeded: ya es administrador" --> PS
    LAUNCH -- "Missing: no hay gsudo ni sudo" --> GS --> DEC
    LAUNCH -- "Use(launcher)" --> ELEV --> DEC
    PS -- "PowerShell" --> DEC
    PS -- "cmd, bash…" --> PLAIN --> DEC
    DEC -- "tabs.write_command_shown" --> WRITE
    WRITE -- "falla" --> E4
    WRITE -- "escrita" --> DONE
```

### El marco de cada acción en cmd

```mermaid
---
config:
  flowchart:
    subGraphTitleMargin:
      top: 6
      bottom: 26
---
flowchart TD
    classDef file fill:#dcfce7,stroke:#15803d,color:#052e16
    classDef step fill:#ffedd5,stroke:#c2410c,color:#431407
    classDef os fill:#e5e7eb,stroke:#374151,color:#111827
    classDef out fill:#dbeafe,stroke:#1d4ed8,color:#0b1f4d

    LINE["Línea escrita en la pestaña<br/>call ui-N-ini.cmd<br/>& orden<br/>& call ui-N-fin.cmd<br/>(en %WSTERM_UI%)"]:::step

    subgraph INI["ui-N-ini.cmd"]
        direction TB
        I1["borra la línea tecleada<br/>(salvo «dejar a la vista la línea»)"]:::step
        I2["cabecera ┌─ INSTALAR ─<br/>nombre · orden del catálogo · aviso"]:::out
        I1 --> I2
    end

    CMD["La orden del catálogo<br/>winget install …<br/>python -m pip install …"]:::os

    subgraph FIN["ui-N-fin.cmd"]
        direction TB
        F1["set WSTERM_RC=%errorlevel%<br/>lo primero"]:::step
        F2["for /f … powershell:<br/>PATH_REFRESH_PS: lo nuevo del Path de máquina y usuario,<br/>delante de …\Microsoft\WindowsApps<br/>NEW_VARIABLES_PS: variables nuevas, sin pisar ninguna"]:::step
        F3["set &quot;PATH=…&quot; · set &quot;NOMBRE=valor&quot;"]:::step
        F4{"¿WSTERM_RC 0?"}:::step
        F5["✔ X · completado"]:::out
        F6["✘ X · terminó con error.<br/>La salida de arriba dice por qué."]:::out
        F7["Pulsa Enter para continuar…<br/>pause &gt;nul"]:::out
        F1 --> F2 --> F3 --> F4
        F4 -- "sí" --> F5 --> F7
        F4 -- "no" --> F6 --> F7
    end

    REG[("Registro: Environment<br/>de máquina y de usuario")]:::file

    LINE --> INI --> CMD --> F1
    REG -.-> F2

    style INI fill:#15803d14,stroke:#15803d
    style FIN fill:#15803d14,stroke:#15803d
```

## Si algo falla

| Síntoma | Por qué y qué hacer |
|---|---|
| «La pestaña ya no está disponible.» | Se cerró entre abrir el panel y pulsar; pulsa otra vez. |
| La orden falla por permisos | Necesitaba administrador y se canceló el UAC; vuelve a pulsar y acepta. |
| La tarjeta no cambia sola tras instalar | La redetección automática está apagada (`autoDetectAfterInstall`), la orden aún no ha terminado (si espera el Intro de la pausa, púlsalo) o la shell de esa pestaña no marca sus órdenes, que es como la app sabe que terminó ([Marcas de orden](../uso/marcas-de-orden.md#marcas-de-orden)). En ese caso, «Repetir detección». |
| «Instalado» pero la pestaña no lo encuentra | Las pestañas abiertas tienen el PATH de cuando se abrieron: `:reload` o una pestaña nueva. Las acciones lanzadas desde la app sí añaden a su pestaña lo nuevo del PATH al terminar. |
| «No se encontró Python; ejecutar sin argumentos para instalar desde Microsoft Store» justo después de instalar Python | Es el acceso de la Store en `…\Microsoft\WindowsApps`. Desde el 20-12, lo nuevo del PATH (de la pestaña, al cerrar cada acción, y de la app) entra **delante** de esa carpeta, no al final. Antes, en la instalación real fallaron así 68 frameworks de Python seguidos de `winget-python`. |
| Ventanas «MinGW Clang x64» que se quedan en «Press any key to exit» y HLint, Ormolu o Fourmolu fallan con «No se pudo instalar cabal» | El script de GHCup lanzaba la última fase en una ventana aparte y volvía en seguida, sin Cabal. Desde el 20-12 se llama con `-InBash`: todo pasa en la misma pestaña. |
| «Java (JDK)» sale instalado, pero `javac` no existe y Kotlin dice «running Kotlin compiler using JDK 8» | El único Java era un JRE 8 suelto (`Common Files\Oracle\Java\java8path`): respondía a `java -version` y la tarjeta daba el JDK por instalado. Desde el 21-12 se detecta por `javac -version`, así que ofrece instalar el JDK 21 (Temurin). |
| `swift` o su `clang` se cierran al arrancar (0xC0000142 / 0xC0000409) justo tras instalar Swift | Su instalador crea `MIMALLOC_DISABLE_REDIRECT=1` en tus variables de usuario y la pestaña no la tenía. Desde el 20-12, al acabar cada acción la pestaña (y la app, para las pestañas nuevas) recoge las variables de usuario y de máquina **nuevas**; nunca cambia una que ya tenga. |
| «You don't have …/gem/ruby/3.3.0/bin in your PATH», «Pub installs executables into … which is not on your path», «you must append …/escripts to your PATH» | Las gemas `--user-install`, `dart pub global activate` y los escripts de Mix dejan sus programas en una carpeta fuera del PATH. Desde el 20-12 las acciones de gemas añaden `Gem.user_dir\bin` al PATH del usuario, y la carpeta propia publica `<pub>\bin` (con `PUB_CACHE`) y `<mix>\escripts`. |
| LuaRocks: «Error: unknown option '-e'» y `busted`/`luacheck` «no se reconoce» | El Lua de WinGet trae un `luarocks.exe` que se toma por el intérprete y no podía crear los `.bat`. Desde el 20-12 la acción le pone `lua_interpreter = lua.exe` (solo si era luarocks) y añade su `deploy_bin_dir` al PATH del usuario. |
| GNU Octave o Clang/LLVM: instalados con ✔ pero «Ver versión» dice «no se reconoce» | Sus instaladores, en silencio, no tocan el PATH. Desde el 20-12 la app los busca como a MariaDB o PostgreSQL (`packages/program_paths.rs`) y los añade detrás de su PATH. |
| Pest: «conflicts with your root composer.json require (^13.5)» | PHPUnit ya estaba en el proyecto global de Composer con una restricción que no deja bajar a la versión que pide Pest. Desde el 20-12 se piden los dos a la vez y Composer elige un PHPUnit que valga para ambos. |
| pip avisa «The script X.exe is installed in `…\herramientas\python\Python312\Scripts` which is not on PATH» en cada instalación | La carpeta `Scripts` de `pip --user` nace con lo primero que se instala y la app solo calculaba sus carpetas `bin` al arrancar o al guardar Ajustes. Desde el 21-12 se recalculan tras cada instalación (`toolchain_store::refresh_bin_dirs`): las pestañas nuevas ya la tienen. |
| «Traer lo ya instalado» de un programa falla con «La copia tiene 0 archivos de N» | Sin permisos de administrador robocopy no puede copiar las ACL (`ERROR 5 … Copiando seguridad NTFS`), se salta cada carpeta y termina con 0. Pasó con `C:\ghcup` y `C:\cabal` (21-12). Desde entonces, sin elevar se copia sin ACL (`/COPY:DAT`) y la copia hereda las de la carpeta de programas; el original no se toca hasta que la copia está completa. |
| «No NuGet sources are defined or enabled» al instalar dotnet-ef, CSharpier, NSwag, Paket… | El `NuGet.Config` del usuario (`%APPDATA%\NuGet`) existe pero no tiene orígenes. Desde el 20-12 la app añade nuget.org **solo a esa orden** (`--add-source`); el archivo no se toca. |
| Error de certificado al descargar (`0x80072f0d`, «SEC_E_UNTRUSTED_ROOT», «relación de confianza para el canal seguro») | La red sirve otro certificado para ese sitio (un proxy o filtro). La app no se salta la comprobación: hay que arreglarlo en la red o instalar ese certificado raíz si es de confianza. |
| WinGet dice «ya instalado» pero no está | Registro viejo sin archivos (el caso de gsudo): «Instalar» lo repara ([gsudo: encontrarlo y repararlo](../arquitectura/diagramas/gsudo-encontrarlo-y-repararlo.md)). |

## En los registros

«Acción de instalación ejecutada» con `tabId`, `actionId`, `envId` y la orden completa (con `gsudo.exe` si se elevó); `ipc.install_run`, `ipc.install_check` con su duración.

## Qué lo prueba

- Rust: cientos de pruebas en [`packages/actions.rs`](../referencia/codigo/src-tauri/src/packages/actions.rs.md) (la orden de cada acción, qué aplica en cada plataforma, gsudo, «Actualizar todo»).
- E2E: `admin-actions` (cada acción de administrador desde su botón, con gsudo), `destructiva` (instalar y desinstalar de verdad 8 herramientas), y la etapa `catalogo` (instalación real del catálogo en la VM de pruebas).

## Para profundizar

- [Entorno y dependencias](../uso/entorno-y-dependencias/README.md) y su [catálogo completo](../uso/entorno-y-dependencias/todo-lo-que-se-puede-instalar-windows/README.md)
- [Flujo de instaladores, inventario y dependencias](../arquitectura/flujos-de-ejecucion/flujo-de-instaladores-inventario-y-dependencias.md)
- [Actualizar todo con winget](actualizar-todo-con-winget.md)
