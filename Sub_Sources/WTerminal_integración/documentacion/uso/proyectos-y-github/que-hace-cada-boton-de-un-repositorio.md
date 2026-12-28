# WTerminal · Qué hace cada botón de un repositorio

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Proyectos y GitHub](README.md)

## 6. Qué hace cada botón de un repositorio

Ningún botón dice solo «Actualizar», que no aclaraba si subía, bajaba o solo
miraba (01-12). El botón principal de la fila nombra la operación de git, y
cada botón explica al pasar el ratón qué hace y **dónde** actúa: en GitHub, en
tu copia local o solo en WTerminal. Debajo, en otra línea, va la orden exacta
(`hint()` en `ProjectsPanel.svelte` y `GithubRepoManager.svelte`; los textos,
en los 15 idiomas, y las órdenes sin traducir).

| Botón | Dónde actúa | Orden |
|---|---|---|
| **Clonar** | Crea tu copia local en la carpeta de proyectos (solo la primera vez). | `git clone <url> <carpeta>` |
| **Descargar (pull)** | Copia local: trae lo nuevo de GitHub. No sube nada, y si las historias se han separado se para sin mezclar. | `git pull --ff-only` |
| **cd** | Lleva la terminal a la carpeta del repositorio. | `cd "<carpeta>"` |
| **Release** | Lista los adjuntos de la última release para bajar uno (§8). No usa git. | — |
| **Hacer público/privado**, **Archivar**, **Renombrar**, **Borrar…** | Solo en GitHub: tu copia local no cambia. | `gh repo edit --visibility`, `gh repo archive`, `gh repo rename`, `gh repo delete` |
| **Anclar** | Solo en WTerminal: no cambia nada en GitHub. | — |

En «Gestionar…» → Git:

- **Descargar (pull)** y **Subir (push)** (`git push`).
- **Publicar rama** (`git push -u origin <rama>`).
- **Commit de todo** (`git add --all` y `git commit -m`), que no sube nada. El
  mensaje va encima de la lista de cambios, con su título, cuatro líneas que
  se pueden estirar y Ctrl+Intro para hacer el commit; la lista tiene su
  propio scroll (11-12, Romen: con 97 cambios el cuadro quedaba al final y
  aplastado en una línea, porque en la vista grande, de altura fija, la
  columna encogía a sus hijos en vez de hacer scroll).
- Las ramas de tu copia local: `git switch`, `git switch -c` y `git branch -d`.

En Código, en cambio, las ramas se crean y se borran **en GitHub**
(`gh api … git/refs`). Releases, pull requests, issues y Actions enseñan en el
título su orden de `gh`, con la etiqueta, el número y las opciones elegidas
(`gh pr merge 12 --squash --delete-branch`).

---

[← Mi GitHub (con GitHub CLI)](mi-github-con-github-cli/README.md) · [Clonar y actualizar el código →](clonar-y-actualizar-el-codigo.md)
