# `src/lib/busy-tabs.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/busy-tabs.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Pestañas ocupadas (26-11), puro para probarlo en Node: `commandLabel` (el nombre de la orden para la pestaña), `classifyCommand` (registros, servidores, compilaciones, instalaciones o red), `chooseBusyColor` (regla propia, color del tipo o por turno, sin rojo), `isExcludedCommand` (editores, monitores y shells solo cambian el nombre), `busyDelayMs` (el tiempo según el bajo consumo) y `watchPanes` (las casillas de la vista de las que siguen en marcha).

**Lo que dice el propio archivo:**

> Pestañas ocupadas (26-11, Romen): una orden que tarda le pone su nombre y un
> color a la pestaña mientras corre, avisa al terminar diciendo de qué
> pestaña viene y, si se pide, junta en una vista las que siguen en marcha.
>
> Aquí solo está la parte pura (qué nombre, qué tipo de orden, qué color, qué
> casillas): se prueba en Node con `scripts/test-frontend-logic.mjs`. El
> nombre y el color puestos a mano siempre mandan; eso lo decide `appState`.

*TypeScript · 281 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `BUSY_TAB_COLORS` | constante | Los colores de pestaña (los mismos que `TAB_COLORS` de `appState`). |
| `BusyTabColor` | tipo | — |
| `BUSY_CATEGORIES` | constante | — |
| `BusyCategory` | tipo | — |
| `DEFAULT_BUSY_TAB_COLORS` | constante | De fábrica: registros en azul, servidores en verde, compilaciones en naranja, instalaciones en morado y red en cian. |
| `DEFAULT_BUSY_TAB_EXCLUDE` | constante | Lo que dura pero se está usando: editores, paginadores, monitores, otras shells y sesiones remotas. Solo cambian el nombre: sin color, sin aviso y sin agrupar. |
| `splitCommand` | función | Separa una línea en palabras respetando las comillas simples y dobles. |
| `programName` | función | `C:\tools\Journalctl.EXE` → `journalctl`; `./run.sh` → `run.sh`. |
| `commandLabel` | función | El nombre para la pestaña: el programa y, si su nombre solo no dice nada, lo que hace («npm dev», «docker logs», «python manage.py»). |
| `classifyCommand` | función | El tipo de orden, para su color; `null` si no se reconoce. |
| `parseCategoryColors` | función | «logs=blue,server=green» → su mapa; lo que no se entiende se ignora. |
| `formatCategoryColors` | función | El texto de vuelta, en el orden de las categorías; `none` deja un tipo sin color propio (va por turno). |
| `BusyRule` | interfaz | — |
| `parseBusyRules` | función | Las reglas propias: «principio de la orden=color», separadas por `;`. |
| `isExcludedCommand` | función | Las órdenes que no cuentan como «cargando» (por su programa). |
| `BusyColorChoice` | interfaz | — |
| `chooseBusyColor` | función | Regla propia, luego el color de su tipo y, si no, el siguiente del turno. |
| `busyDelayMs` | función | Cuánto espera, en ms, según el modo de bajo consumo (que va más lento y pide algo más de margen). |
| `watchPanes` | función | Las casillas de la vista de vigilancia: la pestaña pedida y las demás en marcha, de la más reciente a la más antigua, hasta `max`. |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/lib/appState.svelte.ts`](appState.svelte.ts.md)
