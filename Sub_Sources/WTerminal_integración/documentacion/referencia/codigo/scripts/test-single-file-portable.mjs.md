# `scripts/test-single-file-portable.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/test-single-file-portable.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Prueba sin app del empaquetador del portable de un solo `.exe`: formato, contenido, alteraciones y contrato con `single_file.rs`.

**Lo que dice el propio archivo:**

> Comprueba el empaquetador del portable de un solo archivo sin compilar la
> app: crea un portable con archivos de prueba, lo lee, detecta alteraciones
> y verifica que el formato coincide con el lector de Rust (`single_file.rs`).

*JavaScript (Node) · 89 líneas · lo ejecuta `npm run test:single-file-portable`*

## Relaciones

**Usa:** [`scripts/create-single-file-portable.mjs`](create-single-file-portable.mjs.md)
