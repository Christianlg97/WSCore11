# WTerminal · Flujo: ejecutar un script de la Biblioteca

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Ejecutar un script

> De pulsar «Ejecutar» en un script de la Biblioteca a verlo correr en la shell
> adecuada.

## Lo que ve el usuario

1. Abre la Biblioteca (`:panel scripts`), busca el script y pulsa
   «Ejecutar» (con argumentos si quiere, o como administrador).
2. Si es un `.ps1` y la pestaña activa es cmd, el script **no** se escribe en
   cmd: se usa una pestaña de PowerShell (o se abre una).
3. El script corre a la vista, en su carpeta.

## La cadena, paso a paso

| # | Dónde | Qué pasa |
|---|---|---|
| 1 | [`ScriptsPanel.svelte`](../referencia/codigo/src/components/ScriptsPanel.svelte.md) | Los tipos que se pueden marcar llegan del backend ([`scripts/types.rs`](../referencia/codigo/src-tauri/src/scripts/types.rs.md), a partir de la tabla común): la ventana no tiene lista propia. La lista sale del último escaneo (`scripts_list`, o `scripts_list_here` para «Ruta actual»): solo lo que el backend encontró en las carpetas permitidas, con sus filtros y profundidad. |
| 2 | `api.ts` › `runScript` → [`panel_commands.rs`](../referencia/codigo/src-tauri/src/app/panel_commands.rs.md) › `scripts_run` | **La ruta tiene que estar en la lista blanca del último escaneo** (`visible_item`): una ruta que no enseñó el panel se rechaza. Es la regla de todo el módulo: la ventana nunca manda una ruta que el backend no le haya dado antes. |
| 3 | [`run_rule.rs`](../referencia/codigo/src-tauri/src/app/run_rule.rs.md) › `RunRule::of` | Decide con qué orden se ejecuta: la que puso el usuario para esa extensión (`scriptRunCommands`, `mysh=mysh {file}`), la de su fila de `scripts/runners.rs` (`.rs`, `.jl`, `.sqlite`, `.wsl`…) o la del lanzador de scripts. Es la misma regla de `wterminal run` y del Explorador. |
| 4 | `scripts_run` y [`scripts/launch.rs`](../referencia/codigo/src-tauri/src/scripts/launch.rs.md) | Elige la shell: un REPL no puede lanzarlo; un script pide una familia (`environment_kinds_for_script`: PowerShell para `.ps1`, cmd para `.bat`/`.cmd`, una shell POSIX para `.sh`, prefiriendo WSL a Git Bash si la hay) y lo demás vale en la que haya. Si la pestaña no sirve, busca otra que sí o crea una (`create_tab`). La ruta va citada para esa shell, con los argumentos detrás; «Admin» la ejecuta en una consola de administrador (`elevated`; en Unix, `sudo`). |
| 5 | [`tabs.rs`](../referencia/codigo/src-tauri/src/terminal/tabs.rs.md) | La escribe en la pestaña elegida, a la vista, y la activa. Los scripts reciben `LTERMINAL_LANGUAGE` con el idioma de la interfaz para elegir sus textos. |

## El nombre del archivo nunca se ejecuta

- **La ruta va citada para la shell que la recibe.** Entre comillas dobles, bash
  y PowerShell ejecutan lo que haya en `$(…)`, y PowerShell cierra el texto
  también con las comillas tipográficas: con algo de eso en el nombre, la ruta va
  en comillas simples.
- **Un `.bat` desde Git Bash lo ejecuta cmd**, y Git Bash solo pone comillas a lo
  que lleva espacios. Con un nombre como `a&orden.bat`, o si el programa que abre
  el archivo es un `.bat` (`sml`), la orden entera viaja en `WTERMINAL_RUN` y cmd
  la lee de ahí, ya citada. También arregla los `.bat` de carpetas con espacios
  (`C:\Program Files (x86)\…`).
- **`bash` escrito en cmd o PowerShell** es el de WSL si está instalado, que no
  entiende `/c/…`: se usa la ruta del bash de Git.

- **Como administrador** en Windows todo script va a la misma consola:
  `Start-Process cmd -Verb RunAs` con `/k "cd /d <carpeta> && <orden>"`. La orden
  está escrita para cmd, sea cual sea la pestaña, y desde cmd o Git Bash sus
  comillas van como `[char]34` para no cerrar las de `-Command "…"`.
- **Esa consola no recibe el `PATH` de la pestaña**, solo el de Windows: un
  programa que encuentra WTerminal por su cuenta va con su ruta entera. Las
  variables de los lenguajes que instala (`RUSTUP_HOME`, `ELAN_HOME`…) le llegan
  por el usuario, donde las publica la integración con el `PATH`; con ella apagada,
  esos lenguajes no encuentran allí su versión. Una carpeta de red entra con
  `pushd`, que cmd sí admite.

## Qué lo prueba

- Rust: las de `scripts/types.rs` fallan si una extensión de la tabla no sale en
  el panel o sale dos veces; las de `app/run_rule.rs`, si algo que el panel deja
  ejecutar no tiene orden en cmd, PowerShell o Git Bash, también como
  administrador. Las demás de `scripts/` (tipos reconocidos, la orden de cada intérprete, citado de rutas con espacios y comillas, el escáner con sus topes) y `npm run test:runners`, que ejecuta de verdad un archivo de cada tipo en cmd, PowerShell y Git Bash. `npm run test:elevation` hace lo mismo como administrador.
- E2E: `library-types` (los tipos de la tabla en el panel, una herramienta de
  Rust y una orden propia ejecutadas, y el código de un proyecto sin ofrecer),
  `components-library-at-once` (varios scripts de la Biblioteca seguidos) y `full`.

## Para profundizar

- [Biblioteca de scripts](../uso/biblioteca/README.md) y [dónde se ejecuta un script](../uso/biblioteca/donde-se-ejecuta-un-script.md)
- «Ejecutar en WTerminal» desde el Explorador usa la misma regla: [abrir desde fuera](abrir-desde-fuera.md)
