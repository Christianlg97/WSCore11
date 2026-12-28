# WTerminal · Explorador de archivos

[WTerminal](../../README.md) › [Documentación](../README.md) › [Guía de uso](README.md) › Explorador de archivos

> El explorador lateral y los visores de archivos.

## Explorador de archivos

### 1. Qué es

Un panel a la izquierda de la terminal con el contenido de la carpeta en la que
está la pestaña activa. Sirve para ver dónde estás sin escribir `dir` o `ls`,
para moverte por carpetas con el ratón y llevar la terminal a la que elijas, y
para las operaciones de archivo de todos los días: crear, renombrar, copiar,
mover, enviar a la papelera, medir y abrir.

No sustituye al explorador del sistema: no tiene árbol, vista de iconos,
búsqueda ni selección múltiple. Para eso está **Abrir en el gestor de
archivos**, que abre el del sistema en la misma carpeta ([§ 8](#9-abrir-en-el-gestor-de-archivos-del-sistema)).

### 2. Abrirlo y cerrarlo

| Cómo | Qué hace |
|---|---|
| El botón `🗀` de la barra de pestañas | Lo muestra u oculta |
| `Ctrl+Shift+E` (`shortcutToggleExplorer`) | Lo mismo, desde el teclado y aunque el foco esté en la terminal |
| `:panel explorer` / `:panel close` | Lo abre o cierra todo desde la terminal |
| La paleta (`Ctrl+Shift+P`) › «Mostrar explorador» | Lo mismo, buscando |
| Ajustes › Personalización › «Explorador de archivos» (`showExplorerPanel`) | Apagado, desaparece el botón y el atajo no hace nada; `:panel explorer` dice que está oculto y cómo encenderlo |

Abrir un panel grande (Ajustes, Entorno y dependencias…) oculta el explorador,
y al cerrarlo la terminal recupera el ancho.

### 3. Qué se ve en cada fila

- **Carpetas primero y luego archivos**, cada grupo por orden alfabético según
  las reglas del idioma de la interfaz (en español, «Ñ» va detrás de «N» y las
  tildes no separan).
- Los **archivos ocultos** (punto delante en Linux, atributo oculto en Windows)
  salen atenuados, no escondidos: siguen ahí para quien los busca.
- Un **enlace simbólico o unión** sale como lo que hay al otro lado (carpeta o
  archivo); uno roto, como archivo. El tamaño y la fecha son los del enlace.
- Como mucho se leen **2000 entradas** por carpeta (`MAX_ENTRIES` en
  `explorer/files.rs`): en `C:\Windows\WinSxS` o un `node_modules` gigante el
  panel no se queda colgado, y avisa de que la lista está cortada.
- Si la carpeta no existe, no es una carpeta o no hay permiso para leerla, el
  panel lo dice en su sitio («La carpeta ya no existe.», «No hay permisos para
  leer esta carpeta.») en vez de quedarse vacío.

### 4. Qué se puede hacer

Las acciones están en la barra del panel y en el menú contextual de cada fila
(clic derecho).

| Acción | Cómo | Detalle |
|---|---|---|
| **Entrar** en una carpeta | Doble clic, o menú › Entrar | Solo cambia lo que ve el panel: la terminal sigue donde estaba |
| **Abrir** un archivo | Doble clic, o menú › Abrir | Con la aplicación que el sistema tenga asociada; si no hay ninguna, se ofrece un visor ([§ 9](#11-visores-de-archivos)) |
| **Subir un directorio** | `↑` en la barra del panel | Hasta la raíz de la unidad |
| **Volver a leer** | `⟳` | Útil si otro programa cambió la carpeta |
| **Seguir la ruta de la terminal** | `⌖` (`shortcutExplorerFollow`, sin tecla de fábrica) | Vuelve a la carpeta real de la pestaña |
| **Llevar la terminal a esta carpeta** | El botón `cd` (`shortcutExplorerCd`, sin tecla de fábrica) | Escribe el `cd` de la shell de la pestaña ([§ 6](#6-llevar-la-terminal-a-la-carpeta)) |
| **+ Carpeta** / **+ Archivo** | Barra del panel; se escribe el nombre y «Crear» | Solo dentro de la carpeta que se ve ([§ 5](#5-crear-y-renombrar-con-límites)) |
| **Renombrar** | Menú › Renombrar | Las mismas reglas de nombre que al crear |
| **Copiar** / **Cortar** y **Pegar** | Menú de la fila › Copiar o Cortar; menú de la carpeta de destino › Pegar | [§ 7](#7-copiar-cortar-y-pegar) |
| **Enviar a la papelera** | Menú › Enviar a la papelera, y confirmar «Eliminar» | A la Papelera de reciclaje de Windows o al `trash` de Linux: se puede recuperar |
| **Calcular tamaño** | Menú de una carpeta | [§ 8](#8-calcular-el-tamaño-de-una-carpeta) |
| **Abrir en el gestor de archivos** | Menú, o `:explorer-here` desde la terminal | El explorador del sistema en esa carpeta |

«Pegar» está deshabilitado mientras no haya nada copiado o cortado: no promete
una acción que solo diría «No hay nada que pegar».

### 5. Crear y renombrar, con límites

Para que un nombre escrito a mano no pueda salirse de la carpeta ni romper
nada (`is_safe_entry_name` y `resolve_child_path` en `explorer/files.rs`):

- solo se crea **dentro de la carpeta que se ve**;
- el nombre no puede tener separadores (`/`, `\`), `..`, caracteres de control
  ni los de Windows que no valen en un nombre (`< > : " | ? *`);
- no puede ser un nombre reservado de Windows (`CON`, `PRN`, `AUX`, `NUL`,
  `COM1`…`COM9`, `LPT1`…`LPT9`, también con extensión: `nul.txt`);
- como mucho 255 caracteres;
- **nunca se sobrescribe** nada: si ya existe, se dice y no se toca.

### 6. Llevar la terminal a la carpeta

El botón `cd` (o su atajo) escribe en la pestaña la orden de su shell para ir a la
carpeta que enseña el panel, a la vista, como si la tecleara el usuario:

| Shell de la pestaña | Lo que se escribe |
|---|---|
| cmd | `cd /d "C:\ruta"` |
| PowerShell | `Set-Location -LiteralPath 'C:\ruta'` |
| Git Bash, MSYS | `cd '/c/ruta'` |
| WSL (bash, zsh, fish) | `cd '/mnt/c/ruta'`, o la ruta Linux si la carpeta está dentro de la distro |

Si la pestaña es un intérprete (Python, Node…) no se escribe nada y se avisa:
`cd` sería código para el REPL. Si la carpeta no se puede alcanzar desde ese
entorno (una ruta de Windows desde un contenedor), también se avisa.

### 7. Copiar, cortar y pegar

- **Copiar y pegar en la misma carpeta** no pisa el original: crea
  `notas (copia).md`, luego `notas (copia 2).md`, y así hasta 100. Un nombre
  que es todo extensión (`.gitignore`) se trata como base:
  `.gitignore (copia)`.
- **Cortar y pegar** mueve. Si ya existe algo con ese nombre en el destino, no
  se mueve y se dice. Entre unidades distintas (donde Windows no puede
  renombrar) se copia y después se borra el original.
- **Una carpeta no se puede pegar dentro de sí misma** ni de una de sus
  subcarpetas: sería un bucle infinito al copiar, o un árbol huérfano al mover.
- Si el origen desapareció entre copiar y pegar, se dice («El origen ya no
  existe: se habrá movido o borrado.»).

> Lo que se copia en el explorador es suyo: no pasa por el portapapeles del
> sistema, así que no se puede pegar en el Explorador de Windows ni al revés.

### 8. Calcular el tamaño de una carpeta

**Calcular tamaño** (menú de una carpeta) suma lo que hay dentro, subcarpetas
incluidas, y lo enseña en su fila con el número de archivos. Para que nunca
cuelgue el panel (`folder_size` en `explorer/files.rs`):

- no sigue enlaces ni uniones: apuntan a otra parte del disco y una unión puede
  formar un ciclo;
- salta lo que no se puede leer;
- se para a los **15 s** o a las **300 000 entradas**, y entonces el número sale
  con «≥», porque es un mínimo.

Lo medido se queda en la fila mientras no se cambie de carpeta.

### 9. Abrir en el gestor de archivos del sistema

**Abrir en el gestor de archivos** (menú contextual del panel o de la terminal,
`:explorer-here`, o el atajo `shortcutOpenSystemExplorer`, sin tecla de
fábrica) abre el explorador del sistema en esa ruta.

- **Windows:** el Explorador de archivos.
- **Linux:** el gestor del escritorio en uso, deducido de
  `XDG_CURRENT_DESKTOP`: Dolphin en KDE, Archivos (Nautilus) en GNOME, Thunar en
  Xfce, y Nemo, Caja o PCManFM según el caso. **No se delega en `xdg-open`**:
  en muchos escritorios la asociación de `inode/directory` apunta a un emulador
  de terminal, y «abrir carpeta» acababa abriendo otra terminal. Si no se puede
  deducir y hay varios, se pregunta («Abrir la carpeta con:», con «Usar siempre
  este gestor»); si no hay ninguno, se ofrece instalar uno.

### 10. Sigue a la pestaña activa

El panel sigue a la pestaña activa y a los cambios de carpeta que detecta en
su prompt (`cd`, `Set-Location`, `pushd`…, vía la secuencia OSC 7 o la que cada
shell integrada publica):

- al **cambiar de pestaña**, enseña siempre la carpeta real de la nueva;
- si **navegas a mano** por otra carpeta, esa vista se conserva hasta que
  vuelves a enfocar la terminal o pulsas «Seguir»: así puedes curiosear sin que
  el siguiente `cd` te saque de donde estabas mirando;
- mientras una pestaña cambia de entorno (su sesión se reemplaza) el panel
  conserva la última carpeta en vez de quedarse en blanco.

### 11. Visores de archivos

Si al abrir un archivo el sistema no tiene ninguna aplicación asociada, en vez
de un error de Windows WTerminal **propone instalar un visor** adecuado al tipo
de archivo y **espera a que digas que sí**. La propuesta es una acción normal de
Entorno y dependencias (se ve, se registra y se puede desinstalar):

| Tipo | Windows | Linux |
|---|---|---|
| Imagen | ImageGlass | Eye of GNOME |
| Vídeo y audio | VLC | VLC |
| Documento (PDF, EPUB…) | SumatraPDF | Evince |
| Comprimido | 7-Zip | p7zip |
| Código y texto | Visual Studio Code | Code - OSS |

Una extensión desconocida no propone nada. Los mismos visores están en Entorno
y dependencias › «Visores de archivos» para instalarlos sin esperar a que algo
falle (`explorer/viewers.rs`).

### 12. Cómo funciona por dentro

| Pieza | Dónde |
|---|---|
| El panel, sus menús y el orden de la lista | `src/components/ExplorerSidebar.svelte` |
| Listar, crear, renombrar, pegar y medir | `src-tauri/src/explorer/files.rs` (`list_directory`, `create_entry`, `rename_entry`, `paste_entry`, `folder_size`) |
| Papelera | `src-tauri/src/platform/recycle.rs` |
| Visores y gestor de archivos de Linux | `src-tauri/src/explorer/viewers.rs` |
| Comandos IPC (`explorer_follow`, `explorer_cd`, `explorer_create`…) | `src-tauri/src/app/panel_commands.rs`, en el [contrato IPC](../arquitectura/contrato-ipc/README.md) |
| La carpeta de cada pestaña | `TabRegistry` (`cwd_of`, `explorer_dir`) en `src-tauri/src/terminal/tabs.rs` |

```mermaid
flowchart TD
    Shell["La shell de la pestaña<br/>publica su carpeta (OSC 7)"] --> Tabs["tabs.rs cwd_of"]
    Tabs -->|"evento current-directory-changed"| Follow{"¿«Seguir la ruta<br/>de la terminal» activo?"}
    Follow -->|"no"| Stay["el panel se queda<br/>en la carpeta que se eligió"]
    Follow -->|"sí"| Panel["ExplorerSidebar.svelte"]
    Panel -->|"explorer_follow / list_directory"| Files["explorer/files.rs"]
    Files -->|"sin permiso o ya no existe"| Err["aviso en el panel;<br/>la lista anterior no se borra"]
    Files -->|"contenido"| Panel
    Panel -->|"«Llevar la terminal aquí»: panel_commands.rs explorer_cd"| Kind{"¿qué es la pestaña?"}
    Kind -->|"un REPL"| E1["«La pestaña activa es un intérprete, no una shell»"]
    Kind -->|"una shell"| Reach{"scripts::build_cd_command:<br/>¿se llega a esa carpeta desde este entorno?"}
    Reach -->|"no (p. ej. WSL sin esa unidad)"| E2["«Esa carpeta no se puede alcanzar desde este entorno»"]
    Reach -->|"sí"| Cd["el cd de esa shell (cd /d, Set-Location, cd),<br/>escrito a la vista con write_command"]
    Cd --> Shell
```

Lo cubren las pruebas de Rust de `explorer/files.rs` (nombres seguros, pegar dentro de sí misma, nombres de copia, listar con tope) y `explorer/viewers.rs` (el visor de cada tipo y plataforma), y el recorrido `full` de la etapa de compilar (ver [Pruebas](../desarrollo/pruebas/README.md)). La referencia de cada archivo está en [`ExplorerSidebar.svelte`](../referencia/codigo/src/components/ExplorerSidebar.svelte.md) y [`explorer/files.rs`](../referencia/codigo/src-tauri/src/explorer/files.rs.md).

---

[WTerminal](../../README.md) › [Documentación](../README.md) › [Guía de uso](README.md) › Explorador de archivos
