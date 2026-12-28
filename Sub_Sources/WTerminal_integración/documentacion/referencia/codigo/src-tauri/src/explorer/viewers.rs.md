# `src-tauri/src/explorer/viewers.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/explorer/viewers.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Selección de visores para abrir un archivo.

**Lo que dice el propio archivo:**

> Qué programa hace falta para abrir un archivo que el sistema no sabe abrir.
>
> Port de `electron/main/fileViewers.js`.
>
> Cuando el sistema no consigue abrir una ruta (no hay ninguna aplicación
> asociada a esa extensión), la app propone instalar un visor adecuado al tipo
> de archivo. La propuesta NO se ejecuta sola: el frontend pide confirmación
> y, al aceptar, el comando se escribe en la terminal visible como cualquier
> otra acción del panel de dependencias.
>
> Los identificadores que salen de aquí son ids de acciones reales del
> catálogo de instalación, de modo que instalar un visor desde el aviso y
> hacerlo desde el panel son exactamente la misma operación.

*Rust · 589 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `platform_key` | función | — |
| `viewer_category_for` | función | — |
| `ViewerSuggestion` | estructura | — |
| `suggest_viewer` | función | Sugerencia para un archivo concreto, o `None` si no hay ninguna que ofrecer (extensión desconocida, o plataforma donde el sistema ya trae visor). |
| `FileManager` | estructura | — |
| `file_managers_for` | función | — |
| `file_manager_by_id` | función | — |
| `InstalledManager` | estructura | — |
| `InstallableManager` | estructura | — |
| `ManagerChoices` | estructura | — |
| `file_manager_choices` | función | Separa los gestores que se pueden usar ya de los que habría que instalar. `is_installed` se inyecta para poder probar esto sin depender de lo que tenga la máquina donde corren las pruebas. |
| `file_manager_for_desktop` | función | — |
| `default_linux_file_manager` | función | Gestor de carpetas predeterminado de Linux. Primero se respeta la asociación XDG real (`inode/directory`) y solo después se usa el escritorio como respaldo. Así Hyprland puede abrir Dolphin aunque su nombre no sea KDE. |
| `open_linux_associated_path` | función | Abre cualquier ruta Linux respetando su asociación XDG. Los fallbacks son herramientas nativas de los escritorios; no se elige un editor concreto ni se altera la asociación predeterminada del usuario. |
| `open_linux_directory` | función | — |

## Relaciones

**Usa:** [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md)

**Lo usan:** [`src-tauri/src/app/commands.rs`](../app/commands.rs.md), [`src-tauri/src/app/panel_commands.rs`](../app/panel_commands.rs.md), [`src-tauri/src/platform/linux/mod.rs`](../platform/linux/mod.rs.md)

## Lo que garantizan sus pruebas

14 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Cada extension cae en su categoria
- Ts es typescript y no un video
- Cada plataforma propone su visor
- La sugerencia apunta a una accion del catalogo
- Linux propone code oss para codigo y texto
- Una extension desconocida no propone nada
- Windows y macos traen su gestor y no se ofrece instalar ninguno
- En linux se separan los instalados de los instalables
- Los gestores sin accion no se ofrecen para instalar
- El escritorio decide que gestor es el natural
- Si el gestor del escritorio no esta instalado no se devuelve
- Un escritorio desconocido o vacio no decide nada
- Se encuentra un gestor por su identificador
- La asociacion xdg de carpeta se reduce a un gestor conocido
