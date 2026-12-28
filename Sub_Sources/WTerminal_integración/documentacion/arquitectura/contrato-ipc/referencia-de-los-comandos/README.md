# WTerminal · Referencia de los comandos IPC

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Arquitectura](../../README.md) › [Contrato IPC](../README.md) › Referencia de los comandos IPC

## Referencia de los comandos IPC

Hay **196** comandos registrados. `scripts/verify-flow-documentation.mjs` comprueba que todos los de `generate_handler!` salen aquí: uno nuevo sin su fila hace fallar `npm run check:flows`.


Son los «endpoints» de la aplicación: lo único que la ventana puede pedir a
Rust. Todos están en el bloque `generate_handler!` de `src-tauri/src/lib.rs`
y cada uno tiene su función en `src/lib/api.ts`. Las tablas salen del código:
el nombre del comando, el archivo donde está su `#[tauri::command]`, los
parámetros (sin `State`, `AppHandle` ni `Window`, que pone Tauri), lo que
devuelve, la función de `api.ts` que lo llama y qué hace.

- **Nombres:** en Rust van en `snake_case` (`tab_id`); desde JavaScript se
  pasan en `camelCase` (`{ tabId }`), que Tauri convierte solo.
- **Errores:** un `Result<T, String>` llega al frontend como promesa
  rechazada con el texto del error. `GhResult` y `ActionResult` no fallan:
  devuelven `{ ok, message }` para que el panel lo enseñe.
- **Hilos:** los marcados `async` o `#[tauri::command(async)]` corren fuera
  del hilo de la ventana. Los que esperan a procesos (`gh`, `git`, sondas)
  van además por `spawn_blocking`.
- **Registro:** `invokeLogged` apunta cada llamada en `main.log` como métrica
  `ipc.<comando>` con su duración y si falló; `__wtPendingIpc` enseña las que
  siguen en vuelo (ver «Datos, logs y diagnóstico»).
- **Seguridad:** ninguna ruta del frontend se usa tal cual. Las de scripts,
  explorador y proyectos tienen que estar en la lista que el propio backend
  enseñó (`allow_visible_items`), y los enlaces pasan por `validate_link`.

## Contenido

| Página | De qué trata |
|---|---|
| [`app` (53)](app.md) | Pestañas, PTY, entornos, ajustes, perfiles portables, Scripts y Explorador, IA que maneja la app y registro del frontend. |
| [`config` (23)](config.md) | Carpeta propia (toolchain store y «Traer lo ya instalado»), programas, temas instalables, plugins, cachés regenerables. |
| [`environments` (21)](environments.md) | Chat con agentes de IA, su historial, las claves de API y el aviso de virtualización al abrir WSL. |
| [`packages` (8)](packages.md) | Entorno y dependencias: catálogo, detección por etapas, instalar y las acciones de LTools. |
| [`platform` (19)](platform.md) | Integración con Windows: menú contextual, terminal predeterminada, PATH, sudo, accesos directos. |
| [`projects` (63)](projects.md) | Proyectos y GitHub: buscar, clonar, releases (y su aviso de versiones nuevas), git local y la gestión con gh. |
| [`terminal` (4)](terminal.md) | Ayudante de la shell, enlaces, imagen del banner y el texto de orden no encontrada. |
| [`updater` (5)](updater.md) | Versión nueva de WTerminal y aviso de actualizaciones de programas de todos los orígenes. |
