# `src/lib/install-queue.svelte.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/install-queue.svelte.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): La cola de instalaciones (27-12): lanza los programas a la vista, de uno en uno, y pasa al siguiente con `INSTALL_FINISHED_EVENT`. La usan `ProfileImport` y, con los programas marcados en el instalador, `App.svelte`.

**Lo que dice el propio archivo:**

> La cola de «Instalar todos»: lanza los programas a la vista, de uno en uno,
> esperando a que termine cada uno (`INSTALL_FINISHED_EVENT`). La comparten los
> programas de un perfil (`ProfileImport`) y los marcados en el instalador
> (`App`), y sigue aunque se cierren los Ajustes.

*TypeScript · 77 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `QueuedProgram` | interfaz | — |
| `installQueue` | constante | — |

## Relaciones

**Usa:** [`src/lib/api.ts`](api.ts.md), [`src/lib/appState.svelte.ts`](appState.svelte.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md), [`src/components/InstallQueueStatus.svelte`](../components/InstallQueueStatus.svelte.md), [`src/components/ProfileImport.svelte`](../components/ProfileImport.svelte.md)

## Textos traducidos

Usa 2 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`deps.actionFailed` · `missingTool.noTab`

</details>
