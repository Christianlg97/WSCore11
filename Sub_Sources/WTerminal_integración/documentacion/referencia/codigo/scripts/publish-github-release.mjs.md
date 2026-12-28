# `scripts/publish-github-release.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/publish-github-release.mjs`

**Lo que dice el propio archivo:**

> Sube a GitHub una release ya ensamblada por `assemble-release.mjs`. No
> compila ni cambia ningún archivo:
>   1. comprueba la carpeta: sin `NO-PUBLICAR.txt`, con `SHA256SUMS.txt` y sus
>      dos firmas, cada archivo igual a su hash, nada que no figure en el
>      manifiesto y los adjuntos obligatorios de la versión de la etiqueta;
>   2. verifica las dos firmas con las claves PÚBLICAS (nunca lee las privadas);
>   3. con `gh`: exige sesión iniciada y que la etiqueta ya exista en GitHub,
>      crea la release en borrador (o usa una vacía) y sube los archivos tal
>      cual. Nunca reemplaza adjuntos: una release que ya los tiene se deja;
>   4. comprueba que GitHub tiene exactamente esos archivos con sus tamaños.
> La release queda en borrador para revisarla; `--publish` la publica.
>
> Uso:
>   node scripts/publish-github-release.mjs --dir CARPETA --tag v1.0.0
>        [--repo propietario/repo] [--platforms windows,linux] [--notes ARCHIVO]
>        [--keys-dir CARPETA] [--publish] [--dry-run] [--no-verify-signatures]
>        [--no-report]
> `--dry-run` hace todas las comprobaciones locales y enseña las órdenes de
> `gh` sin ejecutarlas. `--no-verify-signatures` es solo para las pruebas.

*JavaScript (Node) · 227 líneas · lo ejecuta `npm run release:github`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `fail` | función | — |
| `sha256` | función | — |
| `run` | función | — |

## Relaciones

**Usa:** [`scripts/dev-test.mjs`](dev-test.mjs.md), [`scripts/lib/release-coverage.mjs`](lib/release-coverage.mjs.md)
