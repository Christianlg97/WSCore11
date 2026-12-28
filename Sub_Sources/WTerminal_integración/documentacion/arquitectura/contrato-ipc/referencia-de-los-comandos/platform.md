# WTerminal · `platform` (19)

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Arquitectura](../../README.md) › [Contrato IPC](../README.md) › [Referencia de los comandos IPC](README.md)

## `platform` (19)

| Comando | Archivo | Parámetros | Devuelve | En `api.ts` | Qué hace |
|---|---|---|---|---|---|
| `windows_integration_status` | `platform/windows_integration.rs` | — | `WindowsIntegrationStatus` | `getWindowsIntegration` | Estado de la integración con Windows: menús «Abrir con WTerminal», `wterminal://`, App Paths, NSudo/gsudo/sudo, la marca RUNASADMIN y `extras` (abrir como administrador, buscador, asociaciones de scripts, terminal predeterminada y tubería de control). |
| `desktop_integration_status` | `platform/desktop_entry.rs` | — | `DesktopIntegrationStatus` | `getDesktopIntegration` | «Abrir con LTerminal» en el gestor de archivos de Linux (17-11). |
| `desktop_integration_set` | `platform/desktop_entry.rs` | `enabled: bool` | `Result<DesktopIntegrationStatus, String>` | `setDesktopIntegration` | Linux: crea o quita la entrada `.desktop` que abre la AppImage desde el menú de aplicaciones. |
| `windows_integration_reset` | `platform/windows_integration.rs` | — | `Result<WindowsIntegrationStatus, String>` | `resetWindowsIntegration` | «Restablecer › Integración con Windows»: quita los menús, las extensiones y la terminal predeterminada de este usuario y los vuelve a poner como la primera vez. |
| `app_restart_as_admin` | `platform/windows_integration.rs` | — | `Result<(), String>` | `restartAsAdmin` | «Reiniciar como administrador» de Ajustes. |
| `app_restart_unelevated` | `platform/windows_integration.rs` | — | `Result<(), String>` | `restartUnelevated` | «Reiniciar sin permisos de administrador» de Ajustes. |
| `windows_run_as_admin_set` | `platform/windows_integration.rs` | `enabled: bool` | `Result<WindowsIntegrationStatus, String>` | `setRunAsAdminFlag` | el escudo opcional del ejecutable (Ajustes → Permisos de administrador). |
| `windows_integration_item_set` | `platform/windows_integration.rs` | `item: String`<br>`enabled: bool` | `Result<WindowsIntegrationStatus, String>` | `setWindowsIntegrationItem` | Enciende o apaga un elemento de la integración (11-12): `admin-menu`, `search` o `assoc.<ext>.<run\|open\|default>`; lo mismo que `wterminal integration set`. Devuelve el estado leído del registro. |
| `windows_default_terminal_settings` | `platform/windows_integration.rs` | — | `Result<(), String>` | `openDefaultTerminalSettings` | Abre el ajuste de Windows de la terminal predeterminada (Sistema › Para programadores › Terminal). |
| `windows_default_apps_settings` | `platform/windows_integration.rs` | — | `Result<(), String>` | `openDefaultAppsSettings` | Abre la página de WTerminal en Configuración › Aplicaciones predeterminadas, donde Windows deja elegirla para cada extensión. |
| `windows_sudo_status` | `platform/windows_integration.rs` | — | `WindowsSudoStatus` | `windowsSudoStatus` | Si el sudo de Windows existe (`System32\sudo.exe`) y su modo (`Enabled` de `HKLM\…\Sudo`: 1 ventana nueva, 2 sin entrada, 3 en línea). |
| `windows_sudo_enable` | `platform/windows_integration.rs` | — | `Result<WindowsSudoStatus, String>` | `enableWindowsSudo` | `sudo config --enable normal` como administrador (UAC); devuelve el estado que queda. |
| `windows_sudo_disable` | `platform/windows_integration.rs` | — | `Result<WindowsSudoStatus, String>` | `disableWindowsSudo` | `sudo config --enable disable` como administrador (UAC): lo que se activa se puede quitar (15-12); devuelve el estado que queda. |
| `windows_default_terminal_status` | `platform/default_terminal.rs` | — | `DefaultTerminalHandoff` | `defaultTerminalStatus` | WTerminal como terminal predeterminada de Windows (15-12): si el sistema la admite (Windows 11 22H2+), si están el proxy y OpenConsole, si está encendida para el usuario y para las consolas de administrador, si hay Windows Terminal (usa su OpenConsole) y en qué shells está el paso del banner. |
| `windows_default_terminal_set` | `platform/default_terminal.rs` | `enabled: bool` | `Result<DefaultTerminalHandoff, String>` | `setDefaultTerminal` | Enciende o apaga el traspaso para el usuario (HKCU): servidor, proxy, OpenConsole y `HKCU\Console\%%Startup`, guardando lo de antes para devolverlo al apagar; pone o quita el paso del banner en las shells. |
| `windows_default_terminal_set_admin` | `platform/default_terminal.rs` | `enabled: bool` | `Result<DefaultTerminalHandoff, String>` | `setDefaultTerminalAdmin` | Las consolas de administrador (HKLM): sin elevar pide el UAC y espera a la copia elevada (`integration set default-terminal-admin`). Van a una WTerminal elevada, nunca a una sin elevar. || `windows_default_terminal_settings` | `platform/windows_integration.rs` | — | `Result<(), String>` | `openDefaultTerminalSettings` | Abre el ajuste de Windows de la terminal predeterminada (`ms-settings:developers`). |
| `windows_choices_apply` | `platform/first_run.rs` | `path: bool, explorer: bool, default_terminal: bool` | `Result<(), String>` | `windowsChoicesApply` | Lo que se marca en la guía del primer arranque de una copia sin instalar: PATH, menús del Explorador y terminal predeterminada. Lo aplica y guarda la respuesta; hasta entonces no se apunta nada en Windows. |
| `path_integration_status` | `platform/path_integration.rs` | — | `Result<PathIntegrationStatus, String>` | `getPathIntegration` | Si WTerminal está en el PATH del usuario y qué variables de herramientas publicó. |
| `path_integration_set` | `platform/path_integration.rs` | `enabled: bool` | `Result<PathIntegrationStatus, String>` | `setPathIntegration` | Añade o quita WTerminal (y las herramientas de la carpeta propia) del PATH del usuario. |

---

[← `packages` (8)](packages.md) · [`projects` (63) →](projects.md)
