# `src/lib/settings-search.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/settings-search.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Buscador de Ajustes: `foldSearchText` (sin mayúsculas ni tildes), `settingsSearchVisibility` (qué títulos de sección, encabezados, filas y notas se ven para una búsqueda) y `visibleSettingsRows` (el recuento). `SettingsPanel` recorre su formulario como bloques y solo esconde lo que esta función diga; también construye el índice de apartados y pone a cada fila su explicación como `title`.

**Lo que dice el propio archivo:**

> Buscador de Ajustes.
>
> Con texto en el buscador, Ajustes enseña todas sus secciones a la vez y solo
> los bloques que lo contienen. El formulario se recorre como una lista de
> bloques (títulos de sección, encabezados, filas de ajuste y notas bajo un
> campo) y aquí se decide cuáles se ven: así la lógica se prueba sin DOM y la
> vista solo tiene que esconder lo que esta función diga.

*TypeScript · 89 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SettingsBlockKind` | tipo | — |
| `SettingsBlock` | interfaz | — |
| `foldSearchText` | función | Minúsculas y sin tildes, para que «maximizada» encuentre «Maximizada» y «menu» encuentre «Menú». |
| `settingsSearchVisibility` | función | Qué bloques se ven para una búsqueda. |
| `visibleSettingsRows` | función | Cuántas filas de ajuste se ven: lo que cuenta el buscador. |
| `SETTINGS_INDEX_MIN_HEADINGS` | constante | Apartados a partir de los que una pestaña lleva índice. En columna no quita sitio y basta con dos; en una fila sobre la lista, solo compensa en las largas y con ventana de sobra: al 137 % en 800×600 dejaba 58 px para los ajustes (28-12). |
| `SETTINGS_INDEX_MIN_HEIGHT` | constante | — |
| `showSettingsIndex` | función | Si la pestaña enseña el índice de sus apartados (nunca mientras se busca). `height`: alto de la ventana en píxeles de interfaz. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`scripts/verify-test-surface.mjs`](../../scripts/verify-test-surface.mjs.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md)
