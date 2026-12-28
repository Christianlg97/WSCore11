# `scripts/lib/zip-entry.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `scripts/lib/zip-entry.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Lee un archivo de dentro de un zip sin extraerlo (directorio central, zip64, deflate): con él el ensamblado y la publicación miran si el `Informe.html` del zip del informe tiene campos por rellenar. `storedZip` hace zips pequeños para las pruebas.

**Lo que dice el propio archivo:**

> Lee un archivo de dentro de un zip sin descomprimirlo entero (14-12: el
> informe de la versión se publica como un zip con `Informe.html` y
> `Adjuntos/`; la release y la publicación miran en `Informe.html` si quedan
> campos por rellenar). Lee solo el directorio central del final y la entrada
> pedida: el zip del informe pesa cientos de MB. Admite zip64 y las entradas
> guardadas (método 0) o comprimidas con deflate (método 8).

*JavaScript (Node) · 153 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `storedZip` | función | Un zip pequeño sin comprimir (método 0) con `{ nombre: contenido }`: para las pruebas, que necesitan un zip de informe sin tar ni zip. |
| `zipEntries` | función | Los nombres de lo que hay dentro del zip. |
| `readZipEntry` | función | El contenido de `name` dentro del zip, o null si no está. |

## Relaciones

**Lo usan:** [`scripts/lib/release-coverage.mjs`](release-coverage.mjs.md), [`scripts/test-assemble-release.mjs`](../test-assemble-release.mjs.md), [`scripts/test-build-report.mjs`](../test-build-report.mjs.md), [`scripts/test-publish-github-release.mjs`](../test-publish-github-release.mjs.md)
