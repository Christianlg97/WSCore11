# `src/lib/first-steps.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/first-steps.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Los pasos de las dos guías: la básica (`FIRST_STEPS`, 10) y la avanzada (`ADVANCED_STEPS`, 16), con el selector del botón que resalta cada paso, las órdenes que enseña para copiar (`commands`) y el panel que ofrece abrir (`action`). `guideSteps`, `stepKey` (claves `firstSteps.<id>.*` y `firstSteps.advanced.<id>.*`), `fillShortcuts` y `shortcutPlaceholders` (los atajos del usuario en los textos), `shouldAutoShowFirstSteps` (sale sola hasta apagarla; en E2E solo en la del primer arranque) y `openFirstSteps(guide)`, que abre una u otra desde Ajustes o la paleta.

**Lo que dice el propio archivo:**

> Los pasos de las guías (21-11; ampliadas el 04-12). Cada uno con su texto
> de fábrica en español (las traducciones van en `firstSteps.<id>.*` y
> `firstSteps.advanced.<id>.*`) y, si habla de un botón, el selector que lo
> resalta.
>
> - La básica sale sola en el primer arranque: lo justo para ubicarse, con
>   los atajos más útiles.
> - La avanzada (04-12, Romen: «un tutorial avanzado, opcional, que explique
>   con mucho más detalle comandos, usos, ajustes, apps») se abre desde el
>   último paso de la básica, Ajustes › Aplicación o la paleta. Enseña las
>   órdenes internas para copiarlas y ofrece abrir cada herramienta.
>
> Los textos llevan los atajos como `{shortcutNewTab}`: se rellenan con los
> que tiene el usuario (`fillShortcuts`), así que si los cambia la guía
> enseña los suyos.

*TypeScript · 269 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `GuideKind` | tipo | — |
| `StepAction` | interfaz | Panel que abre el botón de un paso (`winslim:open-panel`). |
| `FirstStep` | interfaz | — |
| `FIRST_STEPS` | constante | — |
| `ADVANCED_STEPS` | constante | — |
| `guideSteps` | función | Los pasos de cada guía. `askWindows`: queda por preguntar qué hacer con Windows. |
| `stepKey` | función | Clave de catálogo del título o el texto de un paso. |
| `fillShortcuts` | función | `{shortcutNewTab}` → el atajo que tiene el usuario, ya formateado (`Ctrl+Shift+T`). Si lo dejó vacío, `missing` («sin atajo»), y si iba solo entre paréntesis se van con él. Lo que no es un atajo se queda como está. |
| `shortcutPlaceholders` | función | Los atajos que nombra un texto (`{shortcutNewTab}` → `shortcutNewTab`). |
| `FIRST_STEPS_OPEN_EVENT` | constante | Evento de ventana que abre una guía (Ajustes y la paleta); `detail.guide` dice cuál, la básica si no dice nada. |
| `shouldAutoShowFirstSteps` | función | Si la guía debe salir sola al arrancar. En las E2E no, salvo en la del primer arranque (`e2eFirstSteps`), que comprueba justo eso. |
| `openFirstSteps` | función | Abre una guía desde cualquier sitio. |

## Relaciones

**Usa:** [`src/lib/settings-tabs.ts`](settings-tabs.ts.md)

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/App.svelte`](../App.svelte.md), [`src/components/FirstSteps.svelte`](../components/FirstSteps.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/lib/appState.svelte.ts`](appState.svelte.ts.md)

## Textos traducidos

Usa 7 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`firstSteps.action.deps` · `firstSteps.action.library` · `firstSteps.action.projects` · `firstSteps.action.settingsAi` · `firstSteps.action.settingsShortcuts` · `firstSteps.action.settingsSystem` · `firstSteps.action.settingsTerminal`

</details>
