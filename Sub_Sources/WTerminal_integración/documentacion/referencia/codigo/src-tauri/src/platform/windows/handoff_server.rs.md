# `src-tauri/src/platform/windows/handoff_server.rs`

[Documentación](../../../../../../README.md) › [Referencia del código](../../../../README.md) › `src-tauri/src/platform/windows/handoff_server.rs`

**Qué es** (del [mapa del código](../../../../../../arquitectura/mapa-del-codigo/README.md)): El servidor de traspaso de consolas (`wterminal.exe handoff-server`, COM `ITerminalHandoff3`): un proceso por consola; no traspasa las ocultas ni mezcla niveles de elevación; crea las tuberías y lanza `wterminal adopt --start` con `signal`/`reference` heredados, espera la conexión y se las devuelve a OpenConsole.

**Lo que dice el propio archivo:**

> El servidor de traspaso de consolas (15-12): WTerminal como terminal
> predeterminada de Windows.
>
> Cuando un programa de consola arranca sin terminal, conhost se lo pasa a
> OpenConsole (`DelegationConsole`), y este crea por COM el
> `DelegationTerminal` y le llama a `ITerminalHandoff3::EstablishPtyHandoff`.
> Ese servidor es `wterminal.exe handoff-server` (COM añade `-Embedding`):
> crea las dos tuberías VT, le pasa la consola a WTerminal con
> `wterminal adopt --start` (con `signal` y `reference` heredados) y se las
> devuelve a OpenConsole. Si el programa es una shell, escribe el banner en su
> consola antes de que empiece (`handoff_banner`). No se queda en medio: en
> cuanto COM suelta el objeto, el proceso termina.
>
> - Programas lanzados ocultos (`SW_HIDE`) no se traspasan.
> - Una consola elevada solo va a una WTerminal elevada: COM arranca el
>   servidor con el nivel de quien lo pide (registrado en HKLM para los
>   elevados, `default_terminal`), y todo lo que lanza lo hereda; el
>   `adopt` elevado habla con la tubería `.admin` o abre una WTerminal
>   elevada sin otro UAC. Si los niveles no coinciden, no se traspasa.
> - Si algo falla se devuelve un error y Windows sigue con su consola.
>
> Las interfaces son las de microsoft/terminal (src/host/proxy, MIT); su
> proxy COM es `WTerminalHandoffProxy.dll` (`src-tauri/handoff/`).

*Rust · 551 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SERVER_CLSID` | constante | CLSID del servidor (`default_terminal::SERVER_CLSID` en texto). |
| `TerminalStartupInfo` | estructura | `TERMINAL_STARTUP_INFO` de ITerminalHandoff.idl. Los BSTR son de quien llama: se leen, no se liberan. |
| `process_elevated` | función | Si el proceso `pid` está elevado; `None` si no se puede saber. |
| `tab_title` | función | El título de la pestaña: conhost manda la ruta entera del ejecutable; basta su nombre. Puro, para probarlo. |
| `should_hand_off` | función | Si un programa lanzado así se traspasa: los ocultos (`SW_HIDE` con `STARTF_USESHOWWINDOW`) no. Puro, para probarlo. |
| `serve` | función | `wterminal.exe handoff-server -Embedding`: atiende un traspaso y termina. |

## Relaciones

**Usa:** [`src-tauri/src/platform/default_terminal.rs`](../default_terminal.rs.md), [`src-tauri/src/platform/handoff_banner.rs`](../handoff_banner.rs.md), [`src-tauri/src/platform/mod.rs`](../mod.rs.md), [`src-tauri/src/system/mod.rs`](../../system/mod.rs.md), [`src-tauri/src/terminal/handoff.rs`](../../terminal/handoff.rs.md)

## Lo que garantizan sus pruebas

3 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El titulo es el nombre del programa
- Los programas ocultos no se traspasan
- El clsid del servidor coincide con el del registro
