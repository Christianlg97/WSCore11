# `scripts/create-release-manifest.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/create-release-manifest.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Inventario de artefactos y hashes de release. `--platforms windows,linux` (de serie los dos) decide qué es obligatorio: zip y setup de Windows y el AppImage de Linux; el `-Portable.exe`, `.deb`, `.rpm` y `.tar.gz` entran si están.

*JavaScript (Node) · 114 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `argument` | función | — |
| `sha256` | función | — |

## Relaciones

**Usa:** [`scripts/lib/release-coverage.mjs`](lib/release-coverage.mjs.md)
