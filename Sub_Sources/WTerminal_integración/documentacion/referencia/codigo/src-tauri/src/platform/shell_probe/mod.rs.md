# `src-tauri/src/platform/shell_probe/mod.rs`

[Documentación](../../../../../../README.md) › [Referencia del código](../../../../README.md) › `src-tauri/src/platform/shell_probe/mod.rs`

**Qué es** (del [mapa del código](../../../../../../arquitectura/mapa-del-codigo/README.md)): Las pruebas en el Explorador de verdad (`npm run test:windows-shell`); solo se compila con las pruebas.

**Lo que dice el propio archivo:**

> El Explorador de verdad, para las pruebas: los menús, «Abrir con», el doble
> clic y Win+R, pedidos a Windows con la misma API que usa él y desde el
> propio proceso de la prueba.
>
> WTerminal se registra con el código de siempre en un registro de pruebas, y
> [`keys::Scratch`] lo copia al del usuario con otro nombre (`wtprueba`), que
> se borra al terminar: lo que tenga puesto quien lanza las pruebas no se
> toca. Lo que abre el Explorador es [`stand_in::StandIn`], que apunta cómo lo
> han llamado.
>
> `npm run test:windows-shell` pasa las pruebas de [`tests`].

*Rust · 17 líneas*
