# `src/lib/skin.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/skin.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Aplica un tema instalable a la ventana: sus colores por encima de las preferencias (`skinPreferences`) y su CSS acotado a lo de dentro de `main` y fuera de `data-protected` (`skinSheet`).

**Lo que dice el propio archivo:**

> Temas instalables: aplica a la ventana el tema que ya validó Rust
> (`config/skins.rs`): colores por las preferencias y CSS acotado. La
> colocación (`layout`) son atributos de <main> y reglas de app.css.

*TypeScript · 140 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PREVIEW` | constante | La vista previa del editor, que es otra ventana en pequeño: ahí el CSS llega a lo de dentro y a nada más. |
| `skinSheet` | función | El CSS del tema, ya acotado. Se parte de lo que el navegador entendió, no del texto: una llave de más no puede salirse del ámbito. |
| `applySkin` | función | Pone el tema en la ventana, o lo quita con `null`. `ownColors`: si valen los colores fijos de sus piezas (`usesOwnColors`). |
| `USER_STYLE` | constante | El estilo que deja la forma del tema con los colores del usuario. |
| `usesOwnColors` | constante | Si se ven los colores del tema tal como los eligió su autor. Con un estilo, con los del usuario o en alto contraste, los colores fijos de una pieza desentonarían: solo valen los que nombran un color del tema. |
| `shellPreferences` | función | Encima de lo pintado, los colores que el tema da a esa clase de terminal. |
| `skinPreferences` | función | Las preferencias con los colores del tema encima, solo para pintar: lo guardado no cambia, así que al quitar el tema vuelven los del usuario. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`themeHighContrast`, `themeRecolorAll`

## Relaciones

**Usa:** [`src/lib/skin-parts.ts`](skin-parts.ts.md), [`src/lib/theme.ts`](theme.ts.md), [`src/lib/types.ts`](types.ts.md)

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/SkinPreview.svelte`](../components/SkinPreview.svelte.md), [`src/lib/appState.svelte.ts`](appState.svelte.ts.md)
