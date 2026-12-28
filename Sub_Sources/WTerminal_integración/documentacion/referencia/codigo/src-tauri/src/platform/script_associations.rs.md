# `src-tauri/src/platform/script_associations.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/script_associations.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Las extensiones en el Explorador: «Ejecutar en WTerminal», «Abrir con WTerminal», «Abrir con» (`RegisteredApplications` y `Capabilities`) y el doble clic en las que no son de otra aplicación. Salen de `scripts/runners.rs` y de `scriptRunCommands`; se encienden una a una o por grupos.

**Lo que dice el propio archivo:**

> Los archivos que ejecuta WTerminal en el Explorador de Windows: qué puede
> hacer con cada extensión y quién la abre con doble clic. Las extensiones
> salen de la tabla de lo que sabe ejecutar (`scripts/runners.rs`) y de las
> que añade el usuario en `scriptRunCommands`.
>
> Solo lo que Windows documenta para las aplicaciones, y solo en el registro
> del usuario:
>
> - **Ejecutar en WTerminal** (`WTerminal.Run`) y **Abrir con WTerminal**
>   (`WTerminal.Open`): verbos de `SystemFileAssociations\.<ext>`, que se
>   añaden al menú del archivo sin cambiar con qué se abre.
> - **«Abrir con»**: WTerminal se registra como aplicación
>   (`RegisteredApplications` y sus `Capabilities`) con un tipo de archivo
>   propio por extensión (`WTerminal.Script.<ext>`). Windows la enseña detrás
>   de la aplicación que abre ahora ese archivo, o la primera si no hay
>   ninguna. Con dos o más aplicaciones y sin una elección del usuario,
>   Windows pregunta con cuál abrirlo y se queda con la respuesta.
> - **Doble clic**: si la extensión no es de ninguna aplicación, la abre
>   WTerminal (el tipo propio pasa a ser el de la extensión); si ya es de
>   otra, decide el usuario en esa pregunta. El tipo de archivo de otra
>   aplicación y la elección del usuario (`UserChoice`) no se tocan nunca.
>   Tampoco se escribe en `OpenWithProgids`: en una extensión con dueño, el
>   Explorador deja de enseñar su icono y su tipo.
> - **`.bat` y `.cmd`** los abre siempre Windows: proponer otra aplicación
>   haría que preguntase también a los programas que lanzan uno. Su consola
>   llega a WTerminal si es la terminal predeterminada (`default_terminal`):
>   su doble clic es ese mismo interruptor.
>
> De fábrica se ofrecen las que se pueden ejecutar en el equipo o cuyo
> programa instala WTerminal; las demás esperan a que aparezca el suyo
> (`Pending`).

