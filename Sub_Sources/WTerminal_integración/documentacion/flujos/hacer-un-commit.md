# WTerminal · Flujo: hacer un commit y subirlo

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Hacer un commit y subirlo

> Desde Proyectos › Mi GitHub › «Gestionar…» › Git: guardar los cambios de la
> copia local con un mensaje y subirlos a GitHub.

## Lo que ve el usuario

1. En Proyectos › Mi GitHub, pulsa «Gestionar…» en un repositorio que tiene
   descargado, y la pestaña **Git**.
2. Arriba, el cuadro **Mensaje del commit**; debajo, la lista de archivos
   cambiados de su copia local, con la rama y cuánto va por delante o por
   detrás de GitHub.
3. Escribe el mensaje y pulsa «Commit» (o `Ctrl+Intro` en el cuadro).
4. Sale «Commit hecho. Súbelo con «Subir (push)».»; la lista se vacía.
5. Pulsa «Subir (push)»: se abre una pestaña nueva con `git push`, a la vista.

## La cadena, paso a paso

| # | Dónde | Qué pasa |
|---|---|---|
| 1 | [`GithubRepoManager.svelte`](../referencia/codigo/src/components/GithubRepoManager.svelte.md) | Al abrir la pestaña Git pide el estado: `api.gitDownloadedStatus(fullName)` → `git_downloaded_status`. |
| 2 | [`git_local.rs`](../referencia/codigo/src-tauri/src/projects/git_local.rs.md) › `git_downloaded_status` → `status_at` | En un hilo aparte (`spawn_blocking`, para no congelar la ventana) ejecuta `git status --porcelain=v1 --branch` en la carpeta de la copia (`local_clone`: la carpeta sale del backend, nunca de la ventana) y lo interpreta (`parse_status`): rama, seguimiento, por delante/detrás y cada archivo con su código (`M`, `A`, `??`…). |
| 3 | `GithubRepoManager.svelte` › `commit` | Con el mensaje escrito, `api.gitLocalCommit(fullName, message)` → `git_local_commit`. Mientras dura, los botones se desactivan (`busy`). |
| 4 | `git_local.rs` › `commit_at` | Limpia y valida el mensaje (`commit_message` con `clean_body`: recortado a `MAX_MESSAGE_CHARS`; vacío, «Escribe un mensaje para el commit.»), ejecuta `git add --all` y `git commit -m <mensaje>` en esa carpeta, sin shell de por medio (los argumentos van separados: un mensaje con comillas o `&` no rompe nada). |
| 5 | `git_local.rs` | Traduce lo que dice git a algo que se entiende: «No hay cambios que guardar.», «git no sabe quién eres: configura user.name y user.email (git config --global).», o el error tal cual. |
| 6 | `GithubRepoManager.svelte` | Si fue bien, vacía el cuadro y vuelve a pedir el estado (paso 1). |
| 7 | «Subir (push)» › `api.githubGitTerminal(tabId, fullName, 'push')` | → [`projects/commands.rs`](../referencia/codigo/src-tauri/src/projects/commands.rs.md) › `github_git_terminal`: push, pull (`--ff-only`) o publicar la rama (`push -u origin <rama>`) van a **una pestaña nueva y visible**, porque git puede pedir credenciales o una firma; la carpeta y los argumentos los pone el backend. |

## Diagrama

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuario
    participant G as GithubRepoManager.svelte
    participant L as projects/git_local.rs
    participant T as Pestaña nueva
    G->>L: git_downloaded_status
    alt no está clonado
        L-->>G: «Todavía no está clonado: pulsa Clonar primero»
    else clonado
        L-->>G: rama, por delante y por detrás, archivos cambiados
    end
    U->>G: mensaje y Ctrl+Intro
    alt mensaje vacío
        G-->>U: «Escribe un mensaje para el commit»
    else con mensaje
        G->>L: git_local_commit
        L->>L: git add --all y git commit -m
        alt no hay cambios
            L-->>G: «No hay cambios que guardar»
        else git no sabe quién eres
            L-->>G: «configura user.name y user.email»
        else git no responde a tiempo
            L-->>G: «git no respondió a tiempo»
        else hecho
            L-->>G: «Commit hecho. Súbelo con Subir (push)»
        end
    end
    U->>G: Subir (push)
    G->>T: github_git_terminal: git push, a la vista
    Note over T: si pide credenciales<br/>o falla, se ve en la<br/>pestaña, como tecleado<br/>a mano
```

## Si algo falla

| Mensaje | Qué hacer |
|---|---|
| «No hay cambios que guardar.» | No hay nada modificado en la copia local. |
| «git no sabe quién eres…» | `git config --global user.name "…"` y `git config --global user.email "…"`; o Ajustes › Programas › Git. |
| El push pide usuario y contraseña | Inicia sesión con GitHub CLI en Proyectos › Mi GitHub (`gh auth login`), que configura las credenciales de git. |
| El push se rechaza por estar detrás | «Traer (pull)» primero; va con `--ff-only` para no crear merges sin querer. |

## Qué lo prueba

- Rust: las de `git_local.rs` (estado con rama, seguimiento y archivos; mensajes de commit; acciones de rama).
- E2E: los escenarios de Mi GitHub de `focused`, con un `gh` y un `git` simulados (no tocan GitHub de verdad).

## Para profundizar

- [La ficha «Gestionar…»](../uso/proyectos-y-github/mi-github-con-github-cli/README.md)
- [Qué hace cada botón de un repositorio](../uso/proyectos-y-github/que-hace-cada-boton-de-un-repositorio.md)
