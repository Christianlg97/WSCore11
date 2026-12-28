# `src/components/ProfileImport.svelte`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/components/ProfileImport.svelte`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Importar un perfil por partes: `profile_inspect`, casillas por parte, resultado (Biblioteca, Proyectos) y los programas que faltan con «Instalar» y «Instalar todos» en cola (`install-queue.svelte.ts`); también los pendientes de un perfil importado por su script (`profile_pending`).

**Lo que dice el propio archivo:**

> Importar un perfil por partes (20-12, Romen: «modularizar los perfiles…
> programas, ofreciendo autoinstalar todos los programas que ya tenías
> instalados»). Primero se ve qué trae el perfil y se eligen las partes;
> después, lo que falta: los programas, cada uno con su «Instalar» y un
> «Instalar todos» que los lanza de uno en uno, a la vista
> (`install-queue.svelte.ts`); los repositorios que
> quedan anclados para clonar; los scripts guardados al lado.

*Svelte 5 · 310 líneas*

## Eventos

- `winslim:open-panel` (emite)

## Relaciones

**Usa:** [`src/components/InstallQueueStatus.svelte`](InstallQueueStatus.svelte.md), [`src/lib/api.ts`](../lib/api.ts.md), [`src/lib/appState.svelte.ts`](../lib/appState.svelte.ts.md), [`src/lib/install-queue.svelte.ts`](../lib/install-queue.svelte.ts.md), [`src/lib/profile-parts.ts`](../lib/profile-parts.ts.md), [`src/lib/types.ts`](../lib/types.ts.md)

**Lo usan:** [`src/components/SettingsPanel.svelte`](SettingsPanel.svelte.md)

## Textos traducidos

Usa 22 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`common.cancel` · `common.close` · `deps.install` · `profile.fromScript` · `profile.importEmpty` · `profile.importRun` · `profile.importWhat` · `profile.imported` · `profile.installAll` · `profile.libraryRenamed` · `profile.libraryRestored` · `profile.openDependencies` · `profile.openProjects` · `profile.programsAllHere` · `profile.programsMissing` · `profile.programsPending` · `profile.programsUnknown` · `profile.projectsRestored` · `profile.projectsToClone` · `profile.recheck` · `settings.importProfile` · `settings.profileImportFailed`

</details>
