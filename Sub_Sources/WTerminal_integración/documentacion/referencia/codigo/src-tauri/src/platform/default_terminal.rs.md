# `src-tauri/src/platform/default_terminal.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/default_terminal.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): WTerminal como terminal predeterminada de Windows (15-12): registra en HKCU (y en HKLM para las consolas de administrador, con UAC) el servidor de traspaso, su proxy COM y OpenConsole, y escribe `HKCU\Console\%%Startup` guardando lo de antes para devolverlo al quitar; estado para Ajustes (Windows 11 22H2+, archivos, Windows Terminal instalado), reparación al arrancar y desinstalación.

**Lo que dice el propio archivo:**

> WTerminal como terminal predeterminada de Windows (traspaso de consolas,
> 15-12).
>
> Lo que se pone (y se quita, con lo de antes guardado):
>
> - **Usuario (HKCU), sin administrador:** el servidor de traspaso
>   (`wterminal.exe handoff-server`, `platform/windows/handoff_server.rs`), su
>   proxy COM (`WTerminalHandoffProxy.dll`, junto al ejecutable), el
>   OpenConsole que lleva WTerminal (si nadie tiene ya ese CLSID en HKCU) y
>   `HKCU\Console\%%Startup` (`DelegationConsole` = OpenConsole,
>   `DelegationTerminal` = el servidor). Los valores que había se guardan en
>   `HKCU\Software\WTerminal\Handoff` y vuelven al quitar.
> - **Administrador (HKLM), opcional:** lo mismo en `HKLM\SOFTWARE\Classes`
>   (los procesos elevados no miran HKCU): así las consolas de administrador
>   van a una WTerminal de administrador. Pide UAC.
>
> Con Windows Terminal instalado funciona igual, pero Windows usa su
> OpenConsole (su paquete gana con el mismo CLSID) y elegir otra terminal en
> el ajuste de Windows lo desactiva: el estado lo dice (`windows_terminal`).
>
> Necesita Windows 11 22H2 (build 22621) o posterior.

*Rust · 1196 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `windows_default_terminal_set` | `enabled: bool` | `setDefaultTerminal` | [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../../../src/components/WindowsIntegrationSettings.svelte.md) |  |
| `windows_default_terminal_set_admin` | `enabled: bool` | `setDefaultTerminalAdmin` | [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../../../src/components/WindowsIntegrationSettings.svelte.md) |  |
| `windows_default_terminal_status` | `—` | `defaultTerminalStatus` | [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../../../src/components/WindowsIntegrationSettings.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SERVER_CLSID` | constante | El servidor de traspaso (`DelegationTerminal`). |
| `PROXY_CLSID` | constante | El proxy COM de las interfaces del traspaso. |
| `OPENCONSOLE_CLSID` | constante | El OpenConsole de Microsoft (el de Windows Terminal release y el del paquete ConPTY que lleva WTerminal): el `DelegationConsole`. |
| `PROXY_DLL` | constante | — |
| `OPENCONSOLE_EXE` | constante | — |
| `SERVER_ARG` | constante | La orden con la que COM arranca el servidor (y añade `-Embedding`). |
| `MIN_BUILD` | constante | Primera build de Windows con delegación de consola (Windows 11 22H2). |
| `PROXY_INTERFACES` | constante | Las interfaces que lleva el proxy: todas las versiones, como Windows Terminal, porque una sola DLL atiende a todas. |
| `server_command` | función | La orden de `LocalServer32` del servidor. |
| `class_entries` | función | Lo que hay que escribir para registrar el servidor y el proxy, como (clave relativa a `Classes`, valor, dato). Puro, para probarlo. |
| `previous_marker` | función | El valor que se guarda de antes (`-` si no había). |
| `previous_value` | función | Lo guardado como valor a devolver (`None` = borrar). |
| `DefaultTerminalHandoff` | estructura | El estado, para Ajustes y `:default-terminal`. |
| `DefaultTerminalHandoff::switchable` | función | Si se puede cambiar en este Windows con esta copia. |
| `supported` | función | Windows 11 22H2 o posterior. |
| `windows_terminal_installed` | función | Windows Terminal (o su Preview) instalado para este usuario. |
| `of_this_copy` | función | Este ejecutable, y el proxy y OpenConsole junto a él o, en el portable de un solo archivo, en su caché. |
| `missing` | función | Los nombres de los que faltan. |
| `enabled` | función | Las consolas nuevas del usuario se abren en WTerminal. |
| `admin` | función | Las consolas de administrador también. |
| `enable` | función | Las consolas del usuario pasan a WTerminal; lo que había elegido se guarda para devolverlo. |
| `enable_by_default` | función | De fábrica, si Windows decide solo: la terminal que eligió el usuario se queda. Devuelve si se encendió. |
| `disable` | función | Windows vuelve a lo que tenía elegido. Si después se eligió otra terminal, se queda esa. |
| `set_machine` | función | Las consolas de administrador, para todos los usuarios. Hay que ser administrador. |
| `repair` | función | Al arrancar: si Windows tiene elegida WTerminal y lo registrado no funciona (el portable cambió de versión, se movió la carpeta, un antivirus borró una parte), se registra con esta copia. Lo de otra que existe y funciona no se toca. Devuelve lo que arregló. |
| `remove` | función | Desinstalación: lo de esta copia y lo de las que ya no existen; lo de administrador, solo si el desinstalador lo es. |
| `status` | función | — |
| `enable_by_default` | función | Lo de fábrica (`Handoff::enable_by_default`), si este Windows lo admite. |
| `set_enabled` | función | Enciende o apaga el traspaso para este usuario. |
| `set_admin` | función | Las consolas de administrador (HKLM). Sin elevar, se pide UAC y se espera a la copia elevada (`integration set default-terminal-admin`). |
| `repair_at_startup` | función | Al arrancar (`Handoff::repair`). |
| `uninstall_cleanup` | función | Al desinstalar (`Handoff::remove`). |
| `status` | función | — |
| `set_enabled` | función | — |
| `set_admin` | función | — |

## Relaciones

**Usa:** [`src-tauri/src/config/single_file.rs`](../config/single_file.rs.md), [`src-tauri/src/platform/mod.rs`](mod.rs.md), [`src-tauri/src/platform/registry_hive.rs`](registry_hive.rs.md), [`src-tauri/src/platform/traits.rs`](traits.rs.md), [`src-tauri/src/platform/windows_shell_extras.rs`](windows_shell_extras.rs.md)

**Lo usan:** [`src-tauri/src/app/startup.rs`](../app/startup.rs.md), [`src-tauri/src/platform/script_associations.rs`](script_associations.rs.md), [`src-tauri/src/platform/windows/handoff_server.rs`](windows/handoff_server.rs.md), [`src-tauri/src/platform/windows_shell_extras.rs`](windows_shell_extras.rs.md)

## Lo que garantizan sus pruebas

16 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Encenderla y apagarla deja todo como estaba
- De fabrica se enciende si windows decide solo
- Si despues se eligio otra terminal se queda esa
- Lo de windows terminal vuelve a su sitio
- Un openconsole que ya no esta se cambia por el nuestro
- Sin sus archivos no se registra nada
- Se repara lo que borro un antivirus
- Si la copia registrada ya no existe la releva esta
- Apagada no se repara
- Una instalacion a medias devuelve la terminal apartada
- Las consolas de administrador van aparte
- Al desinstalar no queda nada de esta copia
- Al desinstalar una copia se queda lo de la otra
- El registro lleva servidor proxy y las cinco interfaces
- Lo de antes se guarda y vuelve igual
- Los clsid tienen el formato del registro
