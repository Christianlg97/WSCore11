# `src-tauri/src/updater/self_update.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/updater/self_update.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Validación del árbol y sustitución del binario.

**Lo que dice el propio archivo:**

> Cómo se actualiza la aplicación a sí misma.
>
> Módulo nuevo: la versión Electron no se actualizaba sola. Su release se
> descargaba como la de cualquier otro proyecto anclado, a
> `Documentos/<proyectos>/_releases/…`, y quedaban dos copias sin saber cuál
> era la que se estaba ejecutando.
>
> ## Por qué hay que reiniciar
>
> Windows no deja sobrescribir un `.exe` en marcha, ni un `.dll` cargado. Lo
> que sí deja es RENOMBRARLOS: el archivo abierto sigue vivo bajo su nombre
> nuevo y el sitio queda libre para el archivo nuevo. Sobre eso se construye
> todo lo de aquí:
>
>   1. se copia la versión nueva a `<instalación>/<nombre>.new`, sin tocar
>      nada de lo que hay;
>   2. solo cuando TODAS las copias han ido bien, se hacen los renombrados
>      (`<nombre>` -> `<nombre>.old`, `<nombre>.new` -> `<nombre>`), que son
>      rápidos y no pueden quedarse a medias por falta de disco;
>   3. la app se reinicia; el proceso viejo muere y suelta los `.old`;
>   4. el arranque siguiente los borra.
>
> El orden importa: copiar es lo lento y lo que puede fallar (disco lleno,
> permisos, antivirus), y mientras se copia la instalación sigue entera. Si
> algo falla ahí, se limpia y no ha pasado nada.

