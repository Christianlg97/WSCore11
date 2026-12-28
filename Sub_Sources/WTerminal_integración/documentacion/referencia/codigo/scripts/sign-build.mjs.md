# `scripts/sign-build.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/sign-build.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Firma una build ya compilada: `SHA256SUMS.txt` de una carpeta o de archivos concretos (paquetes y el zip del informe), con su cabecera `#` de cobertura, firmado con Ed25519 y SSH y verificado; claves como en `dev-test` (`--dir`, `--files`, `--out`, `--keys-dir`).

**Lo que dice el propio archivo:**

> Firma una build YA compilada (22-11, Romen: «en firma, firmarlas, si no las
> firmaste al buildear»): escribe SHA256SUMS.txt con lo que haya en la carpeta
> (o los archivos pedidos), lo firma con Ed25519 y con SSH y verifica las dos
> firmas, igual que hace windows/build.ps1 al publicar en release\.
>
> Uso:
>   node scripts/sign-build.mjs --dir release [--keys-dir RUTA]
>   node scripts/sign-build.mjs --files a.exe,b.zip --out carpeta [--keys-dir RUTA]
> Las claves se buscan como en dev-test: --keys-dir, la carpeta que recuerda
> windows/build.ps1 o Escritorio\Claves SSH.

*JavaScript (Node) · 108 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `parseSignArgs` | función | — |
| `signableFiles` | función | Lo que se firma: lo pedido o, en la carpeta, los paquetes publicables. |

## Relaciones

**Usa:** [`scripts/dev-test.mjs`](dev-test.mjs.md), [`scripts/lib/release-coverage.mjs`](lib/release-coverage.mjs.md)

**Lo usan:** [`scripts/build-report.mjs`](build-report.mjs.md)
