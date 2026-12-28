# `src-tauri/src/platform/shell_probe/stand_in.rs`

[Documentación](../../../../../../README.md) › [Referencia del código](../../../../README.md) › `src-tauri/src/platform/shell_probe/stand_in.rs`

**Qué es** (del [mapa del código](../../../../../../arquitectura/mapa-del-codigo/README.md)): El programa que hace de WTerminal y apunta con qué argumentos lo han abierto.

**Lo que dice el propio archivo:**

> El programa que hace de WTerminal en las pruebas del Explorador: este mismo
> ejecutable con otro nombre. Apunta con qué argumentos y en qué carpeta lo
> abren, y termina.

*Rust · 137 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MARK` | constante | Lo que lleva el nombre de los ejecutables y de las claves de estas pruebas. |
| `Call` | estructura | — |
| `StandIn` | estructura | — |
| `StandIn::new` | función | Un programa con ese nombre (sin `.exe`), en su propia carpeta. |
| `StandIn::exe` | función | — |
| `StandIn::delete` | función | Lo borra, como un antivirus o quien borra un portable. |
| `StandIn::calls` | función | Las llamadas que ha recibido desde la última vez, cuando ya son `count`; en el orden de sus argumentos. |
| `StandIn::call` | función | La única llamada que tiene que haber recibido. |
| `StandIn::assert_unused` | función | Que no lo haya llamado nadie, tras darle tiempo. |
| `StandIn::used` | función | — |
| `StandIn::folder` | función | — |