*Rust · 1666 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Version` | estructura | Una versión comparable. Se queda con los números y descarta lo demás: `v1.4.3`, `1.4.3` y `1.4.3-beta` dan los mismos tres números. |
| `Version::parse` | función | — |
| `Version::is_newer_than` | función | Compara rellenando con ceros: `1.4` y `1.4.0` son la misma versión. |
| `PackageKind` | enumeración | Cómo se distribuyó la copia que está corriendo, que decide qué adjunto de la release la actualiza. |
| `PackageKind::current` | función | — |
| `PackageKind::is_single_file` | función | El paquete es un único archivo que reemplaza al ejecutable, sin extraer nada. |
| `PackageKind::uses_system_installer` | función | La copia la instaló el sistema (el instalador NSIS, o `dpkg`/`rpm`): se actualiza ejecutando el paquete nuevo con permisos de administrador, no copiando archivos encima de algo que no es de la app. |
| `linux_kind` | función | Cómo se distribuyó una copia Linux. El AppImage lo dice su runtime (`$APPIMAGE`). Un `.deb` o un `.rpm` dejan el binario bajo `/usr` y su gestor lo reclama; a los gestores solo se les pregunta por eso, así una carpeta descomprimida en el home no lanza ningún proceso. Lo demás es la carpeta del `.tar.gz`. |
| `linux_package_command` | función | La orden que instala el paquete nuevo encima del instalado, con `pkexec` (el diálogo de contraseña del escritorio). `apt-get` resuelve las dependencias de un `.deb` local; un `.rpm` va con `dnf`, con `zypper` en openSUSE o, sin ninguno, con `rpm -U`. El paquete ya pasó el SHA-256 del manifiesto firmado, por eso `zypper` puede aceptarlo sin firma GPG propia. `None` si falta `pkexec` o el gestor: entonces se dice qué hacer a mano. |
| `is_installer_copy` | función | La carpeta la creó el instalador NSIS: deja `uninstall.exe` junto al ejecutable. La release desempaquetada y el portable no lo traen. |
| `INSTALLER_UPDATE_ARGS` | constante | Los argumentos del instalador NSIS de Tauri para actualizar sin preguntar: `/P` (pasivo: solo la barra de progreso), `/UPDATE` (conserva la configuración y no reinstala WebView2) y `/R` (vuelve a abrir la app como usuario normal al terminar). |
| `installer_staging` | función | Dónde descarga la copia instalada su instalador o paquete nuevo. No puede ser junto al ejecutable (ni Archivos de programa ni `/usr` se escriben sin ser administrador): es `%LOCALAPPDATA%\WTerminal\update` en Windows y `$XDG_CACHE_HOME/lterminal/update` (o `~/.cache/…`) en Linux. `None` en una build de desarrollo, igual que `install_dir::staging`. |
| `installer_launch_script` | función | La orden que se lanza con UAC para actualizar la copia instalada. Espera a que esta app se cierre antes de abrir el instalador: el de Tauri se niega a seguir (o la cierra a la fuerza) si la encuentra en marcha. |
| `asset_for_platform` | función | El adjunto de una release que corresponde a ESTA copia. |
| `asset_for_package` | función | En Windows la carpeta se distribuye comprimida, el portable como un único `-Portable.exe` y en Linux como AppImage, `.deb`, `.rpm` o `.tar.gz`, así que se busca por el final del nombre. El instalador `-setup.exe` o el código fuente que GitHub añade solo se descartan por no coincidir. En Linux se descartan además los paquetes de otra arquitectura. |
| `UpdateStatus` | estructura | Lo que se sabe del estado de actualización, tal y como lo ve el frontend. |
| `payload_root` | función | La carpeta que de verdad contiene los archivos, dentro de lo extraído. |
| `verify_payload` | función | Comprueba que lo descargado es de verdad esta aplicación antes de tocar nada. Sin esto, un `.zip` equivocado dejaría la instalación llena de archivos ajenos y sin el ejecutable. |
| `validate_payload_tree` | función | Rechaza enlaces y tipos especiales después de extraer. La validación previa de nombres evita traversal; esta segunda barrera evita que un archivo del paquete pueda redirigir la copia hacia fuera del staging. |
| `apply` | función | Aplica la actualización sobre la carpeta de instalación. |
| `cleanup` | función | Borra lo que dejó una actualización anterior. Se llama al arrancar, cuando el proceso que bloqueaba los `.old` ya no existe. |
| `binary_name` | función | El nombre del ejecutable de esta plataforma. |

## Relaciones

**Usa:** [`src-tauri/src/config/install_dir.rs`](../config/install_dir.rs.md), [`src-tauri/src/config/single_file.rs`](../config/single_file.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md)

**Lo usan:** [`src-tauri/src/updater/commands.rs`](commands.rs.md)

## Lo que garantizan sus pruebas

30 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Una version se lee con o sin la uve de delante
- Se compara por numeros y no alfabeticamente
- Una version con menos tramos se completa con ceros
- La misma version no se ofrece como actualizacion
- De una release se elige el adjunto de esta plataforma
- Cada forma de distribucion elige su propio adjunto
- Cada paquete linux elige su adjunto y su arquitectura
- Una copia linux se reconoce por su appimage su gestor o su carpeta
- El paquete linux se instala con pkexec y el gestor que haya
- La copia del instalador se reconoce por su desinstalador
- El instalador se abre cuando la app ha cerrado y en modo pasivo
- El codigo fuente que anade github no se confunde con la aplicacion
- Una release sin adjunto para esta plataforma no devuelve nada
- Se desciende hasta la carpeta que de verdad trae los archivos
- No se sigue un enlace simbolico como raiz del payload
- El archivo descargado no puede acabar junto al ejecutable
- Un paquete sin carpeta intermedia se usa tal cual
- No se toca nada si lo descargado no trae el ejecutable
- Aplicar reemplaza los archivos y aparta los viejos
- El portable de un solo archivo solo reemplaza su ejecutable
- Un portable incompleto no reemplaza al que corre
- No sigue un enlace temporal new que apunta fuera de la instalacion
- No copia por una carpeta de instalacion enlazada hacia fuera
- Un archivo nuevo que no existia se instala sin apartar nada
- No queda ningun archivo a medias cuando todo va bien
- El rollback restituye los archivos anteriores en orden inverso
- El arranque borra lo que dejo la actualizacion anterior
- La limpieza quita respaldos anidados del paquete y conserva archivos ajenos
- La limpieza no sigue carpetas enlazadas fuera de la instalacion
- Limpiar una carpeta sin restos no es un error
