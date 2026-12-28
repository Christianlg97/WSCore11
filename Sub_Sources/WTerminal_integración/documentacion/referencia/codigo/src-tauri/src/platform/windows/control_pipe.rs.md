# `src-tauri/src/platform/windows/control_pipe.rs`

[Documentación](../../../../../../README.md) › [Referencia del código](../../../../README.md) › `src-tauri/src/platform/windows/control_pipe.rs`

**Qué es** (del [mapa del código](../../../../../../arquitectura/mapa-del-codigo/README.md)): La tubería de control (11-12): `\\.\pipe\WTerminal.<SID>.<sesión>` (`.admin` la elevada, `WTERMINAL_PIPE` la cambia), DACL solo del usuario y SYSTEM, etiqueta de integridad alta en la elevada, sin clientes remotos, la primera copia se la queda (`FILE_FLAG_FIRST_PIPE_INSTANCE`) y las demás la heredan al cerrarse; el cliente abre con `SECURITY_IDENTIFICATION` y comprueba que el servidor es del mismo usuario y no tiene menos integridad. También las tuberías de un solo uso del traspaso.

**Lo que dice el propio archivo:**

> La tubería de control de WTerminal en Windows (11-12): por donde otro
> programa, o el propio `wterminal.exe open …`, le pide pestañas a la
> ventana que ya está abierta. El contrato (las líneas JSON) está en
> `app/open_contract.rs`; aquí solo el transporte.
>
> - **Nombre:** `\\.\pipe\WTerminal.<SID del usuario>.<sesión>` y, para la
>   copia elevada, el mismo con `.admin`. `WTERMINAL_PIPE` lo cambia (las
>   pruebas, o el sistema para hablar con una copia concreta).
> - **Quién puede:** la DACL solo deja entrar al propio usuario y a SYSTEM, y
>   no se aceptan clientes remotos. La de la copia elevada lleva además la
>   etiqueta de integridad alta: un proceso sin elevar no puede escribir en
>   ella, así que nada sin el UAC llega a una ventana de administrador.
> - **Quién la tiene:** la primera copia que abre la crea con
>   `FILE_FLAG_FIRST_PIPE_INSTANCE`; las demás lo reintentan cada pocos
>   segundos y la heredan cuando la primera se cierra.
> - **Del lado del cliente:** se abre con `SECURITY_IDENTIFICATION` (el
>   servidor no puede hacerse pasar por quien llama) y se comprueba que el
>   servidor es del mismo usuario y no tiene menos integridad que él.

*Rust · 599 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PIPE_ENV` | constante | Variable que cambia el nombre de la tubería. |
| `pipe_name_for` | función | El nombre completo de la tubería. Puro, para probarlo. |
| `security_sddl` | función | La SDDL de la tubería: el usuario y SYSTEM; la elevada, además, con integridad alta. |
| `current_user_sid` | función | El SID del usuario de este proceso, en texto (`S-1-5-21-…`). |
| `pipe_name` | función | El nombre de la tubería de esta copia (o de la elevada, con `elevated`). |
| `spawn_server` | función | Atiende la tubería en segundo plano. Si otra copia ya la tiene, lo reintenta hasta quedársela. `on_claim` se llama al conseguirla. |
| `create_handoff_pipe` | función | Una tubería de un solo uso para el traspaso de una consola (`terminal/handoff.rs`): `inbound` = la lee quien la crea (la entrada de la consola); si no, la escribe (su salida o sus señales). Solo el usuario. |
| `wait_for_client` | función | Espera a que el otro extremo abra la tubería (vuelve al momento si ya la abrió). |
| `request` | función | Manda una línea a la tubería y devuelve la línea de respuesta. `NotFound` si no hay ninguna copia escuchando. |

## Relaciones

**Usa:** [`src-tauri/src/app/open_contract.rs`](../../app/open_contract.rs.md)

## Lo que garantizan sus pruebas

3 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El nombre lleva usuario sesion y elevacion
- Solo entran el usuario y system y la elevada es de integridad alta
- Una peticion va y vuelve por una tuberia de verdad
