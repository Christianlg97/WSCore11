# WTerminal · Acciones del catálogo que necesitan administrador

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entornos y shells](../README.md) › [Permisos de administrador y NSudo](README.md)

## 9.6 Acciones del catálogo que necesitan administrador (21-11)

Algunas acciones solo funcionan como administrador: añadir o quitar
capacidades de Windows (OpenSSH), activar características opcionales,
`dism`, instalar o actualizar WSL (`wsl --install --no-distribution`,
`wsl --update`) y las instalaciones para todos los usuarios. El catálogo las
reconoce por su orden (`windows_command_needs_admin`), sin marcarlas a mano,
para que ninguna nueva se quede fuera; las de Chocolatey, cuya orden no lo
delata, llevan `needs_admin`. La tarjeta lo avisa antes de pulsar
(«Necesita administrador…»). Al lanzarla (`install_run`):

1. si WTerminal ya es administrador, se ejecuta tal cual;
2. si no, se lanza con **gsudo**, o con el **sudo de Windows** en modo «En
   línea»: Windows pide el UAC solo para esa acción y la salida se ve en la
   misma pestaña. Una acción de PowerShell va en un PowerShell aparte, con el
   mismo veredicto de salida que desde cmd y el script en un archivo de la
   carpeta de sesión, pasado por su ruta completa (`elevated_powershell_command`).
   Antes iba en `-EncodedCommand`, y el de Chocolatey con la plantilla de la
   carpeta propia pasaba de los 8191 caracteres de una línea de cmd: «La línea
   escrita es demasiado larga» y la acción ni empezaba (28-11, VM nueva);
3. si no hay ninguno, se instala gsudo en la misma orden y se sigue
   (`with_gsudo_installed`, 29-11). Un único script de PowerShell, que vale
   desde cualquier pestaña:
   - instala gsudo con la acción del catálogo (`winget-gsudo`, `gerardog.gsudo`);
   - relee el PATH del registro;
   - busca `gsudo.exe` y lanza con él la acción elevada.

   Si gsudo no queda instalado, la acción se para y lo dice. Antes salía la
   barra «Esta acción necesita permisos de administrador» con «Instalar gsudo»
   y había que volver a pulsar la acción: al usuario final le podía pasar igual.

Se prueban de verdad con la suite `admin-actions` (05-12): con WTerminal sin
elevar y en un equipo donde elevar no pregunta, se pulsan desde su botón todas
las actualizaciones que necesitan administrador y se quitan y se vuelven a
poner Ant y Maven. Al pasarlas salió un fallo: con
el OpenSSH de WinGet (`Microsoft.OpenSSH.Preview`) en el PATH, la detección
daba el cliente SSH por instalado y ofrecía «Desinstalar», que quita la
capacidad de Windows `OpenSSH.Client`; esa capacidad no estaba, así que la
acción acababa con ✔ y `ssh` seguía ahí. Ahora «Desinstalar» comprueba solo la
capacidad (`windowscapability:OpenSSH.Client~~~~0.0.1.0`, sin `|ssh`), e
«Instalar» y «Ver versión» siguen aceptando cualquier `ssh` del PATH. Y otro:
las búsquedas del PATH (`path_env::which`) se guardan un minuto para que una
detección completa no repita las mismas, pero ni lanzar una acción ni
comprobar una herramienta las olvidaba. Al abrir el apartado de Ant justo antes
de pulsar «Desinstalar», la comprobación de después seguía encontrando `ant` y
volvía a ofrecer quitarlo. Ahora `install_run` (con el resto de cachés de
detección, `invalidate_detection_caches`) e `install_check` limpian esas
búsquedas: comprobar una herramienta da su estado de ahora. Y un tercero, en el
panel: tras una acción, al reabrirlo enseñaba la lista de la última detección
completa (de antes de la acción), y abrir un apartado solo comprueba lo que
está en «Comprobar», así que seguía ofreciendo «Desinstalar Ant», y no
«Instalar», hasta «Repetir detección». Ahora el panel recuerda las
herramientas sobre las que lanzó una acción en la sesión y, en cada apertura,
vuelve a comprobar su familia (`recheckRanFamilies`), añadiendo las acciones
que antes no aplicaban; «Repetir detección» olvida la lista. Se comprueban en
cada apertura porque la acción puede seguir en marcha al reabrir el panel.

