# `scripts/test-windows-shell.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/test-windows-shell.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): WTerminal en el Explorador de verdad (`npm run test:windows-shell`): pasa las pruebas de `platform/shell_probe/`, da nombre a cada una y deja `artifacts/windows-integration/windows-integration.json` para el informe. Sale con 1 si algo falla.

**Lo que dice el propio archivo:**

> WTerminal en el Explorador de verdad: los menús del botón derecho, «Abrir
> con», el doble clic, Win+R, las direcciones y los accesos directos.
>
>   npm run test:windows-shell
>
> Pasa las pruebas de `src-tauri/src/platform/shell_probe/tests.rs`, que se lo
> piden a Windows con la misma API que usa el Explorador. Registran WTerminal
> con otro nombre (`wtprueba`) y lo quitan al terminar: la que tenga puesta el
> usuario no se toca. En pantalla puede asomar un momento el «¿Cómo quieres
> abrir este archivo?» de Windows; lo cierran ellas.
>
> Deja `artifacts/windows-integration/windows-integration.json`, que
> `scripts/build-report.mjs` lleva al informe de la versión.

*JavaScript (Node) · 117 líneas · lo ejecuta `npm run test:windows-shell`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `TITLES` | constante | Cada prueba, contada en el informe. Una sin título, o un título sin su prueba, es un fallo. |
| `testNames` | función | Los nombres de las pruebas que hay en el código. |
| `parseResults` | función | El resultado de cada prueba en la salida de `cargo test -- --nocapture`. |
| `summarize` | función | El resumen que lee el informe. |

## Relaciones

**Lo usan:** [`scripts/test-build-report.mjs`](test-build-report.mjs.md)
