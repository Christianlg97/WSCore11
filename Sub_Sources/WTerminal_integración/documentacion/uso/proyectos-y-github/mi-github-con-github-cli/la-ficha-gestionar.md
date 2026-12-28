# WTerminal · La ficha «Gestionar…»

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Proyectos y GitHub](../README.md) › [Mi GitHub (con GitHub CLI)](README.md)

## 5.2 La ficha «Gestionar…»

**Gestionar…** (en «⋯» de cada repositorio de la cuenta) abre bajo su fila
una ficha con doce secciones (`GithubRepoManager.svelte`):

### 5.2.1 Detalles

Descripción, web, temas, rama por defecto, issues y wiki
(`gh repo view` para leerlos, `gh repo edit` para guardarlos; solo se
añaden y quitan los temas que cambian).

### 5.2.2 Código

Con `gh api` (`projects/gh_code.rs`): **Archivos** de
cualquier rama o etiqueta (carpetas primero, abrir un archivo de texto;
los binarios se abren en GitHub y los grandes se recortan a 512 KB),
**Commits** de la rama con los cambios de cada uno y **Comparar** dos
ramas o etiquetas, **Ramas** (crear desde la actual u otra, borrar
escribiendo su nombre; nunca la rama por defecto) y **Etiquetas**. Las
rutas del repositorio se validan y se codifican segmento a segmento
(`encode_repo_path`: sin `..`, sin segmentos vacíos ni caracteres de
control).

### 5.2.3 Releases

La lista (`gh release list`), **Nueva release** con
etiqueta, título, notas o notas automáticas, borrador, prerelease, rama de
destino y **adjuntos** elegidos con el selector o pegando su ruta (`gh
release create … archivos`); **Subir adjuntos…** a una existente (`gh
release upload --clobber`), ver y quitar adjuntos, **Publicar** un
borrador y **Borrar…** escribiendo la etiqueta (con la opción de borrar
también la etiqueta).

### 5.2.4 Git

(si está clonado): rama, seguimiento (↑ por subir, ↓ por traer),
archivos cambiados, **commit de todo** con mensaje, ramas locales (crear,
cambiar, borrar solo si está fusionada: `git branch -d`). **Subir (push)**,
**Descargar (pull)** y **Publicar rama** (`push -u origin <rama>`) van a una
pestaña visible porque pueden pedir credenciales
(`commands::github_git_terminal`). Cada botón explica al pasar el ratón qué
hace, dónde (copia local o GitHub) y la orden exacta: ver §6.

### 5.2.5 Pull requests

Las abiertas, **Fusionar** (squash, merge o rebase, y
borrar la rama) y **Nueva pull request** hacia la rama por defecto.
**Ver** despliega la descripción, las etiquetas, los comentarios y los
archivos que cambia; desde ahí se comenta, se cierra o reabre, se pasa
de borrador a **lista para revisar** y se **aprueba** o se **piden
cambios** (con texto obligatorio) (`projects/gh_work.rs`).

### 5.2.6 Issues

Abiertas, cerradas o todas; crear, cerrar y, con **Ver**,
leer los comentarios, comentar y reabrir.

### 5.2.7 Actions

Las últimas ejecuciones, **Relanzar lo que falló** (`gh run
rerun --failed`), **Ver log** de los pasos que fallaron (sin colores y
recortado a los últimos 60 000 caracteres, que es donde está el error) y
**Cancelar** las que siguen en cola o en marcha.

### 5.2.8 Actions: más

En `projects/gh_admin.rs` y `GithubAdmin.svelte`:
**Workflows** (lanzar en una rama con entradas `nombre=valor`, que es `gh
workflow run -f`, y activar o desactivar), **Artefactos** (descargar a
una carpeta con `gh run download` y borrar), **Secretos** (el valor va por
la entrada estándar de `gh secret set`: nunca en los argumentos, la lista
de procesos ni el registro, y no se vuelve a mostrar; se escribe en un
cuadro de varias líneas, tapado salvo con «Mostrar el valor», para que una
clave PEM u OpenSSH conserve sus saltos de línea), **Variables** (con
campos propios: lo escrito en Secretos nunca pasa a Variables) y
**Entornos**.

### 5.2.9 Configuración

**Colaboradores** (invitar y quitar; en un repositorio
de la cuenta personal GitHub da siempre lectura y escritura, así que no se
ofrecen permisos más finos y el panel lo dice),
**Webhooks** (crear uno https para push, ping y borrar), **Claves de
despliegue** (solo claves públicas SSH, de solo lectura o no), **Pages**
(activar desde una rama y `/` o `/docs`, desactivar; sin activar se
explica en vez de fallar) y **Protección de ramas** (exigir pull request
con N revisiones, también para administradores, historial lineal;
quitarla). Al leer una rama el formulario se rellena con lo que tiene, y
«Proteger» lee antes la protección actual y conserva lo que el panel no
gestiona (comprobaciones obligatorias, CODEOWNERS, restricciones, force
push, borrado…): el PUT de GitHub sustituye la protección entera.

### 5.2.10 Seguridad

Alertas abiertas de Dependabot, code scanning y secret
scanning, y activar o desactivar las alertas de vulnerabilidades. Si un
tipo de alerta no está activado, se dice en vez de fallar.

### 5.2.11 Comunidad

El perfil de comunidad (porcentaje de salud, README,
licencia, CONTRIBUTING, código de conducta y plantillas).

### 5.2.12 Cuenta

El perfil, las claves SSH (añadir y borrar) y las GPG de la
cuenta.

### 5.2.13 Vista grande

Con el botón ⤢, la ficha deja el panel estrecho y ocupa la ventana
bajo la barra, con cualquier tamaño de interfaz.

### 5.2.14 Permisos que pide y lo que se valida

Lo que pide un permiso que `gh auth login` no concede (claves de la cuenta,
webhooks, lanzar workflows) avisa con «Pedir permisos», que abre `gh auth
refresh --scopes admin:public_key,admin:gpg_key,admin:repo_hook,workflow` en
una pestaña visible (`TerminalAction::GrantAdmin`). Cada operación es una
orden `gh` con método y ruta fijos (`list_args` y `action_plan`), con el
repositorio del listado de la cuenta y cada campo validado: nombres de
secretos sin `GITHUB_`, usuarios de GitHub, webhooks solo https, claves
públicas en una línea (nunca una privada), ramas con las reglas de git.

---

[← La cuenta, sesión y repositorios nuevos](la-cuenta-sesion-y-repositorios-nuevos.md) · [Reglas comunes de «Gestionar…» →](reglas-comunes-de-gestionar.md)
