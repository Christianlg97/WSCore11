# WTerminal · `ls` y `ll` en Windows

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Órdenes internas y alias](README.md)

## 2. `ls` y `ll` en Windows

En Windows, `ls` y `ll` entienden las opciones de Unix más habituales, en
cualquier combinación (`ls -la`, `ls -ltr`, `ls -1`): `-a` enseña los ocultos,
`-R` entra en subcarpetas, `-t` y `-S` ordenan por fecha y por tamaño (`-r`
invierte el orden), `-1` da solo los nombres, y `-l`, `-h` y `-d` no cambian
nada porque el listado ya es largo. `ll` es `ls -la`.

- **cmd**: `doskey` no puede leer argumentos, así que `ls` llama a
  `wt-ls.cmd` en la carpeta de sesión (`aliases::CMD_LS_SCRIPT`), que traduce
  las opciones a `dir` (`/a`, `/s`, `/o:-d`, `/o:-s`, `/b`), deja pasar los
  modificadores propios de `dir` (`/w`, `/o:n`…) y cambia `/` por `\` en las
  rutas. Antes `ls -l .cargo` era `dir -l .cargo` y `dir` decía «No se
  encuentra el archivo» por `-l` antes de listar la carpeta.
- **PowerShell**: `ls` es una función (`aliases::POWERSHELL_LS_BODY`); sin
  opciones de Unix es `Get-ChildItem` tal cual, con sus parámetros (`-Force`,
  `-Name`…). La inicialización quita antes el alias integrado `ls` de
  PowerShell: un alias gana a una función con el mismo nombre, y la función
  de WTerminal nunca llegaba a ejecutarse (`ls -la` fallaba con «No se
  encuentra ningún parámetro que coincida con 'la'»).

---

[← Alias que se inyectan](alias-que-se-inyectan.md) · [Los scripts personales →](los-scripts-personales.md)
