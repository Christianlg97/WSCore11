# `src-tauri/src/app/external_open.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/app/external_open.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Quién atiende el contrato (11-12). **Cliente** (`dispatch`, en `run` antes de la ventana): manda la petición a la WTerminal abierta y sale, o abre la ventana con ella; `--admin` sin elevar pide el UAC aquí. **Ventana** (`start_server`, `handle`): abre la pestaña con su entorno, carpeta, nombre y orden a la vista (la de `run_rule.rs`), otra ventana si se pide o lo dice `externalOpenTarget`, otra ventana elevada con UAC para `admin`, y las consolas traspasadas (`adopt`); evento `external-open` y la ventana al frente. **Arranque** (`apply_startup_request`).

**Lo que dice el propio archivo:**

> Quién atiende el contrato público (`app/open_contract.rs`, 11-12).
>
> - **Del lado del cliente** ([`dispatch`]): `wterminal open|run|edit|ping|
>   adopt|handoff-launch|integration`, antes de abrir ninguna ventana. Si hay
>   una WTerminal escuchando, le manda la petición por la tubería de control
>   y sale; si no, esta misma copia abre la ventana con la petición como
>   primera pestaña. `--admin` sin ser administrador pide el UAC aquí: la
>   copia elevada repite la petición.
> - **Del lado de la ventana** ([`start_server`], [`handle`]): la tubería de
>   control de esta copia. Abre la pestaña pedida, escribe en ella lo que
>   haya que ejecutar (a la vista, como las acciones de los paneles), le
>   pone su nombre y trae la ventana al frente. Avisa al frontend con el
>   evento `external-open`.
> - **La primera pestaña** de una ventana abierta con una petición
>   ([`apply_startup_request`]).

*Rust · 949 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `EXTERNAL_OPEN_EVENT` | constante | El evento con el que el frontend se entera de una pestaña abierta desde fuera: la pide entera (`adoptTab`) y la enseña. |
| `ExternalOpenEvent` | estructura | — |
| `start_server` | función | Abre la tubería de control de esta copia (una vez, en segundo plano). |
| `handle` | función | Lo que hace esta ventana con una petición. |
| `request_directory` | función | La carpeta de la petición: la pedida (la del archivo si es un archivo) o la del script o archivo que se abre. `None` si no hay o no existe. |
| `apply_in_window` | función | Abre la petición en esta ventana: una pestaña nueva o, en el arranque, la primera (`existing_tab`). Devuelve el id de la pestaña. |
| `adopt_at_startup` | función | La primera pestaña de una ventana abierta con `wterminal adopt --start`: la consola traspasada, sin la shell de siempre al lado. `false` si no se pudo adoptar (quien llama abre entonces la pestaña de siempre). |
| `apply_startup_request` | función | La primera pestaña de una ventana abierta con una petición: ya la creó `lib.rs` con la carpeta pedida; aquí se cambia al entorno pedido (si no estaba aún en el inventario rápido) y se escribe lo que haya que ejecutar. |
| `startup_environment` | función | El entorno de la primera pestaña, si se puede saber ya (inventario rápido): así no nace con otra shell que luego se cambia. |
| `Dispatch` | enumeración | Qué hace `run` después de leer la orden. |
| `send_to_running` | función | Manda una petición a la WTerminal abierta (la elevada si `elevated`). |
| `dispatch_in_turn` | función | Como [`dispatch`], pero si va a abrir la ventana espera su turno. Si otra estaba abriéndose, se vuelve a mirar: ya puede atender la petición en una pestaña suya. |

## Eventos

- `env-changed`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`associationEditor`, `externalControl`, `externalOpenTarget`

## Relaciones

**Usa:** [`src-tauri/src/app/panel_commands.rs`](panel_commands.rs.md), [`src-tauri/src/app/state.rs`](state.rs.md), [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/config/programs.rs`](../config/programs.rs.md), [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/windows_integration.rs`](../platform/windows_integration.rs.md), [`src-tauri/src/scripts/runners.rs`](../scripts/runners.rs.md), [`src-tauri/src/terminal/console_ui.rs`](../terminal/console_ui.rs.md), [`src-tauri/src/terminal/handoff.rs`](../terminal/handoff.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)

**Lo usan:** [`src-tauri/src/terminal/handoff.rs`](../terminal/handoff.rs.md)

## Lo que garantizan sus pruebas

3 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La carpeta es la pedida o la del archivo
- Cada respuesta lleva los datos de esta copia
- El script y la orden se escriben para la shell de la pestana

## Textos traducidos

Usa 1 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`verb.run`

</details>
