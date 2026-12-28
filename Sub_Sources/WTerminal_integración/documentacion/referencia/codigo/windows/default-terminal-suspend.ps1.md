# `windows/default-terminal-suspend.ps1`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `windows/default-terminal-suspend.ps1`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Aparta durante una build la terminal predeterminada de WTerminal y la repone al terminar (lo llaman `windows/build.ps1` y el orquestador de la VM; quien la aparta es quien la repone, y lo apuntado sobrevive a un corte o un reinicio).

**Lo que dice el propio archivo:**

> Apaga durante una build la terminal predeterminada de WTerminal y la vuelve
>     a encender al terminar (16-12).
>
>
>     Con WTerminal como terminal predeterminada de Windows, cada consola nueva
>     (las que abren la build, las pruebas E2E, el instalador) acabaría en una
>     pestaña de WTerminal. Antes de la build:
>
>       -Action Suspend   Si la terminal predeterminada es WTerminal, apunta qué
>                         ejecutable la tenía y si también estaban las consolas de
>                         administrador, y la apaga (`integration set
>                         default-terminal off`, que devuelve lo que había).
>                         Código 10 si la apagó ahora (quien la apagó es quien la
>                         repone), 0 si no había nada que hacer o ya estaba
>                         suspendida por otra build.
>       -Action Resume    Si hay algo apuntado, la vuelve a encender con la
>                         WTerminal que haya (la apuntada o la instalada) y repone
>                         lo de administrador. Si no hay ninguna WTerminal, deja
>                         lo apuntado para la próxima vez.
>       -Action Status    Dice cómo está.
>
>     Lo apuntado vive en un archivo (por defecto
>     %LOCALAPPDATA%\WTerminal\build-default-terminal.json): si una build se corta
>     o la máquina se reinicia a mitad, la siguiente lo repone al terminar.

*PowerShell · 147 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Write-Note` | función | — |
| `Get-Value` | función | — |
| `Test-Active` | función | — |
| `Get-RegisteredExe` | función | El wterminal.exe del servidor registrado (`"C:\…\wterminal.exe" handoff-server`). |
| `Test-Admin` | función | — |
| `Invoke-WTerminal` | función | — |
| `Clear-Delegation` | función | Sin ningún wterminal.exe que lo apague: %%Startup vuelve a lo de antes a mano (lo que guardó WTerminal al encenderlo; «-» es que no había nada). |
