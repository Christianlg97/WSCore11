# `src-tauri/src/app/open_contract.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/app/open_contract.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): El contrato público, puro (11-12): `OpenRequest`, `AdoptRequest`, las líneas JSON de la tubería (`ControlRequest`, `ControlResponse` con `v`, `code`, `tabId`, `window`, `pid`, `elevated`, `contract`, `capabilities`), la línea de órdenes estable (`parse_cli`: `open`, `run`, `edit`, `ping`, `adopt`, `handoff-launch`, `integration`, `help`, `--open-path`), las URL `wterminal://` (que nunca ejecutan ni elevan), el citado por shell, las plantillas `{file}` y los alias de entorno (`resolve_shell`).

**Lo que dice el propio archivo:**

> El contrato público para pedir sesiones de WTerminal (11-12, Romen: «un
> contrato o API pública para que el sistema, o cualquier programa, pida
> sesiones de WTerminal»).
>
> Este módulo es puro y no toca el sistema: el modelo de una petición, la
> línea de órdenes estable (`wterminal open|run|edit|ping|adopt|…`), las URL
> `wterminal://` y las líneas JSON que viajan por la tubería de control.
> Quién las atiende está en `app/external_open.rs`; el transporte de Windows,
> en `platform/windows/control_pipe.rs`. La documentación lo explica entero
> en documentacion/sistema/integracion-con-windows/.
>
> Reglas que no se negocian:
> - una URL `wterminal://` nunca ejecuta nada ni eleva: solo abre una
>   pestaña (carpeta, entorno, título);
> - `admin` siempre pasa por el UAC de Windows: ninguna petición eleva sin
>   que el usuario lo acepte;
> - lo que se ejecuta se escribe en la pestaña, a la vista, como si lo
>   tecleara el usuario.

