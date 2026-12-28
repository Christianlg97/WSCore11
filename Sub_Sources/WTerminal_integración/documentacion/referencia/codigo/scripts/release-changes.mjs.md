# `scripts/release-changes.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/release-changes.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Qué trae una versión respecto a lo publicado en GitHub, leído del código: la publicación más reciente, su commit y el diff hasta lo que se compila, por clases de cambio.

**Lo que dice el propio archivo:**

> Qué trae una versión respecto a lo que hay publicado en GitHub (08-12).
>
> El informe de la build no se compara con otras builds (no son públicas): se
> compara con lo que se puede descargar. La release de GitHub conserva su
> etiqueta aunque sus binarios se vuelvan a subir, así que «lo publicado» es
> el último commit anterior a la subida más reciente de binarios de la release
> más nueva. Los mensajes de commit no dicen qué cambió, así que lo que trae se
> lee del propio código: el diff desde ese commit hasta lo que se compila (con
> lo que aún no tiene commit), del que salen las funciones, las pruebas, los
> escenarios E2E, los contratos, los ajustes, las acciones del catálogo, los
> textos traducidos, los apartados de la documentación (README raíz y
> documentacion/) y el código por zonas.

*JavaScript (Node) · 356 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `git` | función | `git` en `repo`; `null` si falla o no está instalado. |
| `githubRepo` | función | `owner/repo` de la URL de un remoto de GitHub (https o ssh). |
| `latestPublication` | función | La publicación más reciente: de las releases (no borradores), la que subió binarios (o se publicó) la última. Vale con el JSON de la API de GitHub y con el de `gh release view --json`. |
| `fetchReleases` | función | Las releases de GitHub: con `gh` (la sesión del usuario) y, si no está, con la API pública sin sesión. `null` sin conexión. |
| `parseDiff` | función | Ficheros del diff con sus líneas añadidas y quitadas (`git diff -U0`). |
| `rustDefinitions` | función | Funciones y pruebas de Rust definidas en unas líneas: una función que va justo después de `#[test]` es una prueba. |
| `jsDefinitions` | función | Funciones de JavaScript, TypeScript y Svelte definidas en unas líneas. |
| `humanize` | función | Una prueba de Rust en palabras: `el_pie_no_tapa_nada` → «El pie no tapa nada». |
| `areaOf` | función | La zona del código de una ruta («src-tauri/src/packages», «src/components», «README.md»…). |
| `isDocsPage` | función | Una página escrita a mano: el README raíz o documentacion/, sin la referencia del código, que la genera un script. |
| `analyzeFiles` | función | Todo lo que se puede leer del diff, por clases de cambio. `files` es lo de `parseDiff` (con los archivos nuevos sin seguir como añadidos). |
| `describeChanges` | función | Qué trae lo que se compila respecto a `base` (un commit). |
| `releaseChanges` | función | Lo publicado en GitHub y lo que trae esta versión respecto a ello. Con `base`, se compara con ese commit o etiqueta en vez de buscar en GitHub. |

## Relaciones

**Lo usan:** [`scripts/build-report.mjs`](build-report.mjs.md), [`scripts/test-build-report.mjs`](test-build-report.mjs.md)
