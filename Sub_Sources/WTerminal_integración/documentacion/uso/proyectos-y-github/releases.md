# WTerminal · Releases

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Proyectos y GitHub](README.md)

## 8. Releases

El botón **Release** consulta la última versión publicada y lista sus archivos
con tamaño, para elegir uno a mano. Descargar uno no requiere clonar ni
compilar nada.

- La descarga la hace la aplicación con `reqwest` (es tráfico de
  red, no un comando) y respeta el proxy del sistema.
- Destino: `<carpeta>/_releases/<propietario>/<repositorio>/<etiqueta>/`,
  separado de los clones para no mezclar un árbol de git con un ZIP
  desempaquetado.
- Si el archivo es un comprimido, el comando para extraerlo se escribe en la
  terminal visible con la herramienta que entiende ese formato en cada sistema:
  `tar`, `unzip`, `Expand-Archive` o `7z`.
- El renderer manda el **nombre** del archivo, no su URL: la descarga solo
  acepta adjuntos de la release que el proceso principal acaba de devolver.

### 8.1 Aviso de versiones nuevas (21-12)

Romen: «quiero que descargue las releases… que la terminal me avisase de
actualizaciones de otros proyectos y releases de GitHub. No quiero que haga las
releases, eso lo hago yo». WTerminal **no publica nada**: solo mira y avisa.

Al arrancar (ajuste `checkProjectUpdatesOnStartup`, encendido de fábrica),
`projects_updates_check` (`projects/release_watch.rs`) revisa dos cosas:

- **Releases que descargaste.** Recorre `Proyectos/_releases/dueño/repo/etiqueta`
  sin usar la red y pregunta a GitHub por la última release de cada proyecto,
  20 como mucho. Si se acaba la cuota de la API, para y lo deja en el log. Si
  la última etiqueta no está en el disco, avisa. Para cada archivo que ya
  tenías, busca el adjunto nuevo con la misma forma de nombre sin los números:
  `tool-1.2.0-x86_64-windows.zip` pasa a `tool-1.3.0-x86_64-windows.zip`. Si
  hay dos candidatos, no adivina y solo ofrece verla en Proyectos.
- **Repositorios clonados.** `git ls-remote` dice qué commit tiene la rama
  remota. Si ese commit no está en el disco, hay commits nuevos. No hace
  `fetch` ni `pull` y no pide contraseñas (`GIT_TERMINAL_PROMPT=0`).

El aviso, abajo como los demás, lista cada proyecto («dueño/repo: de v1.2.0 a
v1.3.0», «Commits nuevos en: dueño/otro (main)») y ofrece estos botones:

- **Descargar y actualizar:** baja los adjuntos emparejados a su carpeta nueva
  (`_releases/dueño/repo/v1.3.0`) y, si es un comprimido, escribe en la
  terminal cómo extraerlo, igual que «Descargar» en Proyectos. Si hay clones
  con commits nuevos, lanza además «Actualizar repositorios clonados (git pull)».
  El backend solo descarga lo que encontró él (`projects_updates_download`):
  el frontend no manda URLs ni nombres de archivo.
- **Ver en Proyectos**, **Ahora no** (24 h; vuelve antes si aparece algo nuevo)
  y **No volver a mostrar**, que apaga el ajuste.

La release de la propia WTerminal no entra: tiene su propio aviso de versión
nueva.

---

[← Clonar y actualizar el código](clonar-y-actualizar-el-codigo.md)
