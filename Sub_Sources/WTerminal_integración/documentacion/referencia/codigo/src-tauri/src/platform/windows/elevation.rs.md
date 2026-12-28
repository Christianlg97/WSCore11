# `src-tauri/src/platform/windows/elevation.rs`

[Documentación](../../../../../../README.md) › [Referencia del código](../../../../README.md) › `src-tauri/src/platform/windows/elevation.rs`

**Qué es** (del [mapa del código](../../../../../../arquitectura/mapa-del-codigo/README.md)): Token efectivo (`is_process_elevated`), modo del sudo de Windows leído del registro (`WindowsSudo`), ruta de gsudo, citado de argumentos con las reglas de `CommandLineToArgvW` y `run_elevated` (ShellExecuteW «runas»; el código 5 es el UAC cancelado).

**Lo que dice el propio archivo:**

> Token efectivo de WTerminal y elevación bajo demanda.
>
> Cuando hace falta ser administrador WTerminal se relanza con UAC:
> «Reiniciar como administrador» en Ajustes, al arrancar si el usuario eligió
> «Iniciar siempre como administrador», o Windows lo eleva si el usuario puso
> la marca RUNASADMIN desde Ajustes. Para volver atrás, `run_unelevated` le
> pide al Explorador, que no está elevado, que abra la copia nueva. NSudo, que
> exige un proceso padre elevado (sin él termina con -1), se abre a través de
> gsudo o del sudo de Windows en modo «en línea» si están disponibles: piden el
> UAC y la shell elevada queda dentro de la misma pestaña, sin elevar el resto
> de la app.

*Rust · 594 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `is_process_elevated` | función | Devuelve si el proceso actual tiene un token administrativo efectivo. |
| `WindowsSudo` | enumeración | Modo del sudo integrado de Windows 11 (`HKLM\SOFTWARE\Microsoft\Windows\ CurrentVersion\Sudo`, valor `Enabled`). |
| `WindowsSudo::from_registry` | función | — |
| `WindowsSudo::as_str` | función | — |
| `windows_sudo_path` | función | — |
| `windows_sudo` | función | — |
| `gsudo_path` | función | gsudo, en el PATH o, si no, donde lo deja su instalación (`gsudo_known_location`, desde `path_env::which`). |
| `gsudo_known_location` | función | gsudo instalado pero fuera del PATH de este proceso: lo usa `path_env::which`, así que lo ven igual el aviso, las acciones de administrador, el panel de dependencias y NSudo. |
| `quote_windows_arg` | función | Un argumento de línea de órdenes de Windows con las reglas de `CommandLineToArgvW`: comillas si hace falta, y las barras invertidas que preceden a una comilla (o al cierre) se duplican. |
| `run_elevated_wait` | función | Como [`run_elevated`], pero espera a que termine y devuelve su código: lo usa lo que tiene que saber el resultado (las consolas de administrador de la terminal predeterminada escriben en HKLM desde una copia elevada). |
| `run_elevated` | función | Lanza `executable` con UAC («runas»). Vuelve en cuanto Windows lo arranca o el usuario cancela el aviso; un error en ese caso deja todo como estaba. |
| `run_unelevated` | función | Abre `executable` SIN elevar aunque quien llama sea administrador. Un proceso elevado no puede soltar sus permisos y todo lo que lanza los hereda: se le pide al Explorador del escritorio, que no lo está, con la automatización de la shell (`IShellDispatch2::ShellExecute`). Si el Explorador también es administrador no hay sesión normal a la que volver. |

## Relaciones

**Usa:** [`src-tauri/src/infrastructure/path_env.rs`](../../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../../infrastructure/process.rs.md)

## Lo que garantizan sus pruebas

7 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El modo de sudo sale del registro y de que exista sudo exe
- Los argumentos se citan como los lee windows
- Cada argumento de una orden se cita aparte
- Sin elevar un ejecutable que no existe da error y no abre nada
- El explorador abre sin elevar con sus argumentos y su carpeta
- Gsudo fuera del path se busca donde lo deja cada instalacion
- Sin la union current vale la version mas alta de su carpeta
