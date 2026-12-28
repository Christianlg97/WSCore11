# `scripts/generate-docs-reference.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/generate-docs-reference.mjs`

**Lo que dice el propio archivo:**

> La referencia del código, generada del propio código: una página por archivo
> de src/, src-tauri/src/, scripts/, tests/, windows/, linux/ y build-tools/,
> con lo que es (el mapa del código y el comentario del módulo), sus funciones
> públicas y lo que explican, sus comandos IPC y quién los llama desde la
> ventana, los eventos que emite o escucha, los ajustes que lee, qué usa y
> quién lo usa, y los comportamientos que garantizan sus pruebas.
>
>   npm run docs:reference          regenera documentacion/referencia/codigo
>   npm run check:docs-reference    falla si lo generado no coincide (en check)
>
> Es determinista (sin fechas ni rutas absolutas): la comprobación vuelve a
> generar en memoria y compara.

*JavaScript (Node) · 517 líneas · lo ejecuta `npm run docs:reference`, `npm run check:docs-reference`*