Tras quitar Ant o Maven, su tarjeta pasaba a «Instalar» pero seguía ofreciendo
«Ver versión instalada», que solo daba «no se reconoce». Lo hacían a propósito
los dos lados: el backend (`is_diagnostic_action` en `install_check`) y el panel
conservaban cualquier diagnóstico (versión, estado, dispositivos) aunque
faltara la herramienta. Ahora «Ver versión» se va con ella en los dos
(`is_version_action` en el backend; `keepsWhenAbsent` en el panel, que solo
conserva lo que no depende de la herramienta, sin `requiresCmd`, como la lista
de WSL o la comprobación de CrossOver), y «Comprobar Hyper-V» y los demás
diagnósticos que explican por qué falta algo se quedan. Al volver a ponerla, la
misma comprobación la añade de nuevo. Un timeout no cambia nada: vuelve como
`unknown` y conserva sus acciones como antes. `admin-actions` y la suite
destructiva miran la tarjeta del panel después de cada paso de la ida y vuelta.

Acciones de Chocolatey elevadas y la carpeta propia (06-12, suite destructiva).
Tres fallos que solo salían al quitar y volver a poner de verdad:

- «Actualizar» y «Desinstalar» con Chocolatey valían con cualquier copia del
  programa. Con el NSudo que trae WinSlim (`C:WSCore`), tras quitar el paquete
  el panel seguía ofreciendo quitarlo. Ahora piden su paquete
  (`chocolatey:<paquete>|__package__`); «Ver versión» vale con cualquiera.
- La comprobación del paquete no encontraba la carpeta de Chocolatey de la
  carpeta propia: `WTERMINAL_PROGRAMS` la publica la app para lo que lanza, no
  en su propio entorno. Ahora la busca también ahí y junto a `choco.exe`.
- Una acción elevada con gsudo no recibía las variables de la carpeta propia
  (`WTERMINAL_PROGRAMS`, `CARGO_HOME`…): gsudo sale con el entorno del usuario.
  Chocolatey no veía `ChocolateyToolsLocation`, guardaba `C:	ools` para el
  usuario y «Desinstalar Nim» buscaba en `C:	oolsNim` lo que «Instalar» había
  dejado en la carpeta propia. Ahora el guion elevado empieza poniendo esas
  variables si faltan (`elevated_environment_prefix`), y la orden de Chocolatey
  guarda `ChocolateyToolsLocation` para el usuario cuando no está definida (los
  guiones de los paquetes la leen del registro, no del proceso).
- Tras «Desinstalar Nim», que deja sus archivos en la carpeta de herramientas,
  la app seguía encontrando `nim`: su propio PATH solo se ampliaba con lo nuevo
  del registro y nunca perdía nada. Ahora, antes de cada comprobación del panel
  y al arrancar, sale de él lo que estaba en el PATH persistente y un
  desinstalador ha quitado (`refresh_system_path`); lo que la app heredó de su
  lanzador no se toca nunca.
- «Desinstalar MariaDB» abría el asistente de su instalador y se quedaba
  esperando a que alguien pulsara «Next», y el de PostgreSQL (InstallBuilder)
  se copiaba a sí mismo: WinGet daba ✔ al momento y su ventana seguía abierta.
  WinGet ejecuta el desinstalador que registró el programa y ni con `--silent`
  lo calla. Ahora, con el nombre que lista WinGet, WTerminal busca el programa
  en «Aplicaciones instaladas» y lo quita en silencio, elevado: con su
  `QuietUninstallString` si la registró (R) o según su instalador (MSI
  `msiexec /x {código} /qn`, Inno `/VERYSILENT`, InstallBuilder
  `--mode unattended`, NSIS `/S`, como QEMU). Da ✔ cuando el programa ha
  desaparecido de «Aplicaciones instaladas» (como mucho 10 min) y no queda
  ningún ejecutable en su carpeta (como mucho 2 min más: el de PostgreSQL quita
  su entrada antes de acabar de borrar). Si no lo
  reconoce, usa `winget uninstall --silent`.
- Una acción corre en la pestaña abierta, que guarda el PATH con el que
  arrancó: tras instalar PostgreSQL, su «Ver versión» no encontraba `psql`
  aunque la app ya lo veía. Ahora, en cada acción de PowerShell, la app deja en
  `path.txt` de la carpeta de sesión el PATH que ve en ese momento y la acción
  añade al final del suyo las carpetas que le falten (`current_path_prefix`);
  en una pestaña de PowerShell se quedan para lo que se escriba después.
