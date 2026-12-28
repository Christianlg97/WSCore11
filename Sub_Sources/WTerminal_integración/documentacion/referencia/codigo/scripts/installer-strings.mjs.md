# `scripts/installer-strings.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/installer-strings.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Escribe `src-tauri/windows/installer/strings.nsh`, los textos del instalador en 15 idiomas, desde `src-tauri/locales`. `verify-i18n.mjs` falla si no está al día.

**Lo que dice el propio archivo:**

> Los textos del instalador NSIS salen del catálogo de idiomas de la app
> (src-tauri/locales): `node scripts/installer-strings.mjs` escribe
> src-tauri/windows/installer/strings.nsh, y verify-i18n comprueba que está al día.

*JavaScript (Node) · 71 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `INSTALLER_STRINGS_FILE` | constante | — |
| `installerStrings` | función | — |

## Relaciones

**Lo usan:** [`scripts/verify-i18n.mjs`](verify-i18n.mjs.md)
