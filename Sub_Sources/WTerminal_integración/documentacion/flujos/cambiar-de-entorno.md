# WTerminal · Flujo: cambiar de entorno en una pestaña

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Cambiar de entorno

> Pasar una pestaña de cmd a PowerShell, a una distro de WSL o a Python sin
> cerrarla: con el selector de entorno o con `:shell pwsh`.

## Lo que ve el usuario

1. Elige otro entorno en el selector de la barra (o escribe `:shell pwsh`).
2. La pestaña se limpia y, en un momento (más si es una distro WSL en frío),
   aparece la nueva shell **en la misma carpeta**.
3. El nombre de la pestaña cambia al del entorno, salvo que la hubiera
   renombrado a mano.

## La cadena, paso a paso

| # | Dónde | Qué pasa |
|---|---|---|
| 1 | [`Toolbar.svelte`](../referencia/codigo/src/components/Toolbar.svelte.md) o [`TerminalPane.svelte`](../referencia/codigo/src/components/TerminalPane.svelte.md) › `configureShell` (`:shell`) | Encuentra el entorno por id o nombre (`environmentMatches`); si no está disponible, explica por qué (la nota del entorno) y no hace nada. |
| 2 | [`appState.svelte.ts`](../referencia/codigo/src/lib/appState.svelte.ts.md) › `switchEnvironment` | En la misma fila que crear y cerrar pestañas (`enqueueTabLifecycle`). Avisa `winslim:environment-switch-started`: desde ahí [`App.svelte`](../referencia/codigo/src/App.svelte.md) descarta la salida vieja de esa pestaña (`invalidateTerminalOutput`). |
| 3 | `api.ts` › `switchEnvironment` → [`commands.rs`](../referencia/codigo/src-tauri/src/app/commands.rs.md) › `env_switch` | La sesión nueva empieza **donde estaba esta pestaña** (`cwd_for_switch`, traducida si hace falta: `C:\proyecto` ↔ `/mnt/c/proyecto`), no en la de otra pestaña activa ni en la de una sesión elevada. |
| 4 | [`tabs.rs`](../referencia/codigo/src-tauri/src/terminal/tabs.rs.md) › `spawn_pty` | Sube la **generación** de la pestaña: todo lo que todavía llegue de la shell vieja se descarta. Emite `pty-clear` para vaciar xterm y arranca la nueva shell en la pseudoconsola (como al [abrir una pestaña](abrir-una-pestana-y-escribir.md), pasos 6 y 7). La vieja se cierra con todo su árbol de procesos. |
| 5 | `env_switch` | Registra «Entorno cambiado» y emite `env-changed` con el nombre real del entorno, que la pestaña usa para su título. |
| 6 | `TerminalPane.svelte` | Vacía xterm al recibir `pty-clear`, mide de nuevo y pinta lo que llega de la shell nueva. |

## Si algo falla

| Síntoma | Por qué |
|---|---|
| «[X no está disponible: …]» | El entorno está detectado pero no se puede abrir (WSL sin instalar, Docker parado); la nota dice qué falta. |
| Tarda mucho en WSL | La distro arranca en frío; si WSL tarda o devuelve `WSAETIMEDOUT`, se reintenta una vez sola. |
| Sale en la carpeta de inicio | La carpeta no existe en el entorno nuevo (por ejemplo, una ruta de Linux desde cmd). |

## Qué lo prueba

- Rust: `spawn_cwd.rs` (la carpeta de arranque en cada combinación) y `tabs.rs` (la generación descarta salida vieja).
- E2E: `full` (el recorrido de cada entorno detectado, uno tras otro, en la misma pestaña, en la etapa de compilar y en las suites `video` e `installer`) y `distribution-shells`.

## Para profundizar

- [Flujo de cambio de entorno](../arquitectura/flujos-de-ejecucion/flujo-de-cambio-de-entorno.md), con las carreras que evita
- [Entornos y shells](../uso/entornos-y-shells/README.md)
