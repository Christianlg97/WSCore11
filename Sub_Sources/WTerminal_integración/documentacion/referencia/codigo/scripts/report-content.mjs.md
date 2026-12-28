# `scripts/report-content.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/report-content.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): La plantilla del informe: saca de la guía de uso las funciones, las pestañas de Ajustes y todos los ajustes, y de la build las suites; deja como `RELLENAR: …` lo que solo puede contar una persona, conserva lo ya rellenado por id y cuenta lo que falta. Desde el 20-12 saca también la descripción de cada suite del catálogo, una sugerencia de «para qué sirve» (el primer párrafo de su página de la guía), los ajustes nuevos respecto a lo guardado y el resultado de `test-windows-shell.mjs`; y da a `report-fill.mjs` los campos editables, cómo leer una respuesta y cómo traer lo rellenado de otro informe por id.

**Lo que dice el propio archivo:**

> Contenido explicado del informe de la versión: la plantilla que se rellena a
> mano (14-12, Romen: «que genere automáticamente la plantilla, los datos que
> pueda recopilar, y deje listo para que tú, o yo, podamos rellenarlo»).
>
> Lo que se puede saber solo sale de la guía de uso y de la build:
> - Funciones: cada página de `documentacion/uso/README.md` (salvo glosario,
>   comparativa, empezar y problemas conocidos), con su resumen y las páginas
>   que incluye;
> - Ajustes: las pestañas de `configuracion/las-pestanas-de-ajustes.md` y la
>   tabla de todos los ajustes con su tipo y su valor de fábrica;
> - Pruebas: cada suite que ha corrido, con sus escenarios.
> - Ajustes nuevos: los de la tabla que no estaban en lo guardado antes
>   (20-12), para que «Nuevas» no tenga que buscarlos a mano;
> - Suites: su título y su descripción del catálogo (`tests/e2e/suites.mjs`);
> - Integración con Windows: lo que dan las pruebas en el Explorador de verdad
>   (`scripts/test-windows-shell.mjs`).
> Lo que solo puede contar una persona (para qué sirve, los pasos, qué
> garantiza cada suite, el resumen, las notas) queda como «RELLENAR: …», con una sugerencia sacada de
> la guía cuando la hay. Se rellena a mano o con `npm run report:fill`
> (`scripts/report-fill.mjs`, 20-12), que pregunta campo a campo.
>
> El contenido rellenado vive en `documentacion/versiones/<versión>.json`: cada
> build vuelve a sacar lo automático, conserva lo ya rellenado (por id), añade
> lo nuevo por rellenar y quita lo que ya no existe. La build avisa de lo que
> falte y la release no sale con campos sin rellenar.

*JavaScript (Node) · 346 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PENDING` | constante | Marca de un campo por rellenar; detrás va qué hay que poner. |
| `isPending` | constante | — |
| `plain` | función | Quita el Markdown que no se ve en una frase: enlaces, negritas, código. |
| `contentsTable` | función | Las filas de la tabla «Contenido» de un README: el enlace de la primera columna (título y ruta) y el resumen de la segunda. |
| `tableRows` | función | Tabla de Markdown cualquiera → filas de celdas (sin cabecera ni separador). |
| `firstParagraph` | función | El primer párrafo de texto de una página de la guía (sin título, migas, citas ni tablas), como sugerencia de «para qué sirve». |
| `collectTemplate` | función | Lo que se sabe solo, sin nada rellenado. `catalog` son las suites del catálogo (`SUITES` de `tests/e2e/suites.mjs`), para su descripción; `windows` lo que dan las pruebas en el Explorador, si se han pasado. |
| `mergeContent` | función | La plantilla nueva con lo ya rellenado encima (por id). Devuelve también lo que se ha quitado porque ya no existe. |
| `pendingFields` | función | Rutas de los campos aún por rellenar («functions[3].steps[0]»). |
| `personalRemarks` | función | Los comentarios personales que quedan en un texto o en todo lo que cuelga de un objeto: `[{ path, what, text }]`. |
| `reportRemarks` | función | Los de un informe entero: lo explicado, la presentación de cada diagrama y el nombre y los motivos de cada prueba (lo que lee quien lo abre). |
| `contentPath` | constante | Dónde vive el contenido rellenado de una versión. |
| `editableFields` | función | Cada campo que una persona rellena, con su contexto, en el orden del informe (20-12, para `report-fill.mjs`). `path` es una lista de claves e índices; `list` dice si es una lista de líneas. |
| `setAt` | función | Pone `value` en `path` (devuelve el mismo objeto). |
| `answerValue` | función | Lo que dice el usuario en el relleno: vacío, saltar; `=`, la sugerencia; `-`, «Nada»; si no, el texto. En listas, cada línea es un elemento. Devuelve `undefined` si no hay que cambiar nada. |
| `importFilled` | función | Trae lo rellenado de otro informe (`--from`): por cada campo editable de `content`, el valor de `other` en el mismo sitio, si está rellenado. Sin `overwrite`, solo donde `content` sigue por rellenar. Las funciones, las pestañas, las suites y las comprobaciones se casan por id, no por posición. Devuelve cuántos campos cambió. |

## Relaciones

**Lo usan:** [`scripts/build-report.mjs`](build-report.mjs.md), [`scripts/report-fill.mjs`](report-fill.mjs.md), [`scripts/test-build-report.mjs`](test-build-report.mjs.md)
