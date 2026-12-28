# `src-tauri/src/terminal/spawn_cwd.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/spawn_cwd.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Selección segura del cwd de una sesión nueva.

**Lo que dice el propio archivo:**

> Con qué directorio se lanza el proceso de una pestaña nueva.
>
> Port de `electron/main/spawnCwd.js`.
>
> Cada shell traduce sola el directorio del proceso a su propia convención
> (cmd y PowerShell lo usan tal cual, Git Bash lo ve como `/c/...`, WSL como
> `/mnt/c/...`), así que heredar la carpeta es simplemente lanzar el pty ahí.
> No hace falta escribir ningún `cd` en la terminal ni usar `wsl --cd`.

*Rust · 115 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `usable_spawn_cwd` | función | Devuelve el directorio heredado si de verdad sirve para este entorno, o `None` para que el llamante caiga al home: - los contenedores y los dispositivos ADB no comparten el sistema de archivos del host (Docker monta una carpeta fija en `/workspace`), - las rutas UNC (`\\wsl$\...`, unidades de red) no valen como directorio actual: cmd.exe no las admite y CreateProcess puede fallar, - y la carpeta tiene que existir todavía. |
| `resolve_spawn_cwd` | función | Directorio definitivo: el heredado si sirve, el propio del entorno (Docker monta el home del usuario) y, como último recurso, la carpeta personal. |

## Relaciones

**Usa:** [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md)

## Lo que garantizan sus pruebas

6 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Una carpeta existente se hereda
- Una carpeta que ya no existe no se hereda
- Los contenedores y los dispositivos no heredan el host
- Una ruta unc no vale como directorio actual
- Sin candidato util manda el directorio propio del entorno
- Sin nada util se cae al home
