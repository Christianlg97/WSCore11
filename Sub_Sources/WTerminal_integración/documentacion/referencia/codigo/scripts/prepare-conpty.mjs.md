# `scripts/prepare-conpty.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/prepare-conpty.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Preparación y verificación del recurso ConPTY.

*JavaScript (Node) · 320 líneas · lo ejecuta `npm run prepare:conpty`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `NUGET_PACKAGE` | constante | — |
| `NUGET_VERSION` | constante | — |
| `NUGET_BASE` | constante | link-check: ignore — NuGet flat-container root is an API prefix; the concrete pinned package URL is fetched and SHA-512 checked during the build. |
| `NUGET_SHA512_BASE64` | constante | SHA-512 published in NuGet's immutable package metadata for this exact version. Pin locally instead of trusting a checksum fetched beside the file. |
| `REQUIRED_FILES` | constante | — |
| `assertPeX64` | función | — |
| `extractConptyAssets` | función | — |
| `verifyNugetSha512` | función | — |
| `replaceConptyDirectory` | función | — |
| `prepareConpty` | función | — |

## Relaciones

**Lo usan:** [`scripts/test-prepare-conpty.mjs`](test-prepare-conpty.mjs.md)
