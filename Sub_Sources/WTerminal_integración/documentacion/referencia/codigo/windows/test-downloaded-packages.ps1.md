# `windows/test-downloaded-packages.ps1`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `windows/test-downloaded-packages.ps1`

**Lo que dice el propio archivo:**

> Abre cada paquete de la release como si se acabara de descargar de Internet.
>
>
>     Defender trata distinto un archivo con la marca de Internet
>     (Zone.Identifier): al abrirlo consulta la nube, y ahí bloqueó el portable de
>     un solo .exe de la build 38 como «Wacatac.B!ml». Analizar ese mismo archivo
>     con MpCmdRun daba cero amenazas, así que no basta con analizar: hay que
>     abrirlo. No cambia nada de Defender ni restaura nada de la cuarentena.
>
>     Del ZIP, extraído con todos sus archivos marcados, y del portable de un solo
>     .exe se ejecuta «--help». El instalador se intenta abrir sin permisos: Windows
>     contesta que hace falta el administrador después de que Defender lo haya
>     dejado pasar, y no se instala nada.
>
>     Sale con 0 si todos se abren, 1 si alguno no, y 2 si se abren pero Defender
>     no estaba en condiciones de opinar.
>
>
>     windows\test-downloaded-packages.ps1 -Package release\WTerminal-Unpacked-1.0.0.zip, release\WTerminal-1.0.0-x64-setup.exe

*PowerShell · 110 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Set-InternetMark` | función | — |
| `Open-Package` | función | «opened», «admin» o el motivo por el que no se abre. |
