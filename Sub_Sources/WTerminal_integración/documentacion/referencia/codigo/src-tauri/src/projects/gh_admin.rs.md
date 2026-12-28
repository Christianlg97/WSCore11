# `src-tauri/src/projects/gh_admin.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/projects/gh_admin.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): «Gestionar…» de «Mi GitHub», áreas de administración: artefactos, workflows con entradas, secretos (valor por la entrada estándar de `gh secret set`), variables, entornos, colaboradores, webhooks, claves de despliegue, Pages, protección de ramas, alertas de seguridad, comunidad y cuenta (perfil, claves SSH y GPG). `list_args` y `action_plan` traducen cada operación a una orden `gh` fija; lo que necesita permisos extra devuelve `needs_admin_scope`.

**Lo que dice el propio archivo:**

> «Mi GitHub» → «Gestionar…»: las áreas que faltaban del diseño del 23-10.
>
> - **Actions**: artefactos (descargar y borrar), workflows (lanzar con
>   entradas, activar o desactivar), secretos (el valor va por la entrada
>   estándar de `gh secret set`, nunca en los argumentos ni en el registro),
>   variables y entornos.
> - **Configuración**: colaboradores, webhooks, claves de despliegue, Pages y
>   protección de ramas (antes de cambiarla se lee la que hay: el PUT la
>   sustituye entera y se conserva lo que el panel no gestiona).
> - **Seguridad**: alertas de Dependabot, de code scanning y de secret
>   scanning, y activar las alertas de vulnerabilidades.
> - **Comunidad**: el perfil de comunidad (README, licencia, CONTRIBUTING…).
> - **Cuenta**: el perfil, y las claves SSH y GPG de la cuenta.
>
> Las mismas reglas que `gh_manage`: cada operación se traduce a una orden
> `gh` con método y ruta fijos y parámetros validados, nunca una ruta libre,
> y solo sobre repositorios del listado de la propia cuenta. Lo que pide un
> permiso que `gh auth login` no concede devuelve `needs_admin_scope` y el
> panel ofrece pedirlo en una pestaña visible (`TerminalAction::GrantAdmin`).

*Rust · 1871 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `github_admin_action` | `full_name: String, action: AdminAction` | `githubAdminAction` | [`src/components/GithubAdmin.svelte`](../../../src/components/GithubAdmin.svelte.md) |  |
| `github_admin_list` | `full_name: String, area: Area, branch: Option<String>` | `githubAdminList` | [`src/components/GithubAdmin.svelte`](../../../src/components/GithubAdmin.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `AdminRow` | estructura | Una fila de cualquier lista de estas áreas: así el panel las pinta todas igual. |
| `AdminList` | estructura | — |
| `Area` | enumeración | Las listas que se pueden pedir. |
| `needs_scope` | función | `gh` dice que falta un permiso del token (`admin:public_key`, `admin:repo_hook`, `workflow`…). |
| `valid_secret_name` | función | Nombre de secreto o variable de Actions: letras, números y `_`, sin empezar por número ni por `GITHUB_` (reservado). |
| `valid_input_name` | función | Nombre de una entrada de `workflow_dispatch`. |
| `valid_permission` | función | — |
| `valid_hook_url` | función | Solo `https://`, sin espacios ni comillas: es la dirección a la que GitHub mandará cada evento. |
| `valid_public_key` | función | Una clave pública SSH en una línea (`ssh-ed25519 AAAA… comentario`). |
| `list_args` | función | — |
| `parse_list` | función | Convierte la respuesta de `gh` en filas. Pura: se prueba con JSON de ejemplo de la API. |
| `list` | función | — |
| `AdminAction` | enumeración | — |
| `Plan` | estructura | Una orden de `gh` lista para ejecutar: argumentos, lo que va por la entrada estándar (nunca en los argumentos) y el mensaje si sale bien. |
| `Current` | estructura | Lo que ya hay en GitHub y cambia la orden. `act` lo averigua antes de llamar a [`action_plan`], que así sigue siendo pura. |
| `protection_body` | función | El cuerpo del PUT de la protección de una rama. El PUT sustituye la protección entera, así que se parte de la que ya tiene la rama (`current`, de `GET …/protection`) y solo cambia lo que gestiona el panel: revisiones, administradores e historial lineal. Lo demás (comprobaciones obligatorias con sus contextos, restricciones, force push, borrar la rama, conversaciones resueltas, bloqueo y las subopciones de las revisiones) se conserva tal cual. Pura: se prueba con JSON de ejemplo de la API. |
| `action_plan` | función | Traduce cada cambio a su orden de `gh`. Puro: se prueba sin `gh`; lo que hay que saber de GitHub llega en `current`. |
| `act` | función | — |

## Relaciones

**Usa:** [`src-tauri/src/projects/gh_cli.rs`](gh_cli.rs.md), [`src-tauri/src/projects/gh_manage.rs`](gh_manage.rs.md), [`src-tauri/src/projects/github.rs`](github.rs.md)

## Lo que garantizan sus pruebas

13 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- El valor de un secreto va por la entrada estandar y nunca en los argumentos
- Los nombres de secretos no admiten reservados ni caracteres raros
- Lanzar un workflow valida rama y entradas
- Las rutas de la api son fijas con el repositorio validado
- Proteger conserva lo que el panel no gestiona
- Proteger una rama personal no inventa restricciones
- La lista de la proteccion trae lo que rellena el formulario
- En un repositorio personal el colaborador solo puede tener push
- Invite
- Cada campo dice si va como texto o como booleano
- Solo claves publicas y webhooks https
- Las listas se leen de la respuesta de la api
- Sin pages o sin proteccion se explica en vez de fallar
