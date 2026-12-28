# `src-tauri/src/packages/actions.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/packages/actions.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Construye el catálogo de acciones por plataforma, familia, gestor y comando.

**Lo que dice el propio archivo:**

> Catálogo de acciones de "entorno y dependencias adicionales".
>
> Port de `electron/main/installActions.js`.
>
> Cada acción se limita a escribir un comando en la terminal activa: el
> usuario ve exactamente qué se va a ejecutar y mantiene el control total
> (puede cancelar con Ctrl+C, como cualquier otro comando). No se ejecuta
> nada oculto ni con permisos elevados por detrás.
>
> Dos campos deciden cuándo se ve cada acción en el panel (ver
> `filter_available_actions` en `commands_panels.rs`):
>   - `check_cmd` -> se OCULTA si ese comando ya está instalado ("Instalar X"
>     no tiene sentido cuando X ya está);
>   - `requires_cmd` -> las acciones de ciclo de vida se muestran solo si
>     ese comando está instalado (actualizar, verificar o usar algo que
>     todavía no existe en el sistema). Las instalaciones base permanecen
>     visibles para poder preparar el runtime que les falta.
>
> Así, para cada herramienta se ofrece "Instalar" antes y
> "Actualizar"/"Ver" después, nunca las dos cosas a la vez.
>
> El catálogo se escribe en español y se traduce al generarlo: `t` resuelve
> las etiquetas que salen de un patrón ("Instalar X (winget)", "Actualizar a
> la última versión"...), que son la mayoría. Los ids, los comandos y el
> orden no dependen del idioma, que es lo que el resto del sistema usa para
> identificar una acción.

*Rust · 11304 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `DetectionStatus` | enumeración | Estado de una sonda que no pudo concluir. Se serializa para que el panel pueda dejar la acción visible, pero deshabilitada, sin presentarla como una instalación pendiente. |
| `GROUP_ORDER` | estática | Orden en el que se pintan los apartados del panel. Es fijo a propósito: depende solo de qué apartados existen en este sistema, no del orden en que se hayan ido añadiendo acciones al catálogo. Lo que no esté aquí va al final, alfabéticamente. |
| `InstallAction` | estructura | Una acción del panel. `shell` es la shell que el comando necesita para funcionar (`powershell` o ninguna en particular); quien la ejecuta se encarga de adaptarla a la shell de la pestaña. |
| `windows_command_needs_admin` | función | Órdenes de Windows que solo funcionan como administrador. Se deduce del comando, no se marca a mano, para que ninguna acción nueva se quede fuera (21-11: «Instalar cliente SSH» fallaba sin decir por qué). |
| `english_phrase` | función | La frase entera o, si lleva una de las coletillas que se añaden a otras («… · seguridad de GitHub Actions (winget)», «… Necesita Node.js y npm»: empiezan por un espacio), por partes. |
| `InstallAction::new` | función | — |
| `InstallAction::translated` | función | Traducción de una acción concreta del panel. Port de `translateAction` de `electron/main/i18n.js`; vive aquí, y no en `i18n`, porque el catálogo de traducciones no tiene por qué conocer el tipo de una acción: la dependencia va en un único sentido. |
| `InstallContext` | estructura | Contexto del sistema que necesita el catálogo para no ofrecer nada imposible. Lo calcula quien atiende `install_list` e `install_run`, igual en los dos, para que la acción que se ejecuta sea exactamente la que se mostró. |
| `installer_of` | función | Con qué se instala un programa que falta: el nombre de la herramienta y el id de su acción. Sale del catálogo, así que cada herramienta nueva se ofrece sola cuando su orden no se encuentra. |
| `WINGET_UPGRADE_ALL` | constante | «Actualizar todo con winget». WinGet no se eleva solo cuando un MSIX pide administrador: ChatGPT (`OpenAI.ChatGPT`) fallaba con 0x80073D28 («hacen falta privilegios de administrador») y la acción acababa en error (07-12). La pasada normal sigue sin elevar, para que lo instalado para el usuario se quede del usuario. Su salida se lee línea a línea (WinGet la escribe sin barras de progreso y en la página de códigos de la consola, la misma con que la lee PowerShell): cada paquete se anuncia con su `[Id]` y los que fallan por administrador (0x80073D28 de MSIX, 1925 de MSI) se reintentan elevados, solo ellos y por su Id, con gsudo, el sudo de Windows en línea o, si no hay ninguno, una ventana de administrador cuya salida se copia aquí. `upgrade --all` solo dice «terminó con fallos» (0x8A15002C), así que, tras el reintento, lo reintentado vale por lo que responde WinGet elevado, y del resto se mira si sigue con una actualización pendiente (`winget list --id … --upgrade-available`): si no, ✔. Lo reintentado no se mira en la lista: un MSIX abierto (ChatGPT) queda preparado y WinGet responde «Reinicie la aplicación para completar la actualización»; hasta reiniciarlo, la lista lo sigue dando por pendiente y la acción acababa en ✘ aunque se había actualizado (07-12, en el equipo de Romen). La tabla del principio también se lee: lo que WinGet lista pero no llega a intentar (QuickLook, cuya versión nueva «no se aplica a su sistema o requisitos») acababa en «completado» sin una palabra; ahora se nombra, con la orden que dice por qué (08-12). Y desde el 11-12 (prueba real en la VM, 18 pendientes): el veredicto se da siempre que algo no acabe limpio, no solo tras reintentar elevado (si nada pedía administrador acababa en ✘ sin una palabra); dice qué sigue pendiente, por qué y dónde está el registro de su instalador; lo que espera a reiniciarse («Reinicie la aplicación», PowerShell 7 en uso) cuenta como hecho; y un MSI para el usuario que falla porque su carpeta se creó elevada (1603 con 1304, 1310, 1926… en su registro: MongoDB Shell) se reintenta elevado como los MSIX. El comentario del principio es lo que enseña la cabecera. |
| `linux_tool_executables` | función | Ejecutables que una distro WSL debe sondear para poder reutilizar este catálogo. WSL no debe tener una lista paralela de lenguajes y herramientas: cuando Linux incorpora una entrada, Windows la ve automáticamente dentro de la distro Linux. `paru` y `yay` no son herramientas del catálogo de usuario; se incluyen aparte porque habilitan los paquetes AUR. |
| `UPGRADE_EVERYTHING_ID` | constante | Id de «Actualizar todo (todos los orígenes)». |
| `get_install_actions` | función | — |
| `windows_shells` | función | Los programas del apartado «Shells» en Windows, sin los que solo elevan. |

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/environments/ai.rs`](../environments/ai.rs.md), [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md), [`src-tauri/src/packages/commands.rs`](commands.rs.md), [`src-tauri/src/packages/system_profile.rs`](system_profile.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/terminal/shell_assist.rs`](../terminal/shell_assist.rs.md)

