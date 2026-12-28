# `scripts/build-handoff-proxy.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/build-handoff-proxy.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Compila `WTerminalHandoffProxy.dll`, el proxy COM del traspaso de consolas (MIDL + MSVC desde `src-tauri/handoff/handoff.idl`); fuera de Windows no hace nada.

**Lo que dice el propio archivo:**

> Compila el proxy COM del traspaso de consolas (WTerminalHandoffProxy.dll),
> lo que necesita WTerminal para ser la terminal predeterminada de Windows
> (`src-tauri/src/platform/default_terminal.rs`). Las interfaces están en
> `src-tauri/handoff/handoff.idl` (las de microsoft/terminal, MIT): MIDL genera
> el código del proxy y MSVC lo enlaza con `proxy.def`.
>
> Deja `src-tauri/vendor/handoff/WTerminalHandoffProxy.dll` y una huella de lo
> que lo generó: si no cambió nada, no se recompila. `build.rs` lo copia junto
> al ejecutable, el instalador lo lleva (hooks.nsh) y el portable de un solo
> archivo, dentro.
>
> Fuera de Windows no hay MIDL ni MSVC (y MinGW no tiene los tipos NDR64 que
> genera MIDL): termina bien sin hacer nada y la opción sale «no disponible»
> en esa build.

*JavaScript (Node) · 113 líneas · lo ejecuta `npm run prepare:handoff-proxy`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PROXY_DLL` | constante | — |
| `PROXY_CLSID` | constante | El CLSID del proxy: el mismo que `default_terminal::PROXY_CLSID`. |
| `clsidInitializer` | función | `{0x…,0x…,0x…,{0x…×8}}` para PROXY_CLSID_IS. |
