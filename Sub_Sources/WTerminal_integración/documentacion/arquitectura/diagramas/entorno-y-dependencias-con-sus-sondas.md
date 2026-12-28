# WTerminal · Entorno y dependencias, con sus sondas

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Entorno y dependencias, con sus sondas

```mermaid
sequenceDiagram
    autonumber
    participant Panel as DependenciesPanel.svelte
    participant Cmd as packages/commands.rs
    participant Cat as packages/actions.rs<br/>get_install_actions
    participant Probe as sondas<br/>path_env · winget_probe<br/>ecosystem_probe
    participant Tabs as terminal/tabs.rs
    participant UI as terminal/<br/>console_ui.rs<br/>decorate
    Panel->>Cmd: install_list
    Cmd->>Cat: install_context + get_install_actions
    Cat-->>Cmd: catálogo con check_cmd y requires_cmd
    Cmd->>Probe: filter_available_actions_with_depth Fast
    Probe-->>Cmd: lo rápido: PATH, registro, carpetas conocidas
    Cmd-->>Panel: InstallList (build_list), ya se puede usar
    Cmd->>Probe: la pasada Full, por partes
    alt la sonda responde
        Probe-->>Cmd: instalado (con versión) o ausente
    else no responde a tiempo o no se puede saber
        Probe-->>Cmd: desconocido: la tarjeta no ofrece lo que no sabe
    end
    Cmd-->>Panel: estados al día (caché de estados)
    Panel->>Cmd: install_run(tabId, actionId)
    Cmd->>Cmd: shell_tab: ¿la pestaña es una shell real?
    alt es un REPL, una IA o no hay pestaña
        Cmd->>Tabs: abre una pestaña de cmd o PowerShell
    end
    opt la acción es un script de PowerShell
        Cmd->>Cmd: wrap_powershell_command
    end
    opt necesita administrador
        Cmd->>Cmd: elevated_environment_prefix: gsudo
    end
    Cmd->>UI: decorate con la cabecera y el cierre
    alt la shell es cmd
        UI-->>Cmd: una sola línea con cmd_framed
    else PowerShell o bash
        UI-->>Cmd: cabecera, orden y pausa al terminar
    end
    Cmd->>Tabs: write_command en la pestaña visible
    Note over Tabs: si la shell aún arranca,<br/>la orden espera<br/>en pending_commands
```

En cmd la orden visible es una sola línea:
`call "%WSTERM_UI%\ui-N-ini.cmd" & <orden real> & call "%WSTERM_UI%\ui-N-fin.cmd"`.
La cabecera y el cierre (con `if errorlevel`) viven en esos dos archivos de la
carpeta de sesión; `WSTERM_UI` la pone `spawn_pty` en el entorno de cada
pestaña.

**Sin barra de progreso (21-11).** La barra de progreso de PowerShell
(`Add-WindowsCapability`, `Invoke-WebRequest`, `Install-Module`…) se dibuja
arriba de la ventana, encima del banner, y al borrarse descolocaba el marco: la
cabecera salía después de la barra y el prompt antes de «completado» (captura
de Romen con «Instalar cliente SSH» desde cmd). `wrap_powershell_command` pone
`$ProgressPreference = 'SilentlyContinue'` delante de **todas** las acciones de
PowerShell; en una pestaña de PowerShell la preferencia del usuario se le
devuelve al acabar (`finally`). Las acciones de administrador (Permisos de
administrador y NSudo, 9.6) hacen lo mismo en su PowerShell elevado.

---

[← Detección de entornos y WSL](deteccion-de-entornos-y-wsl.md) · [Sugerencias, colores y temas →](sugerencias-colores-y-temas.md)
