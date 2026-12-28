# `scripts/test-dev-test.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/test-dev-test.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Prueba sin compilar los argumentos de `dev:test`, la búsqueda de escenarios, el binario de cada perfil, que `fast` hereda de release y la firma.

**Lo que dice el propio archivo:**

> Comprueba el bucle rápido `npm run dev:test` sin compilar ni lanzar la
> aplicación: argumentos, escenarios del catálogo, binario de cada perfil, que
> el perfil `fast` de Cargo sigue siendo release sin LTO y la firma, con claves
> de usar y tirar.

*JavaScript (Node) · 151 líneas · lo ejecuta `npm run test:dev-test`*

## Relaciones

**Usa:** [`scripts/dev-test.mjs`](dev-test.mjs.md), [`scripts/lib/ssh-signing.mjs`](lib/ssh-signing.mjs.md)
