# `src-tauri/src/config/programs_catalog.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/config/programs_catalog.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): El catálogo de ajustes de los programas y el criterio con el que entran (27-12): lo que se suma a los de siempre y los programas que solo están aquí. Un id en mayúsculas es una variable de usuario.

**Lo que dice el propio archivo:**

> El catálogo de ajustes de los programas (27-12, Romen: «apenas hay una
> fracción minúscula… me gustaría hacer algún criterio y aplicarlo»). El
> criterio, igual para todos (y en `uso/configuracion/programas-cmd-powershell-y-git`):
>
> - entra un PROGRAMA que se usa en la terminal y que documenta dónde guarda
>   sus ajustes (una variable de usuario, su orden `config` o un archivo);
> - entra un AJUSTE que el programa documenta, que se nota al trabajar (cómo
>   se escribe, qué enseña, historial, red y descargas, velocidad, memoria,
>   avisos, telemetría o valores de los proyectos nuevos) y que tiene unos
>   valores que se pueden comprobar;
> - NO entra lo que quita seguridad, las claves, lo que solo tiene sentido
>   en cada proyecto, lo que pide administrador ni las carpetas, que lleva
>   «Entornos y programas».
>
> Un id en MAYÚSCULAS es una variable de usuario; los demás los guarda
> `programs.rs` o `programs_more.rs` donde los lee cada programa.

*Rust · 450 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `more_settings` | función | Lo que se suma a los programas que ya estaban en `programs.rs` y `programs_more.rs`. |
| `more_sections` | función | Los programas que solo están aquí. |
