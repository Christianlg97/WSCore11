# WTerminal · Versiones

[WTerminal](../../README.md) › [Documentación](../README.md) › Versiones

> Lo que cuenta el informe de cada versión: funciones, ajustes y pruebas explicados.

## Qué hay aquí

Un archivo por versión, `<versión>.json`, con el contenido explicado del
**informe de la versión** que va en cada release: qué es la versión, qué cubre
el informe, cada función con para qué sirve y cómo se usa, cada pestaña de
Ajustes con un ejemplo, qué garantiza cada suite de pruebas y cómo lo
comprueba, las notas del autor y lo siguiente.

| Versión | Contenido | Estado |
|---|---|---|
| 1.0.0 | [1.0.0.json](1.0.0.json) | Primera versión (prerelease): todas las funciones son nuevas, así que se explican enteras y no hay apartado «Nuevas». |

## Cómo se rellena

```mermaid
flowchart TD
    B[Build: windows/build-stages.ps1] --> W[test-windows-shell.mjs<br/>pruebas en el Explorador]
    W --> R[build-report.mjs<br/>saca lo automático]
    R --> J[(documentacion/versiones/&lt;versión&gt;.json)]
    J -->|campos RELLENAR| F[npm run report:fill<br/>pregunta campo a campo]
    O[(Otro JSON: versión anterior,<br/>tuyo o de una IA)] -->|--desde| F
    F --> J
    J --> P[--solo-pagina<br/>rehace Informe.html y el zip]
    P -->|quedan campos| F
    P -->|todo rellenado| Z[--release, sola si la build está en verde y firmada<br/>zip en release/ y firma de nuevo]
```

1. La build hace el informe al terminar (`scripts/build-report.mjs`) y pone al
   día este archivo: saca solo lo que puede saber (las funciones y los ajustes
   de la [guía de uso](../uso/README.md), las suites que han corrido) y deja
   como `"RELLENAR: …"`, con lo que hay que poner, lo que solo puede contar una
   persona. Lo ya rellenado se conserva de una build a otra, por id.
2. La build **avisa** de cuántos campos faltan y cuáles, y la página del
   informe lo dice arriba y marca cada uno «Por rellenar».
3. Se rellena lo que falta. Lo más cómodo es dejar que pregunte (20-12):

   ```bash
   npm run report:fill -- --label <etiqueta>
   ```

   Va campo a campo, con el contexto (la función, la pestaña o la suite) y una
   sugerencia cuando la plantilla la saca de la guía. En cada pregunta: Intro
   la salta (queda por rellenar), `=` acepta la sugerencia, `-` pone «Nada»,
   `<` vuelve a la anterior y `q` guarda y sale. En las listas (pasos, notas)
   cada línea es un elemento y una vacía termina. Guarda tras cada respuesta y
   al acabar rehace la página. Más opciones:

   | Opción | Para qué |
   |---|---|
   | `--lista` | Solo dice cuántos faltan, por apartado. |
   | `--todo` | Pregunta también lo ya rellenado, para corregir un informe hecho (Intro lo deja como está). |
   | `--apartado <nombre>` | Solo `summary`, `coverage`, `news`, `functions`, `tabs`, `tests`, `notes` o `next` (se repite). |
   | `--desde <archivo> [--pisar]` | Trae lo escrito en otro JSON (el de la versión anterior, uno tuyo o de una IA), casando por id; sin `--pisar`, solo donde falta. |
   | `--version <v>` | Otra versión que la de `package.json`. |

   También vale sustituir cada `"RELLENAR: …"` a mano y rehacer la página sin
   repetir la build:

   ```bash
   npm run report:build -- --label <etiqueta> --solo-pagina
   ```

4. Con todo rellenado, el informe va a la release. Una build en verde y firmada
   lo hace sola al terminar; si entonces faltaba algo por rellenar, después:

   ```bash
   npm run report:build -- --label <etiqueta> --release
   ```

   Copia el zip a `release/` y vuelve a firmar `SHA256SUMS.txt` con él dentro. Se niega si queda algo por rellenar, y también se niegan
   `assemble-release.mjs` y `publish-github-release.mjs`: una plantilla no se
   publica. Ver [Publicar una release](../desarrollo/compilacion-y-distribucion/publicar-una-release.md#14-publicar-una-release).

Además de lo de la guía, la plantilla trae sola (20-12): la descripción de
cada suite (de `tests/e2e/suites.mjs`), una sugerencia de «para qué sirve»
para cada función y el resultado de `npm run test:windows-shell`
(`windowsAudit`). No compara una build con otra de la misma versión: lo nuevo
va solo en `news`.

Las cifras de «En cifras» no se rellenan: las cuenta `build-report.mjs`.
Primero va el total de pruebas pasadas, repartido por tipo (Rust, E2E,
programas reales, scripts, suite GitHub y análisis); después, las E2E suite a
suite. El total cuenta cada pasada E2E; no suma las comprobaciones de dentro. Las del
ejecutable (pruebas distintas, pasadas, comprobaciones, capturas, vídeo y
tiempo, suite a suite) salen de los informes JSON de esa pasada. Las del código
(pruebas de Rust, comprobaciones, suite GitHub y programas que respondieron)
salen del registro de la build: el de `build-stages.ps1` o el
`comprobaciones.log` que `windows/build.ps1` deja junto a sus suites. Sin ese
registro, la parte del código no aparece.

En el texto valen `` `código` `` y `**negrita**`. Desde la versión siguiente a
la 1.0.0 aparece `news`: lo nuevo respecto a la anterior, también por rellenar.
