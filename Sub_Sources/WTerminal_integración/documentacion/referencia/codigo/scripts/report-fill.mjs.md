# `scripts/report-fill.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/report-fill.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Relleno semiautomático del informe (20-12, `npm run report:fill`): pregunta campo a campo lo que falta, con su contexto y su sugerencia (Intro salta, `=` acepta la sugerencia, `-` es «Nada», `<` vuelve, `q` sale), guardando tras cada respuesta; `--todo` repasa también lo ya rellenado para corregir un informe hecho, `--apartado` limita a una parte, `--desde otro.json [--pisar]` trae lo escrito en otro archivo (del usuario, de la versión anterior o de una IA), `--lista` solo cuenta lo que falta y `--label` rehace la página al terminar.

**Lo que dice el propio archivo:**

> Rellenar el informe de la versión sin tocar el JSON a mano (20-12, Romen:
> «que ya sea mediante el script o de alguna forma semiautomática, rellenar
> yo, los datos que faltan»).
>
>   npm run report:fill -- [--version 1.0.0] [--todo] [--apartado <nombre>]...
>        [--desde otro.json [--pisar]] [--lista] [--label <etiqueta>]
>
> - Sin opciones pregunta, uno a uno, cada campo «RELLENAR: …» de
>   `documentacion/versiones/<versión>.json`, con su contexto y la sugerencia
>   que haya sacado la plantilla de la guía. En cada pregunta:
>     Intro (vacío)  lo salta y queda por rellenar;
>     =              acepta la sugerencia;
>     -              «Nada»;
>     <              vuelve al campo anterior;
>     q              guarda lo hecho y sale.
>   En los campos que son listas (los pasos, las notas), cada línea es un
>   elemento y una línea vacía termina.
> - `--todo` pregunta también los ya rellenados (para corregir un informe que
>   ya existe): Intro los deja como están.
> - `--apartado` limita a summary, coverage, news, functions, tabs, tests,
>   notes o next (se puede repetir).
> - `--desde <archivo>` trae lo rellenado de otro JSON de versión (el de la
>   anterior, uno escrito por el usuario o una IA) y casa funciones, pestañas,
>   y suites por id; con `--pisar` sustituye también lo ya
>   rellenado. No pregunta nada.
> - `--lista` solo dice qué falta, por apartado.
> - `--label` rehace la página del informe de esa build al terminar
>   (`build-report.mjs --solo-pagina`).
> Guarda tras cada respuesta, así que cortarlo no pierde nada. Un JSON que no
> se puede leer no se toca.

*JavaScript (Node) · 186 líneas · lo ejecuta `npm run report:fill`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SECTIONS` | constante | — |
| `parseFillArgs` | función | — |
| `fieldsToAsk` | función | Los campos que tocan esta vez, en orden. |
| `pendingBySection` | función | Cuántos faltan por apartado. |

## Relaciones

**Usa:** [`scripts/report-content.mjs`](report-content.mjs.md)

**Lo usan:** [`scripts/test-build-report.mjs`](test-build-report.mjs.md)
