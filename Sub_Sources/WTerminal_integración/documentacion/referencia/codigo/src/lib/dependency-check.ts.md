# `src/lib/dependency-check.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/dependency-check.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Lo que hace el panel de «Entorno y dependencias» con la respuesta de `install_check`, puro para probarlo en Node: `isInstallAction`, `isDiagnosticAction`, `keepsWhenAbsent` (solo se queda, con la herramienta ausente, el diagnóstico que no depende de ella: sin `requiresCmd`) y `mergeConfirmedCheck` (aplica una respuesta confirmada a la lista; con `addNew` entran las acciones que antes no aplicaban).

*TypeScript · 70 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `isInstallAction` | función | «Instalar»: la acción sin verbo o con ese verbo, en cualquier idioma. |
| `isDiagnosticAction` | función | Diagnóstico: estado, versión, listas, dispositivos o reiniciar un servicio, por su verbo o por el final de su id. Una sonda tardía no debe convertirlos en tarjetas desaparecidas. |
| `keepsWhenAbsent` | función | Diagnóstico que se queda aunque la comprobación confirme que la herramienta falta: solo el que no depende de ella. Si el backend lo ofrece con `requires` («Ver versión de Ant» pide `ant`), no volver en una respuesta confirmada quiere decir que la herramienta ya no está, y conservarlo dejaba «Ver versión instalada» tras quitarla, con un botón que solo daba «no se reconoce» (05-12, build 110). El backend tampoco la devuelve ya (`is_version_action`). La lista de WSL o la comprobación de CrossOver no llevan `requires` y siguen. Los timeouts no pasan por aquí: vuelven como `unknown` y los resuelve `finalizeUnknownActions`. |
| `mergeConfirmedCheck` | función | Aplica una respuesta confirmada (no vacía) de `install_check` a la lista del panel. `familyIds` son las acciones de la herramienta sondeada y `checked` lo que el backend ofrece ahora para ella. |

## Relaciones

**Usa:** [`src/lib/types.ts`](types.ts.md)

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`scripts/verify-test-surface.mjs`](../../scripts/verify-test-surface.mjs.md), [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md)