*Rust · 1652 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `CONTRACT_VERSION` | constante | Versión del contrato. Sube solo si algo deja de ser compatible; los campos nuevos se añaden sin subirla y los desconocidos se ignoran. |
| `MAX_REQUEST_BYTES` | constante | Lo más largo que se acepta en una línea de la tubería. |
| `CAPABILITIES` | constante | Lo que sabe hacer esta versión (lo devuelve `ping`). |
| `EXIT_OK` | constante | Códigos de salida de `wterminal open\|run\|edit\|ping\|adopt\|…`. |
| `EXIT_FAILED` | constante | — |
| `EXIT_USAGE` | constante | — |
| `EXIT_NO_INSTANCE` | constante | — |
| `EXIT_CANCELLED` | constante | — |
| `WindowTarget` | enumeración | Dónde se abre lo pedido. |
| `WindowTarget::parse` | función | — |
| `WindowTarget::as_str` | función | — |
| `WindowTarget::resolve` | función | `Auto` resuelto con la preferencia (`tab` o `window`). |
| `OpenRequest` | estructura | Una pestaña pedida desde fuera. Todos los campos son opcionales: sin ninguno se abre una pestaña con el entorno de fábrica. |
| `OpenRequest::runs_something` | función | Lo que se va a ejecutar en la pestaña, si algo. |
| `OpenRequest::resolve_paths` | función | Las rutas escritas en una terminal son de su carpeta, y la ventana que atiende la petición está en otra. |
| `OpenRequest::validate` | función | Las reglas de una petición bien formada. |
| `OpenRequest::to_cli_args` | función | La misma petición como argumentos de `wterminal`, para abrirla en otro proceso (ventana nueva o copia elevada). |
| `PipeEndpoint` | enumeración | Un extremo de la consola traspasada: una tubería con nombre que WTerminal abre, o un handle que el sistema ya duplicó dentro del proceso de WTerminal (`DuplicateHandle`). |
| `PipeEndpoint::parse` | función | — |
| `AdoptRequest` | estructura | El traspaso de una consola (handoff): las tuberías VT de una consola que ya existe, para que WTerminal la pinte en una pestaña. Es lo que recibe `ITerminalHandoff::EstablishPtyHandoff` en Windows Terminal. |
| `AdoptRequest::validate` | función | — |
| `ControlRequest` | enumeración | Lo que viaja por la tubería de control, una línea JSON por petición: `{"v":1,"action":"open",…}`. |
| `ControlRequest::action` | función | — |
| `ControlRequest::to_json_line` | función | — |
| `ControlRequest::parse_json_line` | función | — |
| `ControlResponse` | estructura | La respuesta, también una línea JSON. |
| `ControlResponse::success` | función | — |
| `ControlResponse::failure` | función | — |
| `ControlResponse::to_json_line` | función | — |
| `ControlResponse::parse_json_line` | función | — |
| `ControlResponse::exit_code` | función | El código de salida de la orden que la recibió. |
| `IntegrationCli` | enumeración | Lo que se puede pedir sobre la integración desde la línea de órdenes. |
| `Cli` | enumeración | Una orden de `wterminal` que no abre la ventana por sí misma (o que la abre con una petición). |
| `absolute_path` | función | Una ruta como se ve desde `base`, sin `.` ni `..`. |
| `parse_cli` | función | La orden de `wterminal`, si la línea lleva una (`None` es el arranque de siempre, con o sin los argumentos de prueba). |
| `parse_url` | función | `wterminal://open?cwd=…&shell=…&title=…&window=…`. Una URL puede venir de una página web: nunca ejecuta nada ni eleva, así que `command`, `run`, `edit` y `admin` se ignoran (y lo dice el log de quien la atiende). |
| `ignored_url_keys` | función | Los parámetros de una URL que se ignoran a propósito (para el log). |
| `QuoteStyle` | enumeración | Cómo se citan los argumentos para la shell de la pestaña. |
| `QuoteStyle::for_kind` | función | — |
| `QuoteStyle::quote` | función | — |
| `command_line` | función | Una orden ya partida, escrita para la shell de la pestaña. |
| `fill_template` | función | Una plantilla de Ajustes con `{file}` (la ruta, ya citada). Sin `{file}`, la ruta va al final. |
| `parse_run_overrides` | función | `scriptRunCommands`: una línea por extensión, `ext=plantilla` (`mysh=mysh {file}`). Lo que no se entiende se ignora. |
| `run_override_for` | función | La plantilla de `scriptRunCommands` para `file`, si la hay. |
| `resolve_shell` | función | El entorno que pide `wanted`: un id exacto del selector o un alias (`cmd`, `powershell`, `pwsh`, `bash`, `gitbash`, `wsl`, `wsl:<distro>`, `python`, `claude`…). Solo los disponibles. |
| `help_text` | función | El texto de `wterminal help`. |

## Relaciones

**Usa:** [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/platform/windows_integration.rs`](../platform/windows_integration.rs.md)

**Lo usan:** [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/platform/explorer_menus.rs`](../platform/explorer_menus.rs.md), [`src-tauri/src/platform/script_associations.rs`](../platform/script_associations.rs.md), [`src-tauri/src/platform/shell_probe/tests.rs`](../platform/shell_probe/tests.rs.md), [`src-tauri/src/platform/windows/control_pipe.rs`](../platform/windows/control_pipe.rs.md), [`src-tauri/src/terminal/handoff.rs`](../terminal/handoff.rs.md)

## Lo que garantizan sus pruebas

18 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El arranque de siempre no es una orden
- Open lee todas las opciones en las dos formas
- Lo que va tras los dos guiones es la orden partida
- Run y edit toman el archivo y los argumentos del script
- Una peticion mal formada se rechaza con su motivo
- Open path de los menus antiguos sigue valiendo
- La raiz de un disco llega entera
- Las rutas relativas son de la carpeta desde la que se escriben
- Una url abre pestanas pero nunca ejecuta ni eleva
- La peticion vuelve entera por la linea de ordenes
- Las lineas json de la tuberia van y vuelven
- La respuesta lleva el codigo de salida del contrato
- Los extremos del traspaso son tuberias o handles
- Las demas ordenes del contrato
- La ventana auto sigue a ajustes
- Cada shell recibe la orden citada a su manera
- Las plantillas de ajustes ponen la ruta citada
- Los alias de entorno llevan al del selector