**Lo usan:** [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/config/programs.rs`](../config/programs.rs.md), [`src-tauri/src/config/store_adopt.rs`](../config/store_adopt.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md), [`src-tauri/src/packages/command_not_found.rs`](command_not_found.rs.md), [`src-tauri/src/packages/commands.rs`](commands.rs.md), [`src-tauri/src/platform/first_run.rs`](../platform/first_run.rs.md), [`src-tauri/src/platform/handoff_banner.rs`](../platform/handoff_banner.rs.md), [`src-tauri/src/platform/script_associations.rs`](../platform/script_associations.rs.md)

## Lo que garantizan sus pruebas

161 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Cargo reintenta con un rust mas nuevo
- Una instalacion fallida explica lo que dijo windows installer
- Virtualbox se instala en su carpeta y los demas reintentan sin la propia
- Los permisos se adaptan a root doas y run0
- Un gestor que no se penso para el catalogo sirve por su fila
- Con la raiz de solo lectura y homebrew las herramientas van a brew
- En nixos no se ofrece el apt de respaldo
- Actualizar y desinstalar con chocolatey piden su paquete y no cualquier copia
- Ninguna orden de powershell empieza por un alias que tape un programa
- Cada herramienta de windows ofrece su ciclo de vida completo
- Inteligencia artificial reune clis y modelos locales con requisitos
- En linux claude code y las clis llegan por npm y ollama por la distribucion
- Ahk2exe se instala aparte con el script oficial de autohotkey
- Autohotkey ofrece instalador y deteccion fuera del path
- Windows reincorpora lenguajes con fuente nativa o toolchain real
- Las versiones de virtualizacion son comandos y no sondas internas
- Las versiones de windows no pueden cerrar la powershell interactiva
- Instalar y actualizar nunca se ofrecen a la vez para la misma herramienta
- Una aplicacion de escritorio no se detecta y pregunta a winget por su version
- Actualizar con winget adopta instalaciones ajenas y no falla si esta al dia
- Desinstalar winget desde admin reenvia paquetes de usuario a shell no elevada
- Instalar con winget descarga en la carpeta propia y restaura temp
- Instalar con winget acepta contratos y fija el origen
- Ruby deja el devkit listo al instalarse
- Composer se instala en las tres plataformas antes que los frameworks de php
- Sin virtualizacion no se piden caracteristicas que windows desharia
- Las ordenes de virtualizacion son powershell valido
- La comprobacion de virtualizacion ve la de este equipo
- Composer y el devkit de ruby son powershell valido
- Php usa la rama estable cuyo manifiesto apunta al archivo vigente
- Los editores de codigo se muestran en un subgrupo comun
- Linux incluye code oss como visor de codigo
- Linux expone la compatibilidad windows por programa y descripcion
- Arch no intenta instalar bottles con un paquete que no existe
- Bottles con flatpak no repite la instalacion del gestor
- Descargar crossover no se presenta como instalacion completada
- Vkd3d sondea el compilador que instala el paquete
- Los programas y acciones de compatibilidad se traducen
- La compatibilidad windows de linux no se mezcla con windows nativo
- La virtualizacion nativa de windows no se presenta como compatibilidad
- Cada editor conserva su nombre dentro del submenu
- Las cuatro acciones de una herramienta comparten plegable
- Windows ofrece virtualizacion nativa y no confunde wsl con linux
- Las sondas de programas movibles miran tambien su carpeta registrada
- Las carpetas registradas se leen sin errores en windows powershell
- Todas las sondas de powershell del catalogo van en el proceso unico
- Las sondas de virtualizacion no dependen de un exe en path
- Las sondas de caracteristicas windows convierten false en fallo
- Las caracteristicas windows se detectan sin elevar
- Las caracteristicas windows se elevan y dan un error claro si no existen
- Instalar con winget usa la carpeta de programas solo si existe la variable
- Kotlin se instala de jetbrains con su suma y no de chocolatey
- Chocolatey tambien respeta la carpeta de programas
- Desinstalar ssh solo se ofrece con la capacidad de windows
- Php de winget queda con php ini y las extensiones que pide composer
- Instalar con winget tiene sintaxis powershell valida en todo el catalogo
- Instalar con winget va a la carpeta de programas con un winget simulado
- Actualizar todo reintenta elevado solo lo que pide administrador
- Antes de actualizar el desinstalador queda en silencio
- Los comandos de virtualizacion y sus scripts elevados tienen sintaxis powershell valida
- Desinstalar con winget no abre el asistente del programa
- La accion de chocolatey no rompe cmd con comillas internas
- Chocolatey sondea el paquete y no solo un shim del path
- Docker de windows cae bajo el mismo plegable que su instalador
- Cada sistema solo ofrece su forma de arrancar docker
- Windows incluye nsudo lenguajes y kubernetes en el catalogo
- Windows no depende de ids retirados de winget para herramientas alternativas
- Postgres usa id versionado y fallback sin busqueda ambigua
- Las gemas se instalan sin documentacion y la sonda sigue viendo el paquete
- Racket usa el instalador oficial si el manifiesto de winget falla
- El instalador oficial de racket es powershell valido
- Erlang usa el identificador otp publicado por winget
- El script de adb no lleva comillas dobles porque cmd lo envuelve con ellas
- Sin wsl solo se ofrece activar la plataforma
- Una distro ya instalada no vuelve a ofrecerse en el catalogo en linea
- Dentro de una distro solo se ofrece lo que la sonda no encontro
- Wsl reutiliza el catalogo linux y ofrece ciclo de vida
- Wsl arch sin ayudante ofrece bootstrap aur y no finge instalarlo
- Wsl arch con paru habilita paquetes aur y sus acciones
- Los scripts de wsl llegan intactos a bash
- Ble sh se instala en cada distro con lo que le falte y la suma fijada
- Lo previo de ble sh no lleva comillas ni parentesis ni tildes
- Lo previo de ble sh se detiene si no puede instalar
- El script de ble sh no lleva comillas y cabe en una linea
- Los plugins de zsh solo se ofrecen en las distros con zsh
- Una distro que no respondio a la sonda no genera instalaciones inventadas
- Apt refresca indices antes de instalar y solo sigue si fue bien
- Un gestor desconocido dentro de wsl no genera ningun comando
- El nombre de una distro con comillas no rompe el comando de powershell
- Safe id deja un identificador legible sin guiones sueltos
- En arch con asistente del aur powershell se instala desde ahi
- Donde microsoft publica repositorio esa es la via recomendada
- La url del repositorio sale de os release y no lleva la distro escrita
- Con repositorio de microsoft powershell se mantiene con el gestor del sistema
- Con snap powershell sigue ofreciendose como alternativa
- En arch no hay repositorio de microsoft y se sigue cayendo a snapd
- En arch sin asistente se ofrece tambien instalar paru
- Arch sin aur no genera paquetes oficiales inexistentes
- Arch con paru instala los cuatro componentes desde el aur
- Un asistente del aur fuera de arch se ignora
- Desinstalar bash no lleva respuesta automatica porque medio sistema depende de el
- Cada distribucion recibe el nombre de paquete que usa su gestor
- Arch usa los nombres reales de los paquetes
- Ubuntu solo ofrece paquetes que apt puede instalar
- Instalar docker no intenta arrancar el servicio
- Un gestor de paquetes desconocido cae en apt
- Wine en debian habilita los 32 bits antes de instalarse
- Winetricks solo se ofrece cuando wine ya esta
- Sh no ofrece instalarse porque no es un paquete
- En macos el ciclo de vida pasa entero por homebrew
- Los visores de macos conservan el prefijo cask del paquete
- Los gestores de archivos graficos solo aparecen en linux
- Los apartados salen en el orden declarado y no en el que se escribieron
- Dentro de un apartado se respeta el orden en que lo escribio el catalogo
- El catalogo de ecosistemas cubre las familias principales
- Python no ofrece frameworks sin declarar la capacidad de pip
- Ninguna orden del catalogo de windows usa comillas simples en cmd
- Lean se instala con una version y se quita con todas
- Ver la version de standard ml no deja el repl abierto
- Lo que ejecuta archivos y esta en winget se puede instalar
- Go install nombra el ejecutable sin el sufijo de version
- Swift deja mimalloc sin redireccion al instalar
- Cabal trae el indice de hackage antes de instalar
- La carpeta de cabal al path es powershell valido
- Hls en windows viene ya compilado de ghcup
- La sonda de hls es powershell valido
- Las herramientas de dotnet van sin pines con el sdk 10
- Mix instala sin preguntar y su sonda ignora las opciones
- El sdk de dotnet no se da por instalado con solo los runtimes
- La sonda del sdk de dotnet es powershell valido
- Diesel en windows no pide las bibliotecas de mysql ni postgres
- Los frameworks declaran su sonda y ciclo de vida
- Los frameworks conservan un hijo estable dentro de su ecosistema
- Todas las acciones de frameworks conservan su categoria padre
- Pip usa el paquete de la distribucion y no un nombre generico
- Cada programa que se ofrece tiene su accion en el catalogo
- Elixir comprueba public key antes de ofrecer herramientas hex
- Windows y linux mantienen la misma matriz de frameworks
- Windows y linux comparten las utilidades de desarrollo portables
- Windows mantiene un catalogo amplio sin reducirse a lenguajes basicos
- Auditoria lo que se pone se puede quitar
- Una accion sin apartado lo deduce de cualquier tramo de su id
- Una accion con apartado propio conserva el suyo dentro de un plegable
- Ninguna accion repite identificador en la misma plataforma
- Toda accion llega con id etiqueta comando y apartado
- Los ids a los que apunta la sugerencia de comando no encontrado siguen existiendo
- Actualizar los repositorios clonados nunca reescribe historia
- El catalogo se traduce al generarlo sin cambiar ids ni comandos
- En ingles ninguna accion se queda con palabras en espanol
- Ninguna etiqueta traducida deja un parametro sin resolver
- La traduccion por id alcanza a las acciones escritas a mano
- Cada ayuda es la suya y esta traducida
- Las cabeceras plegables de wsl no se quedan en espanol
- Las etiquetas y ayudas dinamicas del panel se traducen
- Una etiqueta sin traducir se queda en espanol en vez de en su clave
- Traducir no toca el id ni el comando ni las condiciones
- Una etiqueta traducida con huecos sin datos se descarta a favor de la generada
- Reconocer un hueco no confunde una llave suelta de powershell
- Pyreadline3 solo en windows y sin tocar python 3 13 o posterior
- Cada componente del catalogo explica para que sirve
- Las descripciones no hablan del instalador

## Textos traducidos

Usa 27 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`action.install` · `action.installShort` · `action.pkg-adb-update.label` · `action.pkg-adb.label` · `action.pkg-docker.label` · `action.pkg-pwsh.label` · `action.pkg-pwsh.shortLabel` · `action.pkg-ssh.label` · `action.pkg-wine.label` · `action.uninstall` · `action.uninstallShort` · `action.update` · `action.updateShort` · `action.version` · `action.versionShort` · `action.wslDistroInstall` · `action.wslDistroInstall.hint` · `action.wslDistroUnregister` · `action.wslDistroUnregister.hint` · `action.wslDistroUnregisterShort` · `action.wslDistroUpdate` · `action.wslDistroUpdateShort` · `action.wslInsideInstall` · `action.wslInsideInstall.hint` · `action.wslInsideInstall.shellHint` · `action.wslInsideInstallShort` · `tool.nodeNpm`

</details>
