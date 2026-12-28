# `src-tauri/src/config/programs.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/programs.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Pestaña Programas (22-11): cmd (`PROMPT`, `Command Processor`), PowerShell 5 y 7 (bloque «WTerminal» en `profile.ps1`) y Git (`git config --global`); `programs_list`/`programs_set`/`programs_undo`, validación de cada valor y deshacer en `programas/deshacer.json`.

**Lo que dice el propio archivo:**

> Ajustes de los programas de la terminal (22-11, Romen: «se podrían añadir
> ajustes para las aplicaciones de la terminal y no solo para la terminal…
> cmd, PowerShell, Git…»).
>
> Cada ajuste se lee y se guarda en el sitio del PROPIO programa (la
> variable `PROMPT` y la clave `Command Processor` de cmd, un bloque marcado
> en el perfil de PowerShell, `git config --global`), así vale igual dentro y
> fuera de WTerminal. Solo están los que se notan dentro de WTerminal:
>
> - cmd se abre con `/d` (sin AutoRun), así que nada de AutoRun;
> - PowerShell se abre con `-ExecutionPolicy Bypass`, así que la directiva de
>   ejecución no se ofrece (solo se notaría fuera);
> - WTerminal ya pone UTF-8 en cmd (`chcp 65001`).
>
> Antes de cambiar un ajuste se guarda su valor anterior en
> `<datos>/programas/deshacer.json`; «Deshacer» devuelve el último cambio de
> ese programa.

*Rust · 1721 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `programs_cached` | `—` | `cachedProgramSettings` | [`src/components/ProgramsSettings.svelte`](../../../src/components/ProgramsSettings.svelte.md) |  |
| `programs_list` | `—` | `listProgramSettings` | [`src/components/ProgramsSettings.svelte`](../../../src/components/ProgramsSettings.svelte.md) |  |
| `programs_set` | `program: String, id: String, value: String` | `setProgramSetting` | [`src/components/ProgramsSettings.svelte`](../../../src/components/ProgramsSettings.svelte.md) |  |
| `programs_undo` | `program: String` | `undoProgramSetting` | [`src/components/ProgramsSettings.svelte`](../../../src/components/ProgramsSettings.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SettingKind` | enumeración | Qué clase de control pinta Ajustes. |
| `SettingOption` | estructura | — |
| `ProgramSetting` | estructura | — |
| `ProgramSection` | estructura | — |
| `PROFILE_BLOCK_START` | constante | — |
| `PROFILE_BLOCK_END` | constante | — |
| `PS_INTEGRATION_ID` | constante | El ajuste que carga el perfil `.ps1` propio de WTerminal (11-12, Romen: «integración por un perfil .ps1 propio»). El `profile.ps1` del usuario solo lleva, dentro del bloque de WTerminal, la línea que lo carga; lo demás vive en un archivo de WTerminal que se reescribe al arrancar. |
| `ps_integration_path` | función | Dónde está el perfil `.ps1` de WTerminal. |
| `ps_integration_script` | función | El perfil `.ps1` de WTerminal: las funciones que usan el contrato público (`wterminal open\|run`, `app/open_contract.rs`) desde cualquier PowerShell. |
| `write_ps_integration_script` | función | Escribe (o pone al día) el perfil `.ps1` de WTerminal, con BOM para que Windows PowerShell 5 lea bien las tildes. Devuelve su ruta. |
| `profile_block_values` | función | Valores guardados en el bloque del perfil: `# wt:<id>=<valor>`. |
| `profile_with_block` | función | El perfil con el bloque de WTerminal puesto al día. Lo de fuera del bloque no se toca; sin ningún valor, el bloque desaparece. |
| `refreshed_profile` | función | El perfil con el bloque de WTerminal reescrito, en su sitio, con las órdenes de esta versión para los mismos valores. `None` si no hay bloque o ya está al día. 07-12: «Salida en UTF-8» dejaba `[Text.Encoding]::UTF8` (con BOM) en los perfiles; al arrancar se cambia sin que el usuario tenga que volver a marcar la casilla. |
| `find_setting` | función | — |
| `sections_template` | función | Las secciones sin valores: lo que se puede ajustar de cada programa. |
| `program_available` | función | — |
| `read_all` | función | Todos los valores de un programa, con una sola orden donde se puede. |
| `read` | función | — |
| `write` | función | — |
| `refresh_profile_blocks` | función | Pone al día el bloque de WTerminal en los dos `profile.ps1` ([`refreshed_profile`]). Un perfil sin bloque no se toca. |
| `read_all` | función | — |
| `refresh_profile_blocks` | función | — |
| `program_available` | función | — |
| `read` | función | — |
| `write` | función | — |
| `RECOMMENDED` | constante | Valores que WTerminal recomienda y pone solo (22-11, Romen: «si Git Bash está instalado o se instala después, que se le aplique ese ajuste por defecto»; «lo mismo para npm… deshabilitar la financiación»; WinGet sin telemetría). Cada uno UNA vez y solo si el usuario no lo tenía puesto: si luego lo cambia, no se vuelve a tocar. Se apaga con `applyProgramDefaults` (casilla en Ajustes › Programas). |
| `pending_recommended` | función | Qué recomendados quedan por aplicar: los que no se miraron aún. |
| `apply_recommended` | función | Aplica los recomendados de los programas instalados. Uno que aún no está instalado se queda pendiente y se aplica cuando lo esté. |
| `cached` | función | Lo último que se leyó, para pintar la pestaña al momento (22-11, Romen: «cachea las preferencias, como los entornos, para evitar tantos tiempos de carga»). Lo de ahora llega después con `programs_list`. |
| `warm_up` | función | Al arrancar, en segundo plano y sin prisa: los recomendados y la caché, así la pestaña Programas abre ya al día. |
| `list` | función | Las secciones con sus valores actuales. Cada programa se lee en su hilo: npm y pip tardan uno o dos segundos por ajuste y, uno detrás de otro, la pestaña tardaba en abrir (22-11). |
| `set` | función | — |
| `undo` | función | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`applyProgramDefaults`

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](i18n.rs.md), [`src-tauri/src/config/paths.rs`](paths.rs.md), [`src-tauri/src/config/preferences.rs`](preferences.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/packages/actions.rs`](../packages/actions.rs.md), [`src-tauri/src/platform/first_run.rs`](../platform/first_run.rs.md), [`src-tauri/src/platform/path_integration.rs`](../platform/path_integration.rs.md), [`src-tauri/src/platform/windows_integration.rs`](../platform/windows_integration.rs.md)

**Lo usan:** [`src-tauri/src/app/external_open.rs`](../app/external_open.rs.md), [`src-tauri/src/platform/first_run.rs`](../platform/first_run.rs.md)

## Lo que garantizan sus pruebas

14 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Cada texto de los programas esta traducido
- Cada ajuste del catalogo cumple el criterio
- La documentacion nombra cada programa y cada ajuste
- Las teclas de powershell van despues del modo de edicion
- La lista de git se lee de una vez
- Los recomendados se aplican una vez por ajuste
- El bloque del perfil no toca lo demas
- Un perfil vacio solo lleva el bloque
- El bloque antiguo del perfil se pone al dia en su sitio
- Los recomendados incluyen utf8 y rutas largas y no tocan la coautoria
- El perfil de wterminal se carga con una sola linea
- Los valores no validos no llegan al perfil
- Se validan los valores antes de guardar
- Deshacer guarda el valor anterior por programa
