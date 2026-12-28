# WTerminal · Explorador, buscador y asociaciones

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Integración con Windows](README.md)

## 6. Explorador, buscador y asociaciones

Todo se registra para el usuario (HKCU), sin administrador, y solo con lo que
Windows documenta para las aplicaciones. WTerminal **nunca** cambia el tipo de
archivo de otra aplicación, ni su icono, ni la elección que el usuario haya
hecho en «Abrir con» (`UserChoice`).

| Elemento | Dónde se registra (en `HKCU\Software\Classes` si no se dice otra cosa) | Orden |
|---|---|---|
| «Abrir WTerminal aquí» en carpetas, su fondo y los discos (`menus`) | `Directory\shell\WTerminal`, `Directory\Background\shell\WTerminal` y `Drive\shell\WTerminal` | `"wterminal.exe" "--open-path" "%V"` |
| «Abrir con WTerminal» en cualquier archivo (`any-file`, apagado de fábrica) | `*\shell\WTerminal`, con `AppliesTo` para que no salga en los programas ni en los accesos directos | `"wterminal.exe" "--open-path" "%1"` |
| «Abrir WTerminal aquí como administrador» (`admin-menu`) | Los mismos sitios de carpetas, con `WTerminal.Admin` y `HasLUAShield` (el escudo) | `"wterminal.exe" open --admin --cwd "%V"` |
| «Ejecutar en WTerminal» (`assoc.<ext>.run`) | `SystemFileAssociations\.<ext>\shell\WTerminal.Run` | `"wterminal.exe" run "%1"` |
| «Abrir con WTerminal» de una extensión (`assoc.<ext>.open`, apagado de fábrica) | `SystemFileAssociations\.<ext>\shell\WTerminal.Open` | `"wterminal.exe" edit "%1"` |
| WTerminal en «Abrir con» de Windows (va con `assoc.<ext>.run`) | `HKCU\Software\RegisteredApplications` y `HKCU\Software\WTerminal\Capabilities\FileAssociations`, con un tipo de archivo propio por extensión: `WTerminal.Script.<ext>` | `"wterminal.exe" run "%1" %*` |
| Doble clic (`assoc.<ext>.default`) | `.<ext>` = `WTerminal.Script.<ext>`, solo si la extensión no es de ninguna aplicación | La misma |
| WTerminal en el buscador (`search`) | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\WTerminal.lnk` (si la versión instalada no tiene ya el suyo para todos) y «terminal» en Win+R (`App Paths\terminal.exe`) | Abre WTerminal |

Los elementos entre paréntesis son los de `wterminal integration set`. Un grupo
entero de extensiones se enciende o se apaga con `assoc-group.<grupo>.<verbo>`.
En Ajustes › Integración › Integración de Windows salen agrupadas, con un buscador y
una casilla por grupo.

### Las extensiones

Salen de una sola tabla, la de lo que WTerminal sabe ejecutar
(`FILE_RUNNERS`, `src-tauri/src/scripts/runners.rs`): una fila nueva aparece
sola en el Explorador, en Ajustes, en [la Biblioteca](../../uso/biblioteca/que-tipos-de-script-reconoce.md)
y en las pruebas. Son 117; en negrita, las que
además se proponen para el doble clic:

| Grupo | Extensiones |
|---|---|
| Shells (`shells`) | `.bat` `.cmd` **`.ps1`** **`.sh`** **`.bash`** **`.zsh`** **`.ksh`** **`.fish`** **`.nu`** **`.xsh`** **`.elv`** **`.mysh`** |
| Windows (`windows`) | **`.vbs`** `.wsf` `.ahk` |
| Lenguajes de scripts (`scripting`) | **`.py`** **`.pyw`** `.pyz` `.ipy` **`.js`** **`.mjs`** **`.cjs`** **`.ts`** **`.mts`** **`.cts`** `.jsx` `.tsx` **`.rb`** `.php` `.phar` **`.pl`** `.raku` `.lua` `.fnl` `.janet` `.tcl` `.scd` |
| Java y la JVM (`jvm`) | `.java` `.jar` `.jsh` `.kts` `.scala` `.sc` `.groovy` `.clj` `.kt` |
| Lenguajes que se compilan (`compiled`) | `.c` `.cpp` `.cc` `.cxx` `.rs` `.swift` `.f90` `.f95` `.go` `.zig` `.nim` `.nims` `.cr` `.v` `.vsh` `.dart` `.cs` `.csx` `.hx` `.hxml` |
| Lenguajes funcionales y lógicos (`functional`) | `.hs` `.lhs` `.ml` `.sml` `.fsx` `.rkt` `.scm` `.lisp` `.exs` `.ex` `.erl` `.escript` `.lean` `.idr` `.prolog` `.pi` `.fth` |
| Cálculo y estadística (`math`) | `.jl` `.r` `.m` `.mac` `.gp` `.wls` `.ipynb` |
| Bases de datos (`databases`) | `.sql` `.sqlite` `.sqlite3` `.db` `.db3` `.duckdb` `.ddb` `.pgsql` `.psql` `.cypher` `.cql` |
| Herramientas de construcción (`tools`) | `.just` `.mk` `.mak` `.cmake` `.ninja` `.rake` `.gguf` |
| Máquinas virtuales y WSL (`machines`) | `.wsl` `.dockerfile` `.containerfile` `.apk` `.vbox` `.ova` `.ovf` `.qcow2` `.wsb` |

- **De fábrica** se encienden las que se pueden ejecutar en el equipo o cuyo
  programa instala WTerminal. [Las demás](#las-que-esperan-a-su-programa) esperan
  a que aparezca el suyo: por eso Windows puede enseñar menos de 117.
- **Si falta el programa**, al ejecutar el archivo WTerminal ofrece instalarlo con
  su catálogo.
- **Las que añade el usuario** en `scriptRunCommands` salen en su propio grupo y
  se registran como las demás.
- Los lenguajes que se compilan se compilan en la carpeta temporal y, si no hay
  errores, se ejecutan.
- `.exe`, `.msi`, `.lnk` y demás archivos que son de Windows no se asocian nunca.

### Las que esperan a su programa

El catálogo de WTerminal no tiene instalador para Windows de estos programas. Si
ofreciera sus archivos sin el programa, «Ejecutar en WTerminal» y el doble clic
acabarían en un error que no podría arreglar. Por eso **no se registran hasta que
el programa está en el equipo**:

| Extensiones | Programa que esperan |
|---|---|
| `.mysh` | `mysh` (mysh) |
| `.wsf` | `cscript` (Windows Script Host, viene con Windows) |
| `.fnl` | `fennel` (Fennel) |
| `.tcl` | `tclsh` (Tcl) |
| `.clj` | `clojure` o `clj` (Clojure) |
| `.v` `.vsh` | `v` (V) |
| `.csx` | `csi` (C# interactivo) |
| `.idr` | `idris2` (Idris 2) |
| `.pi` | `picat` (Picat) |
| `.fth` | `gforth` (Gforth; está en WinGet, pero la descarga que anuncia ya no existe) |
| `.gp` | `gp` (PARI/GP) |
| `.wls` | `wolframscript` (Wolfram Language) |
| `.duckdb` `.ddb` | `duckdb` (DuckDB) |
| `.cypher` | `cypher-shell` (Neo4j) |
| `.cql` | `cqlsh` (Cassandra) |
| `.mk` `.mak` | `make`, `gmake` o `mingw32-make` (Make) |

- **Cuándo se encienden.** WTerminal lo mira al arrancar: tras instalar el
  programa, con su orden en el PATH, basta con volver a abrirla. No hay que
  activar nada.
- **Mientras tanto** salen en Ajustes › Integración › Integración de Windows con el
  programa que les falta, y se pueden encender a mano.
- Las demás extensiones salen aunque falte su programa, porque WTerminal lo
  instala.

### Quién abre un archivo con doble clic

| Caso | Qué pasa |
|---|---|
| Ninguna aplicación abre esa extensión | La abre WTerminal, sin preguntar |
| Ya la abre otra y WTerminal también se ofrece | Windows pregunta **una vez** «¿Cómo quieres abrir este archivo?», con las dos. Lo que se elija con «Siempre» queda |
| El usuario ya había elegido otra | Se queda la que eligió. WTerminal sale en «Abrir con» |
| `.bat` y `.cmd` | Los abre siempre Windows en una consola: con WTerminal como [terminal predeterminada](terminal-predeterminada-el-traspaso-de-consolas.md), esa consola es una pestaña |

- La pregunta la hace Windows cuando una extensión tiene varias aplicaciones
  que la abren y el usuario no ha elegido ninguna. Ninguna aplicación puede
  contestarla por él, y WTerminal no lo intenta.
- «Elegirlas en Windows» (Ajustes) abre la página de WTerminal en Configuración ›
  Aplicaciones › Aplicaciones predeterminadas
  (`ms-settings:defaultapps?registeredAppUser=WTerminal`), donde se pueden poner
  todas de una vez.
- Apagar una extensión la deja como estaba, también si Windows ya preguntaba
  antes por las aplicaciones que tenía.
- **Si falta el ejecutable de WTerminal** (se borró a mano o se lo llevó un
  antivirus), las demás aplicaciones siguen abriendo lo suyo. En las extensiones
  sin una elección hecha, Windows puede seguir preguntando hasta que se elija
  una con «Siempre».

### Varias copias, actualizar y desinstalar

- **Una copia que ya no existe.** Si los menús, las extensiones o «terminal»
  apuntan a un ejecutable de WTerminal que ya no está (se movió o se borró el
  portable), la copia que arranca los pone a su nombre. Lo de otra copia que
  sigue existiendo no se toca.
- **Actualizar.** Lo de fábrica se enciende una vez por versión
  (`ExtrasDefaults`, ahora 8): quien tenía una anterior recibe solo lo nuevo, y
  lo que apagó sigue apagado. La 8 quita «Abrir con WTerminal» de cualquier
  archivo, que pasa a tener su casilla, y enciende la terminal predeterminada si
  no se había elegido otra.
- **Lo que hacían las versiones 1 a 6 de lo de fábrica.** Cambiaban el verbo
  predeterminado, el «Abrir» y el icono de los tipos de archivo de otras
  aplicaciones, y escribían la elección de «Abrir con». Al arrancar, WTerminal lo
  devuelve todo a como estaba (`platform/windows_shell_legacy.rs`) y registra de
  nuevo, con lo de esta página, lo que el usuario tenía encendido. Una elección
  que el usuario haya hecho después no se toca.
- **Desinstalar** lo quita todo, salvo lo que registró otra copia que sigue
  existiendo.
- «Nueva pestaña en la ventana abierta» es lo de fábrica para todo lo que llega
  de fuera (`externalOpenTarget = "tab"`); con `window`, cada uno en su ventana.
- Los accesos y los menús llevan solo el nombre del programa: «WTerminal».

### Dónde está en el código

| Archivo (`src-tauri/src/platform/`) | Qué lleva |
|---|---|
| `explorer_menus.rs` | Los menús de carpetas, discos y archivos, `wterminal://` y Win+R |
| `script_associations.rs` | Las extensiones: sus verbos, «Abrir con» y el doble clic |
| `windows_shell_extras.rs` | El acceso del buscador, lo de fábrica y su versión |
| `windows_shell_legacy.rs`, `shell_startup_legacy.rs` | Deshacer lo que escribían las versiones anteriores |
| `registry_hive.rs` | Leer y escribir el registro; las pruebas usan una rama aparte |
| `shell_probe/` | Las pruebas en el [Explorador de verdad](../../desarrollo/pruebas/la-integracion-con-windows.md) |

---

[← Terminal predeterminada: el traspaso de consolas](terminal-predeterminada-el-traspaso-de-consolas.md) · [Pruebas →](pruebas.md)
