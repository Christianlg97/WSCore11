# `src/lib/script-types.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/script-types.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Los tipos marcados en la Biblioteca: los de fábrica, marcar uno o un grupo y cuáles hay que volver a escanear. La lista de tipos llega del backend.

**Lo que dice el propio archivo:**

> Qué tipos de archivo están marcados en la Biblioteca y cuáles hay que pedir
> al backend. Los tipos llegan de allí, a partir de la tabla común con la
> integración con Windows: aquí no hay ninguna lista.

*TypeScript · 35 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `defaultTypes` | función | — |
| `toggleType` | función | — |
| `toggleGroup` | función | Pulsar el nombre de un grupo: si falta alguno los marca todos, y si están todos los desmarca. |
| `typesToScan` | función | Lo ya escaneado se vuelve a pedir con lo nuevo, para que marcar y desmarcar no toque el disco. Si el escaneo se quedó corto no: lo que ya no se pide se comería el tope de lo que sí. |
| `needsScan` | función | — |

## Relaciones

**Usa:** [`src/lib/types.ts`](types.ts.md)

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/ScriptsPanel.svelte`](../components/ScriptsPanel.svelte.md)
