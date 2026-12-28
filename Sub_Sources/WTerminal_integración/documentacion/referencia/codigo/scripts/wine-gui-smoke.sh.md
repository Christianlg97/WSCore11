# `scripts/wine-gui-smoke.sh`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/wine-gui-smoke.sh`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Prueba de ventana Windows bajo Wine.

**Lo que dice el propio archivo:**

> Abre la GUI Windows dentro del display actual (normalmente un Xvfb privado),
> espera a que WebView2 y el PTY estén listos y valida una captura no vacía.

*Bash · 102 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `cleanup_app` | función | — |
