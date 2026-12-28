# WTerminal · Contrato IPC

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › Contrato IPC

> Los comandos y los eventos entre la ventana y Rust, por dominio.

## Contrato IPC


`src/lib/api.ts` ocupa el sitio que tenía `preload.js`: es el único punto del
frontend que conoce los nombres de los comandos y la forma de sus cargas. El
resto de la interfaz no llama nunca a `invoke` ni a `listen` directamente.

Ese acuerdo es por convención de nombres, no por tipos, así que hay **dos
pruebas en `lib.rs`** que leen el bloque `generate_handler!` y `api.ts` y los
cotejan en las dos direcciones: un comando registrado sin función que lo llame,
o una función que invoque un comando inexistente, rompen la suite. Sin ellas, el
fallo no se vería hasta escribir el panel que lo necesitaba.

## Contenido

| Página | De qué trata |
|---|---|
| [Referencia de los 196 comandos](referencia-de-los-comandos/README.md) | 8 páginas |
