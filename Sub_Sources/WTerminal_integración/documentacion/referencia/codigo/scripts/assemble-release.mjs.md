# `scripts/assemble-release.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/assemble-release.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Prepara la carpeta que se sube a GitHub a partir de builds ya validadas: comprueba hashes y firmas de cada origen, rechaza `NO-PUBLICAR.txt`, copia a una carpeta vacía, crea el manifiesto común y lo firma. Ver [Publicar una release](../../../desarrollo/compilacion-y-distribucion/publicar-una-release.md#14-publicar-una-release).

**Lo que dice el propio archivo:**

> Prepara la carpeta que se sube a una release de GitHub a partir de builds ya
> validadas (por ejemplo `E:\WTerminal\releases\46` de Windows y la de Linux).
> No compila ni sube nada:
>   1. se niega si un origen tiene `NO-PUBLICAR.txt`;
>   2. comprueba que cada archivo de un origen coincide con su `SHA256SUMS.txt`
>      y que ese manifiesto lleva sus dos firmas válidas (los bytes son los de
>      la build validada);
>   3. copia solo lo publicable a una carpeta nueva y vacía;
>   4. crea el manifiesto común y lo firma con Ed25519 y SSH, y lo verifica;
>   5. deja un informe AL LADO de la carpeta (no dentro: no se sube).
>
> Uso:
>   node scripts/assemble-release.mjs --from DIR [--from DIR ...] --out DIR
>        [--platforms windows,linux] [--keys-dir CARPETA] [--no-sign] [--no-report]
> Sin `--keys-dir` se usan las claves de `Escritorio\Claves SSH` (como dev:test).
> `--no-sign` solo para pruebas: ni verifica las firmas de los orígenes ni firma.
> Cada sistema trae su informe de la versión, rellenado (sin «RELLENAR»);
> `--no-report` lo deja pasar sin él.

*JavaScript (Node) · 163 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `fail` | función | — |
| `sha256` | función | — |
| `run` | función | — |

## Relaciones

**Usa:** [`scripts/dev-test.mjs`](dev-test.mjs.md), [`scripts/lib/release-coverage.mjs`](lib/release-coverage.mjs.md)
