# `src-tauri/src/platform/windows_integration.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/windows_integration.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Estado y activación de integración Windows (menús, App Paths, `wterminal://`) y de los permisos de administrador: `WindowsIntegrationStatus` lleva `elevated`, `nsudoLauncher`, `gsudoPath` y `windowsSudo`; `StartElevation::should_relaunch` decide «Iniciar siempre como administrador»; `relaunch_elevated` y el IPC `app_restart_as_admin` relanzan con `--elevated-relaunch`; `relaunch_unelevated` y el IPC `app_restart_unelevated` vuelven sin permisos (con `unelevated_restart_blocker` como guarda).

**Lo que dice el propio archivo:**

> Integración de WTerminal con Windows, siempre por usuario (HKCU): el estado
> que ve Ajustes, cada interruptor y lo que se hace al arrancar y al
> desinstalar. Los menús y App Paths están en `explorer_menus`; las
> extensiones, en `script_associations`; el buscador y lo de fábrica, en
> `windows_shell_extras`; la terminal predeterminada, en `default_terminal`.

*Rust · 786 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `app_restart_as_admin` | `—` | `restartAsAdmin` | [`src/App.svelte`](../../../src/App.svelte.md), [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | `app:restartAsAdmin`: «Reiniciar como administrador» de Ajustes. |
| `app_restart_unelevated` | `—` | `restartUnelevated` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | `app:restartUnelevated`: «Reiniciar sin permisos de administrador» de Ajustes. Un proceso elevado no puede soltar sus permisos: se abre otra copia sin elevar y esta se cierra. |
| `windows_default_apps_settings` | `—` | `openDefaultAppsSettings` | [`src/components/WindowsIntegrationSettings.svelte`](../../../src/components/WindowsIntegrationSettings.svelte.md) | `windows:defaultAppsSettings`: la página de WTerminal en Aplicaciones predeterminadas, donde Windows deja elegirla para cada extensión. |
| `windows_default_terminal_settings` | `—` | `openDefaultTerminalSettings` | [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../../../src/components/WindowsIntegrationSettings.svelte.md) | `windows:defaultTerminalSettings`: abre el ajuste de Windows de la terminal predeterminada (Sistema › Para programadores › Terminal). |
| `windows_integration_item_set` | `item: String, enabled: bool` | `setWindowsIntegrationItem` | [`src/components/WindowsIntegrationSettings.svelte`](../../../src/components/WindowsIntegrationSettings.svelte.md) | `windows:integrationItem`: un elemento de la integración desde Ajustes. |
| `windows_integration_reset` | `—` | `resetWindowsIntegration` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | «Restablecer › Integración con Windows»: los menús, las extensiones y la terminal predeterminada de este usuario, como la primera vez. |
| `windows_integration_status` | `—` | `getWindowsIntegration` | [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../../../src/components/WindowsIntegrationSettings.svelte.md) | La primera vez busca en el PATH los programas de todas las extensiones y puede tardar medio segundo: Ajustes no lo espera para enseñarse. |
| `windows_run_as_admin_set` | `enabled: bool` | `setRunAsAdminFlag` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) | `windows:runAsAdminFlag`: el escudo opcional del ejecutable (Ajustes → Permisos de administrador). |
| `windows_sudo_disable` | `—` | `disableWindowsSudo` | [`src/components/WindowsIntegrationSettings.svelte`](../../../src/components/WindowsIntegrationSettings.svelte.md) | `windows:sudoDisable`: lo que se activa se puede quitar (15-12, Romen: «hay opción para habilitar sudo de Windows, pero no para quitarlo»). `sudo config --enable disable`, con el UAC. WTerminal sigue usando gsudo o una ventana de administrador para lo que lo necesite. |
| `windows_sudo_enable` | `—` | `enableWindowsSudo` | [`src/components/WindowsIntegrationSettings.svelte`](../../../src/components/WindowsIntegrationSettings.svelte.md) | `windows:sudoEnable`: activa el sudo de Windows «en línea» con `sudo config --enable normal`, como administrador (Windows pide el UAC). Devuelve el estado que queda. |
| `windows_sudo_status` | `—` | `windowsSudoStatus` | [`src/components/WindowsIntegrationSettings.svelte`](../../../src/components/WindowsIntegrationSettings.svelte.md) | `windows:sudoStatus` |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `WindowsIntegrationStatus` | estructura | — |
| `layers_with_run_as_admin` | función | Valor de `Layers` con la marca RUNASADMIN puesta o quitada, conservando las demás marcas (`~ WIN8RTM RUNASADMIN`). `None` si no queda ninguna: entonces el valor se borra en vez de dejarlo vacío. |
| `set_run_as_admin_flag` | función | Pone o quita la marca RUNASADMIN de este ejecutable, solo para el usuario actual. Es la alternativa a «Iniciar siempre como administrador» para quien quiere el escudo en el icono: Windows pide el UAC antes de abrirlo. |
| `status` | función | — |
| `status` | función | — |
| `automated` | función | Las pruebas (E2E y el smoke de la build) nunca registran su ejecutable temporal en el perfil real del usuario. |
| `should_auto_enable` | función | Se activa sola si nadie la ha apagado y no hay nada registrado: si ya está (también si es de otra copia, como un portable), se deja como está. |
| `ensure_default_enabled` | función | Al arrancar: los menús, App Paths, `wterminal://`, el buscador y las extensiones se registran solos salvo que el usuario los haya apagado, y lo registrado se pone al día. |
| `ensure_default_enabled` | función | — |
| `set_enabled` | función | — |
| `set_enabled` | función | — |
| `uninstall_cleanup` | función | Desinstalación: quita todo lo que registró esta copia y lo de las que ya no existen; lo de otra que sigue existiendo se queda. |
| `set_item` | función | Enciende o apaga un elemento de la integración: `menus`, `any-file`, `admin-menu`, `search`, los de la terminal predeterminada, `assoc.<ext>.<run\|open\|default>` o `assoc-group.<grupo>.<run\|open\|default>`. Es lo mismo que `wterminal integration set <elemento> on\|off`. |
| `set_item` | función | — |
| `WindowsSudoStatus` | estructura | El sudo de Windows (Windows 11 24H2 y posteriores): si existe y en qué modo está. WTerminal lo usa para reintentar como administrador lo que lo pide («Actualizar todo con winget», acciones de administrador) cuando no hay gsudo, y solo «en línea» (`normal`) puede escribir en la misma pestaña. |
| `sudo_mode_name` | función | El valor `Enabled` de `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Sudo` a su nombre de `sudo config`. |
| `sudo_config_script` | función | La orden elevada que deja el sudo de Windows en `mode` (`normal` o `disable`): `sudo config --enable <mode>` con el UAC, en PowerShell. |
| `ELEVATED_RELAUNCH_ARG` | constante | Argumento que marca una copia ya relanzada como administrador: evita volver a pedir el UAC en bucle si algo falla. |
| `StartElevation` | estructura | Lo que decide «Iniciar siempre como administrador» al arrancar. |
| `StartElevation::should_relaunch` | función | Relanzar solo si el usuario lo pidió, no es ya administrador y no es un relanzamiento ni una prueba automática. |
| `elevated_relaunch_arguments` | función | Argumentos para la copia elevada: los mismos con los que se abrió esta, más la marca de relanzamiento. |
| `relaunch_elevated` | función | Abre otra copia de WTerminal como administrador (UAC). Si se lanzó, quien llama cierra esta copia; con el aviso cancelado vuelve un error y todo sigue como estaba. |
| `unelevated_relaunch_arguments` | función | Argumentos para la copia sin elevar: los mismos con los que se abrió esta, sin la marca del relanzamiento elevado. |
| `unelevated_restart_blocker` | función | Por qué no se puede volver a una copia sin elevar, o `None` si se puede: solo si esta es administrador y nada la volvería a elevar al abrirse. |
| `relaunch_unelevated` | función | Abre otra copia de WTerminal sin elevar (con el token del Explorador). Si se lanzó, quien llama cierra esta copia. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`startAsAdmin`

## Relaciones

**Usa:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md)

**Lo usan:** [`src-tauri/src/app/external_open.rs`](../app/external_open.rs.md), [`src-tauri/src/app/open_contract.rs`](../app/open_contract.rs.md), [`src-tauri/src/app/startup.rs`](../app/startup.rs.md), [`src-tauri/src/config/programs.rs`](../config/programs.rs.md), [`src-tauri/src/lib.rs`](../lib.rs.md)

## Lo que garantizan sus pruebas

10 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El modo de sudo de windows sale con su nombre de sudo config
- El sudo de windows se activa y se desactiva con la misma orden
- Los menus se activan solos salvo que se hayan apagado
- La marca runasadmin se pone y quita sin tocar las demas
- Solo se relanza si se pidio y no es admin ni relanzamiento ni prueba
- La copia elevada recibe los mismos argumentos y una sola marca
- La copia sin elevar pierde la marca y conserva lo demas
- Solo se vuelve sin elevar si nada lo volveria a elevar
- Fuera de windows la integracion se declara no disponible
- Fuera de windows no intenta escribir el registro
