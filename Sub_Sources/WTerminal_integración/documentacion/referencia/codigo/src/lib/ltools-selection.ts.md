# `src/lib/ltools-selection.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/ltools-selection.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Reconciliación de selección de acciones LTools guardada, y lo que comparten la Biblioteca y la paleta de comandos: clave de almacenamiento por sistema (`ltoolsSelectionStorageKey`), acciones fijadas en su orden (`pinnedLToolsActions`), nombre desambiguado (`ltoolsActionLabel`, `ltoolsActionMeta`) y si piden confirmación (`ltoolsActionNeedsConfirmation`).

*TypeScript · 104 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `LToolsSelectionState` | interfaz | Estado de los botones elegidos para un catálogo concreto de LTools. |
| `LTOOLS_SELECTION_KEY` | constante | — |
| `ltoolsSelectionStorageKey` | función | La selección se guarda por sistema: un catálogo de Windows y otro de Linux no comparten IDs. La Biblioteca y la paleta de comandos leen la misma clave. |
| `pinnedLToolsActions` | función | Las acciones fijadas, en el orden en que el usuario las eligió. |
| `ltoolsActionNeedsConfirmation` | función | Las que modifican el sistema piden confirmación antes de ejecutarse, se pulsen en la Biblioteca o se elijan en la paleta de comandos. |
| `ltoolsActionLabel` | función | El catálogo puede ser perfectamente válido y aun así publicar varios «Status» o «Inventory». Conservamos el texto del catálogo, pero solo añadimos el ámbito/ID cuando hace falta para que cada atajo sea reconocible sin abrir el tooltip. |
| `ltoolsActionMeta` | función | — |
| `reconcileLToolsSelection` | función | Reconcilia la preferencia local con el catálogo actual. |

## Relaciones

**Usa:** [`src/lib/types.ts`](types.ts.md)

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/CommandPalette.svelte`](../components/CommandPalette.svelte.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md)