- La comprobación de una herramienta tras una acción reutilizaba la lista de
  WinGet de hace menos de un minuto, que podía haberse sacado mientras la
  acción corría: tras «Desinstalar PostgreSQL» lo seguía dando por instalado.
  Ahora, si esa lista dice «instalado» pero su programa no aparece, se
  pregunta por ese paquete (`winget list --id`, hasta 15 s:
  `winget_targeted_state`).
- Esa pregunta, con el paquete ya quitado, sale con el código 0x8A150014
  («ningún paquete coincide», -1978335212), y la app lo tomaba por un fallo de
  WinGet: R recién desinstalado se quedaba en «Comprobar» en vez de ofrecer
  «Instalar» (build 115, 07-12). Ahora las consultas de solo lectura a WinGet
  (`winget_probe`) tratan ese código como una respuesta sin el paquete
  (`WINGET_NO_PACKAGE_FOUND`).

«Actualizar todo con winget» y los paquetes que piden administrador (07-12).
WinGet no se eleva solo cuando un MSIX lo necesita: el de ChatGPT
(`OpenAI.ChatGPT`) falla sin elevar con 0x80073D28 («hacen falta privilegios
de administrador») y la acción acababa en error. Elevado se instala bien y
queda registrado para el usuario. Ahora (`WINGET_UPGRADE_ALL`):

- La pasada de siempre (`winget upgrade --all --include-unknown --source
  winget`) sigue sin elevar, para que lo instalado para el usuario se quede
  del usuario. Su salida se lee línea a línea: con la salida redirigida WinGet
  no pinta barras de progreso y escribe en la página de códigos de la consola,
  la misma con que la lee PowerShell (forzar UTF-8 rompería las tildes).
- Cada paquete se anuncia con su `[Id]`. Los que fallan por administrador
  (0x80073D28 de MSIX, 1925 de MSI) se reintentan elevados, solo ellos y por
  su Id: con gsudo, con el sudo de Windows en línea o, si no hay ninguno, en
  una ventana de administrador cuya salida se copia en la pestaña al terminar.
  Un fallo de otro tipo no se eleva, y si WTerminal ya es administrador no hay
  nada que reintentar.
- `upgrade --all` solo dice «terminó con fallos» (0x8A15002C). Tras el
  reintento, lo reintentado vale por lo que responde WinGet elevado, y el ✔
  llega solo si ningún otro paquete intentado sigue con una actualización
  pendiente (`winget list --id <Id> -e --upgrade-available`, uno a uno, sin
  depender del ancho de la tabla). Si queda alguno, se nombra y la acción sigue
  en error.
- Lo reintentado no se mira en la lista (build 118, en el equipo de Romen):
  ChatGPT estaba abierto, WinGet elevado lo dejó preparado («Se instaló
  correctamente. Reinicie la aplicación para completar la actualización») y,
  hasta reiniciarlo, la lista lo seguía dando por pendiente: la acción acababa
  en ✘ aunque se había actualizado. Ahora acaba en ✔ y avisa de que la versión
  nueva se aplica al volver a abrir la aplicación.
- Lo que WinGet lista y no intenta se nombra (08-12). En el mismo equipo,
  QuickLook (`QL-Win.QuickLook`, 4.5.0.0 → 4.6.0) salía en la tabla y
  `upgrade --all` lo saltaba sin decir nada y acababa con éxito: la acción decía
  «completado». `winget upgrade --id QL-Win.QuickLook -e` explica que la versión
  nueva «no se aplica a su sistema o requisitos» (su manifiesto solo trae un
  instalador para el usuario, y estaba instalado para todo el equipo); no había
  ningún pin. Ahora se lee la tabla del principio y lo que no llega a intentarse
  se nombra en amarillo con esa orden, sin cambiar el veredicto (es decisión de
  WinGet) y sin forzarlo (podría saltarse un pin del usuario o una
  actualización que el paquete pide hacer a mano).
- La cabecera enseña la orden de WinGet y no el guion: un guion que empieza por
  `<# orden #>` enseña esa orden (`command_preview`).
