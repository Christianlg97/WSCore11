# `scripts/lib/release-coverage.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `scripts/lib/release-coverage.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Qué cubre una carpeta de release: los nombres de informe por sistema, de qué sistema es cada archivo y la cabecera `#` de `SHA256SUMS.txt` (Windows, Linux o los dos; con informe o sin él).

**Lo que dice el propio archivo:**

> Qué cubre una carpeta de release (13-12, Romen: Windows y Linux salen en una
> sola release, así que el informe y los demás archivos tienen que decir si
> son todo, la mitad o qué sistema, y no pisarse si están los dos).
>
> - Cada sistema trae su informe con su nombre, en un solo zip:
>   `WTerminal-<v>-informe-windows-x64.zip` y `LTerminal-<v>-informe-linux-
>   x86_64.zip`, con `Informe.html` y la carpeta `Adjuntos/` dentro (14-12).
> - `SHA256SUMS.txt` empieza con líneas `#` que dicen qué cubre. El
>   actualizador de la app, `sha256sum -c` y los scripts de la release se
>   saltan las líneas `#`; las dos firmas cubren también esa cabecera.

*JavaScript (Node) · 92 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `REPORT_ZIP` | constante | — |
| `REPORT_ZIP_PAGE` | constante | La página dentro del zip del informe. |
| `REPORT_ZIP_FOLDER` | constante | La carpeta de los adjuntos dentro del zip, al lado de la página. |
| `pagePending` | función | Cuántos campos por rellenar dice una página del informe (o null si no lo dice: una página sin la marca no se da por rellenada). |
| `reportPending` | función | Lo mismo, leyendo `Informe.html` de dentro del zip del informe (null si el zip no la trae o no se puede leer). |
| `isManifestComment` | constante | Línea de comentario de un manifiesto (cabecera de cobertura). |
| `platformOfAsset` | función | De qué sistema es un archivo publicable (o null si no se sabe). |
| `versionOfAsset` | función | La versión de un archivo publicable, sin tomar su sufijo («-Portable», «-informe-…») por una versión preliminar; sí admite «1.0.0-beta.1». |
| `coverageOf` | función | Por sistema: sus paquetes y si trae informe. |
| `coverageHeader` | función | Las líneas `#` que encabezan el manifiesto. |

## Relaciones

**Usa:** [`scripts/lib/zip-entry.mjs`](zip-entry.mjs.md)

**Lo usan:** [`scripts/assemble-release.mjs`](../assemble-release.mjs.md), [`scripts/build-report.mjs`](../build-report.mjs.md), [`scripts/create-release-manifest.mjs`](../create-release-manifest.mjs.md), [`scripts/publish-github-release.mjs`](../publish-github-release.mjs.md), [`scripts/sign-build.mjs`](../sign-build.mjs.md), [`scripts/test-build-report.mjs`](../test-build-report.mjs.md)
