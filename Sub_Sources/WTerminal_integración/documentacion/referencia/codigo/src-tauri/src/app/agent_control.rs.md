# `src-tauri/src/app/agent_control.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/app/agent_control.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): `wterminal --ctl <orden>` (14-11): las IA que lanza WTerminal lo manejan. **`open`:** al lanzar la primera IA, una tubería (en Linux, un socket) que solo puede abrir el propio usuario, con una llave aleatoria por arranque; ningún puerto de red. **`spawn_env`:** solo con `agentControl`, `WTERMINAL_CTL`, `WTERMINAL_CTL_TOKEN` y `WTERMINAL_TAB_ID` para los procesos de las IA (pestañas `ai:*` en `tabs.rs`, preguntas del chat en `agent_chat.rs`). **`classify`:** orden interna, búsqueda (`acciones`, contestada con `packages::commands::search_actions`) o acción (`accion <id>`); `:set` que cambia y las acciones piden permiso; `BLOCKED_SETTINGS` nunca. Lo demás lo hace el frontend (evento `agent-control`, respuesta con `agent_control_reply`). **`run_cli`:** el lado de la IA, atendido en `run` antes de abrir ventana.

**Lo que dice el propio archivo:**

> `wterminal --ctl <orden>`: las IA que lanza WTerminal lo manejan (14-11,
> Romen: «que le mande esa ayuda y permita que gestione la terminal lo
> máximo posible»).
>
> - **Quién puede:** solo los procesos que WTerminal lanza para una IA (sus
>   pestañas y las preguntas del chat) reciben `WTERMINAL_CTL` (la tubería, o
>   el socket en Linux) y `WTERMINAL_CTL_TOKEN` (una llave aleatoria de cada
>   arranque). Solo el propio usuario puede abrirla, no hay ningún puerto de
>   red, y se abre al lanzar la primera IA. Sin la llave, nada se atiende. Con
>   `agentControl` apagado, ni se publica ni se atiende.
> - **Qué pueden pedir** ([`classify`]): una orden interna (`:panes 2`,
>   `:shell pwsh`, `:theme …`), buscar en el catálogo (`acciones <texto>`) o
>   lanzar una acción de Entorno y dependencias (`accion <id>`).
> - **Qué pide permiso:** las acciones (instalar, actualizar, desinstalar) y
>   `:set`: el usuario lo ve en un aviso con «Permitir», «Permitir en esta
>   sesión» y «Denegar».
> - **Qué nunca:** cambiar los permisos del chat, la guía, este mismo control
>   ni la seguridad ([`BLOCKED_SETTINGS`]).
> - **Dónde:** el frontend escribe la orden en una pestaña de shell con el
>   prompt vacío, como si la tecleara el usuario (`submitLine`), así que se ve
>   lo que hizo; nunca en la pestaña de la propia IA.

*Rust · 500 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `agent_control_reply` | `id: u64, ok: bool, text: String` | `agentControlReply` | [`src/App.svelte`](../../../src/App.svelte.md) | `agentControl:reply`: lo que contestó el frontend (hecho, o el motivo). |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `CTL_ARG` | constante | El argumento de la orden (`wterminal --ctl :panes 2`). |
| `ENV_ADDR` | constante | Variables que reciben los procesos de las IA. |
| `ENV_TOKEN` | constante | — |
| `ENV_TAB` | constante | La pestaña de la propia IA: ahí nunca se escribe. |
| `BLOCKED_SETTINGS` | constante | Ajustes que una IA nunca puede cambiar con `--ctl :set`: los permisos del chat, la guía, este control y la seguridad. |
| `Request` | enumeración | Lo que pide la IA. |
| `classify` | función | Qué es lo pedido, o por qué se rechaza. Pura: se prueba sin servidor. |
| `start` | función | La ventana que hará lo que pidan. No abre nada: eso, con la primera IA. |
| `spawn_env` | función | Las variables para un proceso de IA que lanza WTerminal (`tab`: su pestaña, si tiene). Abre el control la primera vez. Vacío si está apagado o no se pudo abrir. |
| `run_cli` | función | `wterminal --ctl <orden…>`: la manda al WTerminal que lanzó a esta IA y escribe la respuesta. Devuelve el código de salida. |

## Eventos

- `agent-control`

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`agentControl`

## Relaciones

**Usa:** [`src-tauri/src/app/state.rs`](state.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md), [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/packages/commands.rs`](../packages/commands.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md)

**Lo usan:** [`src-tauri/src/environments/agent_chat.rs`](../environments/agent_chat.rs.md), [`src-tauri/src/environments/agent_guide.rs`](../environments/agent_guide.rs.md), [`src-tauri/src/terminal/tabs.rs`](../terminal/tabs.rs.md)

## Lo que garantizan sus pruebas

3 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Cada orden se clasifica y lo peligroso pide permiso o se niega
- Una orden va y vuelve sin abrir ningun puerto
- La llave se compara entera
