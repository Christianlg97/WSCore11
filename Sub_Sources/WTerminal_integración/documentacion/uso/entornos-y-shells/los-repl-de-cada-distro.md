# WTerminal · Los REPL de cada distro

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entornos y shells](README.md)

## 3. Los REPL de cada distro

Los REPL de una distro se abren con el mismo PATH con el que se detectaron:
`wsl.exe --exec sh -lc '<PATH de login + carpetas de usuario>; exec "$0" "$@"'
<intérprete>` (`wsl::repl_launch_args`). Las carpetas de usuario
(`USER_BIN_DIRS`: `~/.local/bin`, `~/.cargo/bin`, nvm, asdf, mise, volta, bun,
deno…) son las mismas que recorre la sonda y se añaden al final del PATH, así
que lo que configura el usuario manda. Antes el REPL se lanzaba con
`wsl -- <intérprete>` (sin login): en Ubuntu sobre WSL 1 la sonda encontraba
el `node` de `~/.local/bin`, pero el REPL arrancaba el `/usr/bin/node` del
sistema, que WSL 1 no puede ejecutar («Exec format error»), y la pestaña se
quedaba sin prompt. Además, el inventario prueba en paralelo cada intérprete
ELF presente (`timeout 3 sh -c 'exec <ruta> --version'`; solo el código 126,
«no se puede ejecutar», cuenta como roto) y los que no arrancan quedan en
`unrunnable` y no se ofrecen como REPL. Hay dos casos que no se ven con el
código 126:
- **Perl sin su depurador:** el `perl-base` de Debian no trae `perl5db.pl`, y
  sin él no hay REPL.
- **groovysh con Java 24 o posterior:** el Groovy 2.4 de Debian y Ubuntu llega
  como dependencia de su `gradle` y llama a `System.setSecurityManager`, que
  esas versiones de Java ya no permiten. `--version` sale bien, pero el REPL
  moría con una traza al abrirse (build 96, Ubuntu 26.04 con OpenJDK 25). La
  sonda arranca groovysh con `:exit` (unos 3 s, en paralelo) y lo marca roto si
  aparece «Security Manager is not supported».

El prompt de un REPL de WSL se reconoce igual que el nativo: `replLanguageId`
saca `tcl` tanto de `lang:tcl` como de `wsl:Ubuntu:lang:tcl`. Antes solo se
quitaba un `lang:` inicial. En la build 96, tclsh (`%`), SBCL (`*`), Maxima
(`(%i1)`) y SWI-Prolog (`?-`) ya mostraban su prompt dentro de Ubuntu, pero la
entrada seguía bloqueada hasta el plazo de seguridad. A zsh sin `.zshrc` le
pasaba lo mismo (~35 s), porque su prompt de fábrica (`equipo% `) termina en
`%`. En una pestaña de zsh ese prompt cuenta como prompt solo si `%` va pegado
al nombre del equipo o a una ruta, para que «Descargando 100%» no cuente.

Si `wsl.exe` sale con error al poco de abrirse por un fallo pasajero del
servicio, la pestaña se reabre una vez a los 2 s. Los fallos pasajeros son el
cierre forzado de la VM (`0x80370107`), `Wsl/Service/E_UNEXPECTED` y
`Wsl/Service/WSAETIMEDOUT`, que es el servicio sin contestar a tiempo.

---

[← El inventario detallado](el-inventario-detallado.md) · [Cómo se comprueba cada distro WSL →](como-se-comprueba-cada-distro-wsl.md)
