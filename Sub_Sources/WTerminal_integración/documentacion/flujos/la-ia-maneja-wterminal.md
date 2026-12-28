# WTerminal · Flujo: una IA maneja WTerminal (`wterminal --ctl`)

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Una IA maneja WTerminal

> Cuando un agente que lanzó WTerminal (desde el chat o en su pestaña) hace algo
> en vez de proponerlo: `wterminal --ctl :panes 2`, `--ctl accion <id>`.

## Lo que ve el usuario

1. Pide al agente, por ejemplo, «instálame Python».
2. Si `agentControl` está encendido (de fábrica, sí), el agente ejecuta
   `wterminal --ctl acciones python` para ver el id y luego
   `wterminal --ctl accion winget-python`.
3. Como eso cambia el equipo, WTerminal enseña abajo un aviso: «Una IA quiere
   lanzar «winget-python» de Entorno y dependencias.» con **Permitir**,
   **Permitir en esta sesión** y **Denegar**.
4. Si permite, la acción se escribe en una pestaña de shell, a la vista, como
   si la hubiera pulsado él.

## La cadena, paso a paso

| # | Dónde | Qué pasa |
|---|---|---|
| 1 | Arranque: [`agent_control.rs`](../referencia/codigo/src-tauri/src/app/agent_control.rs.md) › `start` | WTerminal abre un servidor **solo en `127.0.0.1`**, en un puerto libre, y genera una **llave aleatoria** (`random_token`, con el generador del sistema). |
| 2 | Al lanzar un agente: `agent_control::spawn_env` | Le pasa en el entorno `WTERMINAL_CTL` (puerto), `WTERMINAL_CTL_TOKEN` (llave) y, si va en una pestaña, `WTERMINAL_TAB_ID`. Sin ellas, `--ctl` no funciona: otro programa del equipo no puede usarlo. |
| 3 | El agente ejecuta `wterminal --ctl <orden>` → `agent_control.rs` › `run_cli` | Ese proceso conecta con el servidor y manda dos líneas: `WTCTL1 <llave> <pestaña o ->` y la orden (como mucho 2000 caracteres). |
| 4 | Servidor › `handle` → `answer` | Compara la llave en tiempo constante (`same_token`) y clasifica la orden (`classify`): órdenes `:` (`Internal`), buscar acciones (`acciones <texto>`, `Search`) o lanzar una (`accion <id>`, `Action`). Rechaza lo que toca permisos o seguridad (`agentChatCanEdit`, `agentChatAllowBypass`, `agentControl`, `startAsAdmin`…), siempre. |
| 5 | Buscar acciones (`acciones <texto>`) | Se contesta allí mismo, sin pasar por la ventana (`search_actions`): id y nombre de cada acción que coincide. |
| 6 | Lo demás | Emite el evento `agent-control` a la ventana y **espera la respuesta** hasta 3 minutos (`REPLY_TIMEOUT`). |
| 7 | [`App.svelte`](../referencia/codigo/src/App.svelte.md) | Encola la petición (`controlQueue`). Si **cambia el equipo o un ajuste** (`accion`, `:set <ajuste> <valor>`) y no se dio ya «Permitir en esta sesión» (`controlAllowedForSession`), enseña el aviso con sus tres botones; si no (`:panes 2`, `:theme list`), sigue sin preguntar. |
| 8 | `App.svelte` › `decideControl` | Con «Permitir», ejecuta la petición: una orden `:` se escribe en una pestaña de shell libre (la activa si lo es; **nunca la del propio agente**); una acción va por `install_run`, como un clic ([instalar una herramienta](instalar-una-herramienta.md)). |
| 9 | `api.agentControlReply` → `agent_control_reply` | Devuelve al servidor si se hizo y qué pasó; el servidor se lo escribe al proceso `--ctl`, que sale con **0** (hecho) o **1** (no, con el motivo). Con «Denegar»: «El usuario no lo permitió.» |

## Diagrama

```mermaid
sequenceDiagram
    autonumber
    participant IA as Agente
    participant CLI as wterminal --ctl
    participant S as agent_control.rs<br/>(127.0.0.1)
    participant W as Ventana de WTerminal
    actor U as Usuario
    IA->>CLI: --ctl "accion winget-python"
    CLI->>S: WTCTL1, llave de la pestaña y orden
    alt control apagado o agentControl desactivado
        S-->>CLI: 1 «El control está apagado»
    else llave incorrecta (same_token)
        S-->>CLI: 1 «Llave incorrecta»
    else orden válida
        S->>S: classify
        alt vacía, de varias líneas o un ajuste bloqueado
            S-->>CLI: 1 y el motivo, para que la IA se lo diga al usuario
        else «acciones python» (buscar)
            S-->>CLI: 0 y las acciones del catálogo, sin preguntar
        else orden interna que no cambia nada (:panes 2)
            S->>W: agent-control, se hace sin preguntar
            W->>S: agent_control_reply
            S-->>CLI: 0 y lo que pasó
        else acción del catálogo o :set que cambia algo
            S->>W: evento agent-control
            W->>U: «Una IA quiere…» Permitir o Denegar
            alt Permitir
                W->>W: install_run, a la vista en la pestaña
                W->>S: agent_control_reply(true)
                S-->>CLI: 0 y lo que pasó
            else Denegar
                W->>S: agent_control_reply(false)
                S-->>CLI: 1 «El usuario no lo permitió.»
            else nadie contesta a tiempo (REPLY_TIMEOUT)
                S-->>CLI: 1 «Sin respuesta del usuario a tiempo: no se hizo.»
            end
        end
    end
    CLI-->>IA: código de salida y texto
```

## Seguridad

- Solo escucha en `127.0.0.1` y exige la llave de esa sesión de WTerminal: un proceso que no lanzó WTerminal no la tiene.
- Lo que cambia el equipo o los ajustes **siempre pide permiso** la primera vez; «Permitir en esta sesión» vale para todas las peticiones siguientes hasta cerrar WTerminal.
- Los ajustes de permisos, del propio control y de seguridad no se pueden cambiar desde una IA, ni con permiso.
- Todo lo que hace se ve: se escribe en una pestaña como si lo tecleara el usuario.

## Qué lo prueba

- Rust: las de `agent_control.rs` (`classify`, ajustes bloqueados, la llave, el protocolo).
- E2E: todavía ninguno recorre `--ctl` con el aviso de permiso (pendiente: un agente simulado que pida una acción y se permita, deniegue y permita en la sesión).

## Para profundizar

- [Que la IA maneje WTerminal: `wterminal --ctl`](../uso/inteligencia-artificial/chat-con-los-agentes-agentchat/la-guia-de-wterminal-para-los-agentes-agentchatguide.md)
- [Línea de órdenes: para las IA que lanza WTerminal](../sistema/linea-de-ordenes/para-las-ia-que-lanza-wterminal.md)
