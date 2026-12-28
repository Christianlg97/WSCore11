# `scripts/generate-installer-art.ps1`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/generate-installer-art.ps1`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Genera `src-tauri/windows/installer/*.bmp` (barra lateral y cabeceras del asistente NSIS) a partir del icono y los colores del tema de fábrica. Se ejecuta a mano si cambian.

*PowerShell · 78 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `New-Canvas` | función | — |
| `Save-Bmp` | función | — |
| `Get-Font` | función | — |
