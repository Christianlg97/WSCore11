# `src-tauri/src/packages/commands.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/packages/commands.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): IPC de catálogo/sondas/refresco/ejecución, instantáneas y caché de estados. `install_run` ejecuta la acción de la última lista del panel y, si una comprobación posterior la sacó de ella, la busca en el catálogo (`DetectionDepth::Catalog`) antes de responder que ya no existe. Si le falta un requisito, instala antes la acción que lo da (`resolve_requirements`), y si necesita administrador sin gsudo, instala gsudo (`with_gsudo_installed`); ver 9.6 y 9.6.1.

**Lo que dice el propio archivo:**

> Los comandos del panel de entorno y dependencias adicionales.
>
> Port de los canales `install:*` de `electron/main.js`. El catálogo en sí
> está en `install_actions`; aquí se decide qué parte de ese catálogo tiene
> sentido en ESTE sistema, se traduce en la frontera con el frontend y se
> escribe el comando elegido en la terminal visible.
>
> Ninguna acción se ejecuta por detrás: lo que hace `install_run` es escribir
> el comando en el pty de una pestaña, exactamente igual que si lo hubiera
> tecleado el usuario, que lo ve entero antes de que pase nada y puede
> cancelarlo con Ctrl+C.

*Rust · 5177 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `install_catalog` | `—` | `loadInstallCatalog` | [`src/components/DependenciesPanel.svelte`](../../../src/components/DependenciesPanel.svelte.md) | Catálogo navegable sin sondas. Se puede pintar inmediatamente; los estados desconocidos se resuelven cuando se abre una herramienta concreta. |
| `install_check` | `action_id: String` | `checkInstallAction` | [`src/components/DependenciesPanel.svelte`](../../../src/components/DependenciesPanel.svelte.md), [`src/lib/appState.svelte.ts`](../../../src/lib/appState.svelte.ts.md) | Comprueba solamente la herramienta que acaba de abrirse. Las acciones de una misma familia se devuelven juntas para que instalar/actualizar/ desinstalar cambien de estado de forma coherente, sin escanear el resto. |
| `install_detection_stage` | `—` | — | — | La fase de la detección en curso, como clave de traducción. |
| `install_list` | `—` | `listInstallActions` | — | `install:list`: compatibilidad histórica para el frontend. Devuelve solo la estructura del catálogo; las sondas viven en `install_check`. |
| `install_refresh` | `—` | `refreshInstallActions` | [`src/App.svelte`](../../../src/App.svelte.md), [`src/components/DependenciesPanel.svelte`](../../../src/components/DependenciesPanel.svelte.md) | `install:refresh`: vuelve a detectarlo todo y devuelve la lista al día. |
| `install_run` | `tab_id: String, action_id: String` | `runInstallAction` | [`src/App.svelte`](../../../src/App.svelte.md), [`src/components/DependenciesPanel.svelte`](../../../src/components/DependenciesPanel.svelte.md), [`src/components/MissingToolDialog.svelte`](../../../src/components/MissingToolDialog.svelte.md), [`src/components/StorePanel.svelte`](../../../src/components/StorePanel.svelte.md), [`src/lib/install-queue.svelte.ts`](../../../src/lib/install-queue.svelte.ts.md) | `install:run` |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `is_install_action` | función | Las acciones sin verbo son las instalaciones base del catálogo. Algunas entradas históricas declaran explícitamente «Instalar» o «Install», por lo que se aceptan ambas formas al decidir si se puede ofrecer una instalación aunque falte su runtime previo. |
| `powershell_batchable` | función | Solo se agrupan sondas cuyo único `exit` es `exit 0` o `exit 1` en su nivel superior: dentro del bloque común se convierten en `return`. Un `exit` dentro de un `ForEach-Object { }` solo saldría de ese bloque, así que las sondas con llaves anidadas que contengan `exit` se quedan fuera. |
| `search_actions` | función | Las acciones del catálogo cuyo id, nombre o grupo casan con todas las palabras de `query` (sin tildes ni mayúsculas): id y nombre, hasta `limit`. Para `wterminal --ctl acciones <texto>` (14-11): la lista que enseñó el panel si la hay; si no, el catálogo sin sondear (no ejecuta nada). |
| `probed_install_ids` | función | Ids de todas las acciones «Instalar» con sonda propia del catálogo de este sistema, sin filtrar ni sondear (barato: no ejecuta nada ni entra en WSL). `store_adopt` las compara con la lista completa guardada: una que falta en ella es una que su sonda dio por instalada, porque el filtro la quita (`DetectionState::Installed => return None`). Con el contexto de catálogo faltan las acciones de WSL: nunca se exportan, y nada sale como instalado sin estarlo. |
| `uninstallers` | función | Las acciones de desinstalar del catálogo, sin sondear nada: las que usa el desinstalador (`first_run`), sin la app abierta. |
| `run_to_end` | función | Hace una acción fuera de una pestaña, sin ventana, y espera. Devuelve su código de salida (1 si no arranca) y deja en el registro lo que dijo. |
| `InstallList` | estructura | — |
| `current_install_actions` | función | Lo que enseñó el panel, con los ajustes de ahora. Hasta el 27-12, cambiar de idioma o quitar un origen de «Actualizar todo» no se notaba hasta repetir la detección: se seguían enseñando y ejecutando las guardadas. |
| `prefetch_install_catalog` | función | Construye el catálogo una sola vez desde el hilo de precarga del arranque. La función es pública solo para coordinar los módulos internos de Tauri; no se expone como comando al frontend. |
| `shell_tab` | función | La pestaña donde escribir la acción: la actual si es una shell de verdad, y si no, otra que ya lo sea o una nueva. |
| `InstallRunResult` | estructura | — |