- Prueba real en la VM (11-12, 18 actualizaciones pendientes, desde el botón
  con la suite `real-install` y `E2E_REAL_INSTALL_IDS=winget-upgrade`): se
  actualizaron 14; la acción acabó en ✘ **sin una palabra** porque el veredicto
  solo se daba tras un reintento elevado y nada había pedido administrador.
  Quedaron PowerShell 7 («Reinicie la aplicación»: estaba abierto), Git (su
  instalador se para si algún programa de Git for Windows está abierto; eran un
  `tail` y un `grep` míos) y MongoDB Shell (MSI para el usuario, 1603: su
  carpeta la había creado un proceso elevado y sin elevar no podía
  reescribirla; el registro del instalador decía 1304 y 1926). Ahora:
  - el veredicto se da siempre que algo no acabe limpio: «Siguen sin
    actualizar: …» y, por cada uno, la línea de error de WinGet y la ruta del
    registro de su instalador;
  - lo que espera a reiniciarse («Reinicie la aplicación», o el equipo) cuenta
    como hecho y se nombra aparte;
  - un MSI que falla y cuyo registro dice 1303, 1304, 1310, 1925, 1926 o 1730
    (sin permiso para escribir) se reintenta elevado, como los MSIX: elevado,
    MongoDB Shell se actualizó bien;
  - el PowerShell elevado del reintento corre con `$ProgressPreference`
    apagado (con gsudo, su progreso llegaba a la pestaña como `#< CLIXML`).
  - pendiente es que `winget list --id <Id> -e --upgrade-available` **nombre**
    el paquete: WinGet responde «No se encontró ningún paquete» con código 0, y
    bat, recién actualizado, salía como «Siguen sin actualizar» (segunda prueba
    real, 11-12).

Test: `actualizar_todo_reintenta_elevado_solo_lo_que_pide_administrador`, con
un `winget.cmd` y un `gsudo.cmd` simulados: todo bien, fallo de permisos, otro
fallo (que ahora dice cuál y por qué), los dos a la vez, «Reinicie la
aplicación» sin nada de administrador y un MSI sin permiso para escribir.

Programas que su instalador deja fuera del PATH (06-12). MariaDB, PostgreSQL,
R, OpenVPN y QEMU se instalaron con ✔ desde el panel y WinGet los daba por
instalados, pero ninguno añade su carpeta `bin` al PATH: `mariadb`, `psql` o
`R` no se encontraban, «Ver versión» daba «no se reconoce», sus entornos
(`lang:mariadb`, `lang:r`…) no salían y la sonda de la build los daba por no
instalados. Les pasaba lo mismo a MySQL, Make (GnuWin32), Maxima, SWI-Prolog
y 7-Zip. Ahora WTerminal busca cada uno por la carpeta que registró su
instalador en «Aplicaciones instaladas» (OpenVPN, 7-Zip y VirtualBox la
apuntan en su propia clave del registro, `OWN_KEYS`), por su sitio en la carpeta propia
(`programas<id>`) y por Program Files, y pone su carpeta DETRÁS del PATH
de todo lo que lanza (`packages::program_paths`): no tapa nada de lo que el
PATH ya encuentra y no toca el PATH del sistema, como dejan sus instaladores.
Se recalcula al arrancar, al guardar Ajustes y tras cada acción del panel, así
que lo que se acaba de instalar se puede usar en la pestaña siguiente. La
instalación real del catálogo (`real-install`) ya no da por buena una
instalación solo porque se detecte: pulsa su «Ver versión» en una pestaña
nueva y tiene que acabar con ✔. Con `E2E_REAL_INSTALL_VERIFY_INSTALLED=1`
lo hace también con todo lo que ya estaba instalado, y con
`E2E_REAL_INSTALL_ADOPT=GHCup` acaba con «Traer lo ya instalado» de los
programas cuyo nombre lo contiene (copia, unión en su sitio y comprobación de
que apunta a la carpeta de programas). Así salió otro fallo: «Ver
versión de R» era `R --version` y la acción corre en PowerShell, donde `r` es
el alias de `Invoke-History` («No se encuentra el historial»); ahora es
`R.exe --version`, y una prueba de Rust impide que una orden de PowerShell del
catálogo empiece por un alias que tape un programa.

---

[← Shells de administrador con gsudo](shells-de-administrador-con-gsudo.md) · [Requisitos que faltan →](requisitos-que-faltan.md)
