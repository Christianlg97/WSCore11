# WTerminal · Flujo: abrir una pestaña desde fuera

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Abrir desde fuera

> Cuando el Explorador («Abrir con WTerminal»), un script, otro programa o
> Windows piden una pestaña: `wterminal open --cwd C:\proyecto --shell pwsh`.

## Lo que ve el usuario

1. Clic derecho en una carpeta › «Abrir con WTerminal» (o `wterminal open …` en
   cualquier consola, o `Open-WTerminal` desde PowerShell).
2. Si ya tiene WTerminal abierto, aparece **una pestaña nueva en esa ventana**,
   en esa carpeta y con esa shell, y la ventana pasa al frente.
3. Si no, se abre WTerminal con esa pestaña como primera.

## La cadena, paso a paso

| # | Dónde | Qué pasa |
|---|---|---|
| 1 | [`lib.rs`](../referencia/codigo/src-tauri/src/lib.rs.md) › `run` | Antes de abrir ninguna ventana mira los argumentos: `open`, `run`, `edit`, `ping`, `adopt`, `handoff-launch`, `integration`, `help`, `--open-path` o una URL `wterminal://`. |
| 2 | [`open_contract.rs`](../referencia/codigo/src-tauri/src/app/open_contract.rs.md) › `parse_cli` (o `parse_url`) | Convierte los argumentos en una petición (`OpenRequest`): carpeta, shell, título, orden, administrador, ventana. Valida todo (`check_text`: una sola línea, como mucho 8000 caracteres; solo una de `--command`, `--`, `--run` y `--edit`). Una URL **nunca ejecuta ni eleva**: `command`, `run`, `edit` y `admin` se ignoran. |
| 3 | [`external_open.rs`](../referencia/codigo/src-tauri/src/app/external_open.rs.md) › `dispatch_in_turn` → `dispatch` → `open_from_cli` | Con `--admin` y sin serlo, relanza elevado con el **UAC de Windows** (`launch_elevated`; código 4 si se cancela). Si no, intenta entregarlo a una ventana abierta. |
| 4 | `external_open.rs` › `send_to_running` | Busca la ventana por su **tubería de control** ([`control_pipe.rs`](../referencia/codigo/src-tauri/src/platform/windows/control_pipe.rs.md) › `request`): `\\.\pipe\WTerminal.<SID del usuario>.<sesión>` (con `.admin` si es la elevada). Comprueba que al otro lado está de verdad un WTerminal del mismo usuario (`verify_server`) antes de mandar nada. |
| 5 | Ventana abierta: `external_open.rs` › `handle` → `open` | Recibe la petición (una línea JSON, con tope de tamaño), decide la ventana (`externalOpenTarget`, de fábrica «la abierta») y la aplica con `apply_in_window`: busca el entorno (`environment_for`; espera al inventario completo hasta 45 s si es WSL, un lenguaje o una IA aún no detectados), crea la pestaña en la carpeta (`request_directory`) y, si hay orden, la cita para esa shell (`command_for`) y la escribe **a la vista** cuando aparece el prompt. |
| 6 | Vuelta | Contesta con el id de la pestaña; el proceso `wterminal open` lo escribe (o un JSON con `--json`) y sale con **0**. |
| 7 | Sin ventana abierta | `apply_startup_request`: este mismo proceso abre WTerminal y la petición es su primera pestaña (`startup_environment`). Si otra copia está abriendo la suya en ese momento, espera a que se vea (`startup.rs` › `take_turn`) y la petición entra en ella: varias peticiones a la vez dan una sola ventana. |

## Diagrama

[Diagrama: integración con Windows, pestañas desde fuera](../arquitectura/diagramas/integracion-con-windows-pestanas-desde-fuera.md).

## Códigos de salida

| Código | Significado |
|---|---|
| 0 | Hecho |
| 1 | Falló (el motivo va a la salida de error) |
| 2 | Uso incorrecto o petición mal formada |
| 3 | No hay ninguna WTerminal escuchando (`ping`, `adopt`) |
| 4 | Se canceló el UAC |

## Qué lo prueba

- Rust: las de `open_contract.rs` (cada opción, límites, URL que no ejecuta), `external_open.rs` (citar la orden para cmd, PowerShell y POSIX; `mysh`) y `control_pipe.rs` (nombre y permisos de la tubería).
- E2E: el escenario de apertura externa (`E2E_EXTERNAL_OPEN_ONLY`): `wterminal open` contra la ventana abierta, con orden, título y carpeta; tres ventanas y tres peticiones en el mismo instante.

## Para profundizar

- [Integración con Windows](../sistema/integracion-con-windows/README.md): la línea de órdenes, la tubería, la elevación y el traspaso de consolas.