## Eventos

- `envs-updated`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`lowPowerMode`, `packageUpdateAllSkip`

## Relaciones

**Usa:** [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/config/toolchain_store.rs`](../config/toolchain_store.rs.md), [`src-tauri/src/environments/ai.rs`](../environments/ai.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/packages/actions.rs`](actions.rs.md), [`src-tauri/src/packages/program_paths.rs`](program_paths.rs.md), [`src-tauri/src/packages/system_profile.rs`](system_profile.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md), [`src-tauri/src/projects/github.rs`](../projects/github.rs.md), [`src-tauri/src/terminal/console_ui.rs`](../terminal/console_ui.rs.md), [`src-tauri/src/terminal/session_files.rs`](../terminal/session_files.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md)

**Lo usan:** [`src-tauri/src/app/agent_control.rs`](../app/agent_control.rs.md), [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/config/store_adopt.rs`](../config/store_adopt.rs.md), [`src-tauri/src/packages/actions.rs`](actions.rs.md), [`src-tauri/src/packages/ltools.rs`](ltools.rs.md), [`src-tauri/src/platform/first_run.rs`](../platform/first_run.rs.md), [`src-tauri/src/projects/commands.rs`](../projects/commands.rs.md)

## Lo que garantizan sus pruebas

71 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Capacidad de windows sin elevar sale del registro de servicio
- El catalogo guardado por otra build no se usa
- Las acciones se reescriben sin perder lo detectado
- La cabecera de un framework lleva su nombre
- La cabecera de una instalacion ensena solo la orden que instala
- Buscar acciones casa todas las palabras sin tildes
- Solo se agrupan sondas de powershell con exit de primer nivel
- El proceso unico de powershell escribe una marca por sonda
- El proceso unico de powershell da el mismo resultado que las sondas sueltas
- Una accion que sobrevive al filtro ya dice en que estado esta su herramienta
- Una instalacion de framework se ofrece aunque falte su runtime
- Sin la herramienta ver version se va y comprobar se queda
- Una accion sin condiciones no dice nada del estado y siempre se ofrece
- Las herramientas dotnet se comparan sin distinguir mayusculas
- Winget consulta los origenes solo si falla el listado global
- La comprobacion de familia reutiliza las listas vigentes
- El inventario de ecosistemas solo reutiliza respuestas validas y vigentes
- Repetir la deteccion no reutiliza una precarga de otra carpeta propia
- Un modulo de un runtime ausente no lanza su sonda
- El origen de diagnostico incluye la sonda de requisito
- Unas listas incompletas no se guardan para reutilizar
- Winget reconoce el id en cualquier columna y no un prefijo
- Winget normaliza ansi comillas y retorno de carro
- Inventario masivo de winget marca instaladas sin confundir nombres
- La lista de la store no borra lo que encontro la de winget
- Npm acepta la raiz global y conserva compatibilidad json
- Un runtime ausente no relanza sondas de todas las familias
- Un paquete confirmado por winget no vuelve a ofrecer instalarse
- Choco reconoce el formato de salida del inventario local
- Una capacidad de modulo se sondea y no se confunde con el binario
- Luarocks y composer dicen que falta y no que no se sabe
- Un timeout no se presenta como instalacion pendiente
- Detecta un paquete chocolatey portable sin shim global
- La lista rapida no ejecuta sondas de capacidades
- El catalogo navegable no sondea hasta abrir la herramienta
- El catalogo marca instalable un framework cuyo runtime no esta en path
- Un framework ausente sigue instalable aunque su runtime exista
- El estado que ya traia el catalogo no lo pisa el filtro
- En powershell el script se ejecuta en la sesion sin perder sus variables
- Las acciones de administrador se reconocen por su orden
- Actualizar todo usa los ajustes de ahora y no la lista guardada
- Cada requisito de windows tiene quien lo instale
- Los requisitos habituales se instalan con su accion
- Sin origenes de nuget dotnet tool usa nuget org
- Un modulo sin su interprete pide el interprete
- Una instalacion lleva delante su requisito y comprueba que ya esta
- A las gemas nativas les falta el devkit y se instala antes
- Sin gsudo se instala y se eleva con el
- Los scripts de requisitos y gsudo son powershell valido
- El catalogo de windows marca openssh como de administrador
- La accion ve las carpetas que la app acaba de anadir
- El guion elevado lleva las variables de la carpeta propia
- Una accion de administrador se eleva con gsudo en cada shell
- Un archivo de mix se ve en su carpeta
- Un paquete npm con version se busca por su nombre
- Una accion de administrador larga va en un archivo y no en la linea
- Ninguna accion de powershell pinta la barra de progreso
- En powershell un throw deja viva la terminal interactiva
- Desde cmd el script va en un archivo y la linea no lleva nada que cmd pueda partir
- Sin carpeta de sesion cmd recibe el script codificado
- Desde cmd el script con comillas y tuberias corre entero con su codigo de salida
- Desde una shell unix el script va entre comillas simples para que no se interpole
- Desde wsl se invoca powershell exe para distinguirlo de un comando de linux
- Fish escapa las comillas con barra porque no admite la forma de bash
- La accion dice en la cabecera que hace y sobre que herramienta
- Una accion suelta usa su etiqueta completa como asunto
- El aviso de la accion viaja a la cabecera
- Comprobar accion suelta no arrastra otras acciones sin subgrupo
- Comprobar familia conserva solo el mismo ecosistema
- La cache de una familia ausente no muestra actualizar ni desinstalar
- Una cache mezclada no activa el ciclo si la instalacion sigue desconocida

## Textos traducidos

Usa 5 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`error.actionGone` · `error.noShell` · `error.tabGone` · `error.writeFailed` · `verb.install`

</details>
