# `scripts/test-publish-github-release.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/test-publish-github-release.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Subida a GitHub con un `gh` falso (estado en un JSON, sin red): `--dry-run` sin llamadas, borrador con los 7 adjuntos comprobados, release con adjuntos intacta, `--publish`, sin sesión, sin etiqueta, versión equivocada, hash cambiado, archivo de más, `NO-PUBLICAR.txt` y solo Windows.

*JavaScript (Node) · 178 líneas · lo ejecuta `npm run test:github-release`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `ghState` | función | — |
| `run` | función | — |
| `release` | función | — |

## Relaciones

**Usa:** [`scripts/lib/zip-entry.mjs`](lib/zip-entry.mjs.md)
