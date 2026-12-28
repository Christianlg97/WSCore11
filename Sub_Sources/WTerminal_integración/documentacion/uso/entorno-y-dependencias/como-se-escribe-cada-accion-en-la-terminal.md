# WTerminal · Cómo se escribe cada acción en la terminal

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entorno y dependencias](README.md)

## 8. Cómo se escribe cada acción en la terminal

Cada acción se escribe como **una sola línea** en la terminal. De fábrica aparece
entera de golpe («Escribir de golpe la orden de los botones (no la salida)»,
`actionCommandsAtOnce`, encendido de fábrica desde el 15-11); apagado, se ve
escribir como la repinta la shell. Solo toca **la línea de la orden** que
escribe el botón, nunca la salida de los programas, y solo se nota con Clink
(cmd) o PSReadLine (PowerShell), que repintan esa línea letra a letra; sin
ellos ya sale de golpe. El texto de la casilla lo dice desde el 26-11, porque
Romen la buscaba para que la salida llegara línea a línea. En PowerShell
(desde el 14-11) toda la acción va en `ui-N.ps1` de la carpeta de sesión, en
UTF-8 con BOM, y solo se teclea `. '<carpeta de sesión>\ui-N.ps1'`: el archivo
borra esa línea, pinta la cabecera, ejecuta la orden en la misma sesión (lo que
cambie se queda, como si se hubiera tecleado) y cierra con el veredicto de `$?`
y `$LASTEXITCODE`. Encadenada medía unos mil caracteres y PSReadLine la
repintaba entera a cada tecla: se veía escribir letra a letra aunque la opción
de escribir de una vez estuviera encendida, también al lanzar un `.ps1` de la
Biblioteca, que siempre va a una pestaña de PowerShell. La ruta va entera (no
`$env:WSTERM_UI`) porque una pestaña elevada con NSudo puede no heredar la
variable. En bash, zsh, sh y fish (desde el 16-11) es igual: la acción va en
`ui-N.sh` (`ui-N.fish` en fish), con fin de línea LF y sin BOM, y solo se
teclea `. '<ruta>'` (`source '<ruta>'` en fish), con la ruta como la ve esa
shell: `/mnt/c/…` dentro de WSL y `/c/…` en Git Bash, la misma con la que cargó
su inicializador (`console_ui::sh_framed`, `path_in_shell`). Encadenada, la
línea medía cientos de caracteres y la shell la repetía entera. En bash, zsh y
sh el archivo acaba en `(exit $__wsterm_rc)`, así que el prompt lee el código
de la orden y no el del cierre. En Docker, ADB o Wine la shell no ve la carpeta
de sesión del equipo (`Transport::loads_host_files`) y la acción se sigue
tecleando encadenada. En cmd, donde un `echo` por mensaje dejaba varias órdenes en pantalla, la línea es
`call "%WSTERM_UI%\ui-N-ini.cmd" & <orden real> & call "%WSTERM_UI%\ui-N-fin.cmd"`:
la cabecera y el cierre están en dos archivos de la carpeta de sesión
(`console_ui::cmd_framed`) y el cierre guarda el código real de la orden en
`WSTERM_RC` (también los negativos de WinGet). `&&` y `||` atan más que `&`,
así que una orden compuesta sigue siendo un solo bloque. Si esos archivos no se
pueden escribir, cmd vuelve al formato de varias líneas y las demás shells a la
línea encadenada (`console_ui::ps_framed`, `sh_framed`).

El marco es el mismo en todas: `┌─ VERBO ────…`, el asunto, la orden y
`└────…`, a 60 columnas. En cmd la orden y el asunto van enteros, sin recortar,
porque la línea tecleada se borra y la cabecera es el único sitio donde se lee
la orden; desde el 16-11 lleva también las dos reglas (antes solo «┌─ VER» y
«└»). La forma de reserva de cmd, la tecleada, conserva el marco corto para no
alargar la línea que repite cmd.

---

[← Python: pyreadline3](python-pyreadline3.md) · [Los scripts de PowerShell lanzados desde cmd →](los-scripts-de-powershell-lanzados-desde-cmd.md)
