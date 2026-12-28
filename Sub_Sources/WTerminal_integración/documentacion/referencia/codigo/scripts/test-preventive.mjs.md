# `scripts/test-preventive.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/test-preventive.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Guardas de UI/layout y rutas históricas.

**Lo que dice el propio archivo:**

> Guardas preventivas que no necesitan compilar ni abrir WTerminal.
>
> Son deliberadamente independientes de los tests Rust y del WebDriver: si
> una futura limpieza mueve una ruta, reintroduce un botón, cambia una
> categoría o relaja una protección de layout, este comando falla antes de
> que el error llegue a una build o a una release.

*JavaScript (Node) · 224 líneas · lo ejecuta `npm run test:preventive`*
