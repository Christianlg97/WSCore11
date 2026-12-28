# WTerminal · Descargados

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Proyectos y GitHub](README.md)

## 4. Descargados

**Descargados** lista lo clonado en la carpeta de proyectos y, además, los
repositorios **importados**: **Importar…** acepta la carpeta de un repositorio
(o su `.git`) que ya tengas clonado en otro sitio, sube hasta encontrar `.git`
(también un worktree, donde `.git` es un archivo), lee `origin` y lo enlaza
como `propietario/nombre`. No copia ni mueve nada: se guarda la ruta en
`importedRepositories` y **Quitar de la lista** solo la olvida. Las acciones
(`cd`, actualizar, Gestionar…) resuelven la carpeta en el backend a partir de
lo guardado (`github::local_repository_state`), nunca de una ruta que mande el
panel. Si una pestaña entra (`cd`) en un repositorio de GitHub que no está ni
clonado ni importado, abajo aparece «¿Añadirlo a Proyectos?» con **Importar…**
y **No volver a sugerir** (`dismissedRepositories`); sale solo cuando no hay
otro aviso abajo y se apaga en **Ajustes › Aplicación › Sugerir importar
repositorios** (`suggestRepositoryImport`). Hoy solo se importan repositorios
con un `origin` de GitHub.

### 4.1 Estado de Git

**Estado de Git** (en Descargados) enseña bajo cada repositorio su rama, los
cambios sin confirmar y los commits por delante (↑) o por detrás (↓) según el
último `fetch`. Solo lee (`git status` y la lista de ramas), no consulta la red
y va de tres en tres repositorios. Como las demás acciones, el panel manda el
nombre y el backend saca la carpeta de la misma lista de Descargados
(`git_downloaded_status`).

### 4.2 Release de cada repositorio

**Release** (en «⋯» de cada repositorio) abre la última release y sus adjuntos
bajo la fila de ese repositorio. Se cierra con «✕», pulsando **Release** otra
vez, al plegar la fila, al abrir la de otro repositorio, al buscar o al
cambiar de pestaña; antes se quedaba al pie del panel en todas las pestañas y
no había forma de cerrarla. El E2E `github-account` lo comprueba contra una API
de GitHub simulada en `127.0.0.1`, a la que la app solo apunta en pruebas
(`LTERMINAL_E2E_GITHUB_API` con `LTERMINAL_E2E_TESTING=1`;
`projects::github::e2e_api_origin` rechaza cualquier otro host).

---

[← Explorar GitHub](explorar-github.md) · [Mi GitHub (con GitHub CLI) →](mi-github-con-github-cli/README.md)