*Rust · 1634 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `OPENED_BY_WINDOWS` | constante | Las que abre siempre Windows en una consola. |
| `NEVER` | constante | Lo que no es de nadie más que de Windows: ni se asocia ni se propone, aunque el usuario le ponga una orden. |
| `CUSTOM_GROUP` | constante | El grupo de las extensiones que añade el usuario. |
| `VERB_RUN` | constante | Los verbos que registra WTerminal en los scripts. |
| `VERB_OPEN` | constante | — |
| `APP_NAME` | constante | El nombre con el que WTerminal se registra en Windows: el de «Abrir con» y el de Configuración › Aplicaciones predeterminadas. |
| `CAPABILITIES` | constante | Lo que dice WTerminal de sí misma a Windows. |
| `REGISTERED_APPS` | constante | — |
| `Switches` | estructura | Lo que tiene encendido una extensión. |
| `after_update` | función | Lo que queda encendido en una extensión al aplicar lo de fábrica a quien tenía la versión `applied` (0, la primera vez). |
| `default_switchable` | función | Si el doble clic de una extensión se propone en ella; el de las demás es el de la terminal predeterminada. |
| `Opener` | enumeración | Quién abre una extensión con doble clic. |
| `ScriptAssociation` | estructura | Una extensión y lo que tiene puesto. |
| `verb_key` | función | La clave del verbo de una extensión en `SystemFileAssociations`. |
| `verb_command` | función | La orden de cada verbo del menú, con el contrato público. |
| `open_command` | función | La orden del tipo de archivo propio: como la de Windows para un `.bat`, los argumentos con los que otro programa abra el script le llegan (`%*`). |
| `own_prog_id` | función | El tipo de archivo (ProgID) propio de una extensión. |
| `classify_opener` | función | Quién abre una extensión, por el tipo de archivo y la orden que da Windows. |
| `file_verb_applies_to` | función | El `AppliesTo` del «Abrir con WTerminal» de cualquier archivo: todos menos los programas, los accesos directos y demás de [`NEVER`], y las extensiones que tienen su propia entrada. |
| `custom_extensions` | función | Las extensiones que añade el usuario en `scriptRunCommands` y no están en la tabla. |
| `group_ids` | función | Los grupos de extensiones: los de la tabla y el del usuario. |
| `parse_association_item` | función | Las extensiones y el verbo de `assoc.<ext>.<run\|open\|default>` o de `assoc-group.<grupo>.<run\|open\|default>`; `None` si no es ninguno. `custom`, las extensiones que añade el usuario. |
| `current` | función | — |
| `user_choice_key` | función | La elección que hizo el usuario en Windows para una extensión. |
| `user_choice` | función | — |
| `notify_association_change` | función | Que el Explorador vuelva a leer las asociaciones. |
| `icon_file` | función | El archivo de un icono (`"C:\x\a.exe",1` o `%SystemRoot%\System32\shell32.dll,-153`). |
| `of_this_copy` | función | Las de este ejecutable. |
| `owner` | función | El tipo de archivo con el que otra aplicación abre ya una extensión: el que eligió el usuario o el registrado. Un tipo que no está registrado no cuenta, como para Windows. |
| `icon` | función | El icono del tipo de archivo propio: el que tiene ahora esa extensión, si se puede dibujar; el de PowerShell en los `.ps1` de un Windows sin PowerShell ISE, y si no, el de los scripts de Windows. |
| `proposed` | función | Si WTerminal abre una extensión con doble clic cuando no es de otra aplicación. |
| `switches` | función | Lo que tiene encendido una extensión. |
| `apply` | función | Deja una extensión con lo que se pide encendido y lo demás quitado. Devuelve si cambió algo. |
| `set` | función | Enciende o apaga una sola cosa (`run`, `open` o `default`) en varias extensiones. |
| `pending` | función | — |
| `apply_defaults` | función | Lo de fábrica de toda la tabla para quien tenía la versión `applied` (0, la primera vez) con `had` encendido. `offered` dice si una extensión se ofrece ya; las que no, esperan. |
| `offer_ready` | función | Ofrece las que esperaban a su programa y ya lo tienen. Devuelve cuántas. |
| `registered` | función | Las extensiones que tienen algo de WTerminal en el registro, estén o no en la tabla de esta versión. |
| `refresh_file_verb` | función | Las extensiones con su propia entrada quedan fuera del «Abrir con WTerminal» de cualquier archivo. |
| `refresh` | función | Pone al día lo que escribió esta copia y se queda con lo de las que ya no existen: el ejecutable, el idioma, y el tipo de las extensiones que ganaron o perdieron su aplicación. Devuelve cuántas cambiaron. |
| `remove` | función | Desinstalación: fuera lo de esta copia y lo de las que ya no existen. Lo de otra que sigue existiendo se queda. |
| `opener` | función | Quién abre una extensión con doble clic, y su nombre si es otra aplicación. |
| `offered` | función | Si una extensión se ofrece de fábrica: su programa está en el equipo o lo instala WTerminal. |
| `association` | función | Una extensión, como está ahora; `terminal`, la predeterminada de Windows. |
| `associations` | función | Todas las extensiones, como están ahora: las de la tabla y las del usuario. Windows tarda en contestar por cada una, así que se le pregunta por varias a la vez. |
| `set_association_item` | función | Una asociación, o las de un grupo, desde Ajustes o la línea de órdenes; `None` si `item` no es ninguna. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`scriptRunCommands`

## Relaciones

**Usa:** [`src-tauri/src/app/open_contract.rs`](../app/open_contract.rs.md), [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/packages/actions.rs`](../packages/actions.rs.md), [`src-tauri/src/platform/default_terminal.rs`](default_terminal.rs.md), [`src-tauri/src/platform/mod.rs`](mod.rs.md), [`src-tauri/src/platform/registry_hive.rs`](registry_hive.rs.md), [`src-tauri/src/scripts/runners.rs`](../scripts/runners.rs.md)

**Lo usan:** [`src-tauri/src/platform/shell_probe/explorer.rs`](shell_probe/explorer.rs.md), [`src-tauri/src/platform/shell_probe/keys.rs`](shell_probe/keys.rs.md), [`src-tauri/src/platform/shell_probe/tests.rs`](shell_probe/tests.rs.md), [`src-tauri/src/platform/windows_shell_extras.rs`](windows_shell_extras.rs.md), [`src-tauri/src/platform/windows_shell_legacy.rs`](windows_shell_legacy.rs.md), [`src-tauri/src/scripts/types.rs`](../scripts/types.rs.md)

## Lo que garantizan sus pruebas

19 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Las que esperan a su programa estan en la documentacion
- Cada verbo tiene su clave y su orden del contrato
- La primera vez todas se ofrecen y los scripts se proponen
- Al actualizar solo se enciende lo que llego despues
- Quien abre una extension se lee de lo que dice windows
- La entrada general se aparta de las extensiones con la suya
- Los elementos de asociacion se leen y se validan
- Wterminal se registra como aplicacion para abrir scripts
- El doble clic se propone sin tocar el programa que ya lo abre
- Encender y apagar deja el registro como estaba
- Una extension sin programa espera a que aparezca
- Una extension del usuario se asocia como las demas
- El doble clic de un bat es la terminal predeterminada
- Un bat lo abre siempre windows
- El icono del tipo propio siempre se puede dibujar
- Lo de una copia que ya no existe pasa a esta
- Los menus siguen al idioma y lo de otra copia viva no se toca
- El tipo de una extension es de la aplicacion que llegue despues
- Al desinstalar una copia se queda lo de la otra que existe

## Textos traducidos

Usa 4 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`integration.fileType` · `integration.searchDescription` · `integration.verbOpen` · `integration.verbRun`

</details>
