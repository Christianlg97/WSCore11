# `src-tauri/src/packages/aliases.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/packages/aliases.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Nombres equivalentes de herramientas/paquetes.

**Lo que dice el propio archivo:**

> Alias `install`, `update`, `upgrade`, `uninstall`, `remove` y `search`
> traducidos al gestor de paquetes REAL del entorno de cada pestaña, para que
> el mismo vocabulario funcione en cmd, PowerShell, Git Bash, WSL, Linux y
> macOS.
>
> Port de `electron/main/packageAliases.js`.
>
> Dos estrategias, según lo que se pueda saber:
>   - Windows: el gestor (winget/choco/scoop) se resuelve en el backend al
>     crear la pestaña, porque cmd no permite encadenar condicionales dentro
>     de una macro doskey de forma legible.
>   - Unix (bash/zsh/sh/fish y todo lo que corre dentro de WSL): la elección
>     se hace EN LA PROPIA SHELL al invocar el alias. Así una distro WSL que
>     todavía no se había sondeado, o un contenedor, siguen resolviendo su
>     gestor correcto sin que la app tenga que adivinarlo.
>
> Como el resto de la aplicación, estos alias solo escriben un comando normal:
> se ve lo que se ejecuta y se puede cancelar con Ctrl+C.

*Rust · 618 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PACKAGE_ALIAS_NAMES` | constante | Nombres que estos alias ocupan: la inicialización los reserva para que ningún script del usuario los pise sin querer. |
| `Action` | enumeración | — |
| `WindowsManager` | estructura | — |
| `WINDOWS_MANAGERS` | estática | Cada acción es el comando SIN los paquetes; los argumentos del usuario se añaden detrás (doskey `$*`, PowerShell `@args`, `"$@"` en Unix, `$argv` en fish). |
| `windows_manager_by_id` | función | — |
| `detect_windows_manager` | función | El gestor de paquetes de Windows que hay instalado, en orden de preferencia. |
| `build_package_alias_lines` | función | Las líneas de alias de paquetes para esta shell. |

## Relaciones

**Usa:** [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/terminal/aliases.rs`](../terminal/aliases.rs.md)

**Lo usan:** [`src-tauri/src/terminal/aliases.rs`](../terminal/aliases.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)

## Lo que garantizan sus pruebas

13 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Cmd usa doskey con el gestor detectado
- Sin gestor en windows los alias explican el problema
- Remove y uninstall hacen lo mismo
- Dentro de wsl manda el gestor de la distro no el de windows
- Powershell fuera de windows resuelve el gestor en la sesion
- Brew nunca se ejecuta con sudo
- Buscar no pide privilegios en ningun gestor
- Install cede el paso al binario de coreutils
- Fish no encadena con doble ampersand
- Update sin argumentos actualiza todo en las tres familias
- Un repl no recibe alias de paquetes
- El gestor de windows se detecta en orden de preferencia
- Cada familia define los seis nombres
