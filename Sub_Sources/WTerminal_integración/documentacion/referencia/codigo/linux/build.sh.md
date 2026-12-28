# `linux/build.sh`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `linux/build.sh`

**Lo que dice el propio archivo:**

> Build de LTerminal (Tauri 2 + Rust) para Linux.
>
> Produce UNA sola cosa: el AppImage. Sin .deb, sin .rpm, sin carpeta
> desempaquetada y sin accesos directos; la descripción mantenida está en
> documentacion/desarrollo/compilacion-y-distribucion/.
>
> Requisitos: Node.js >= 22.12, el toolchain de Rust y las bibliotecas de
> desarrollo de WebKitGTK. Los nombres de los paquetes cambian según la
> distribución, así que si falta algo se dice cuál es y cómo se llama aquí.
>
> Antes de dar por ausente una herramienta se busca donde la deja su instalador
> (rustup en ~/.cargo, nvm/fnm/volta/asdf para node): "no está en el PATH" y "no
> está instalado" son cosas distintas, y la primera se arregla sola.

*Bash · 2235 líneas · lo ejecuta `npm run dist:linux`, `npm run dist:linux:fast`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `post_build_issue` | función | — |
| `ask_build_choice` | función | — |
| `configure_interactive_options` | función | — |
| `configure_cargo_profile` | función | Tauri invoca Cargo internamente y necesita seguir viendo el perfil release para conservar sus rutas de bundling. Cargo permite ajustar ese perfil por entorno, así que el modo rápido no necesita una segunda configuración Tauri ni crea un target/release alternativo que luego el empaquetador no encuentre. |
| `step` | función | — |
| `ok` | función | — |
| `warn` | función | — |
| `err` | función | — |
| `load_local_signing_material` | función | Las builds locales cargan automáticamente el material de firma fuera del repositorio. CI conserva la precedencia de sus secretos y no usa el HOME del runner como fallback. Las rutas se pueden cambiar explícitamente para una máquina que guarde las claves en otra ubicación. |
| `graphical_session_available` | función | Tener DISPLAY o WAYLAND_DISPLAY definido no garantiza que esta shell pueda hablar con el servidor gráfico. En contenedores y sesiones remotas las variables suelen heredarse, pero GTK falla después con un panic poco útil. Cuando hay una sonda disponible, valida el acceso antes de arrancar la app o el E2E y deja un diagnóstico accionable. |
| `start_private_xvfb` | función | — |
| `cleanup_private_xvfb` | función | — |
| `restore_node_modules` | función | Linux y Windows comparten el checkout cuando la build se ejecuta desde WSL, pero npm solo instala la dependencia nativa de Tauri correspondiente al sistema actual. Un `npm ci` Linux puede por tanto borrar el CLI Windows del árbol que usa la siguiente build nativa. Si detectamos ese caso, apartamos temporalmente el árbol existente y lo restauramos al salir (también ante un error); la build Linux trabaja con un node_modules limpio y el host conserva sus binarios. |
| `backup_version_manifests` | función | — |
| `restore_version_manifests` | función | — |
| `cleanup_smoke_process` | función | El smoke de arranque crea una aplicación real para verificar WebKit, IPC y la primera PTY. AppImage puede delegar en un proceso nativo después de extraer sus archivos, por lo que matar solo el PID del lanzador deja una ventana huérfana abierta. Se ejecuta en una sesión/proceso propio y se limpia siempre al salir de la build, incluso si falla una comprobación posterior. |
| `smoke_log_ready` | función | — |
| `on_error` | función | — |
| `on_exit` | función | Cerrar primero cualquier AppImage/WebKit de smoke o E2E. En WSL el checkout vive en /mnt/c y un proceso hijo mantiene abiertos ficheros de node_modules; intentar restaurarlo antes de liberar esos handles produce EACCES y oculta el resultado real de la prueba. |
| `add_to_path` | función | rustup, nvm y compañía instalan en el HOME y dejan el PATH preparado en un perfil de shell. Eso no sirve en una terminal que ya estaba abierta antes de instalarlos, ni en un script lanzado desde el gestor de archivos: el comando está en el disco pero `command -v` no lo ve. Antes de dar por ausente una herramienta se mira donde su instalador la deja. |
| `recover_tool` | función | — |
| `run_as_root` | función | — |
| `wait_for_pacman_lock` | función | Evita que una actualización de la distribución o una instalación iniciada desde la app compitan con esta build. Nunca elimina el lock: si no hay un proceso que lo posea, el usuario debe revisar y retirar el resto manualmente. |
| `pacman_install` | función | Una build no debe convertir la instalación de tres herramientas de prueba en una actualización completa de CachyOS/Arch. `-Syu` puede descargar y revisar cientos de paquetes y dejar la build aparentemente detenida durante mucho tiempo. Por defecto se instalan solo los objetivos solicitados; quien quiera actualizar todo el sistema antes puede hacerlo fuera de la build o habilitar explícitamente esta ruta con LTERMINAL_ALLOW_SYSTEM_UPGRADE=1. |
| `package_manager` | función | — |
| `install_system_dependencies` | función | — |
| `flatpak_app_installed` | función | — |
| `install_extended_test_tools` | función | Herramientas mínimas de la batería ampliada. No intenta instalar los cientos de lenguajes y frameworks del catálogo: solo prepara lo que exercise-host.sh prueba de forma determinista y que no forma parte del toolchain de Tauri. |
| `find_native_e2e_driver` | función | WebKitGTK y WebKitWebDriver son paquetes distintos. En algunas distribuciones el paquete de desarrollo trae la biblioteca pero elimina el ejecutable del driver, así que no basta con comprobar que WebKitGTK esté instalado. La ruta explícita permite usar un driver compatible descargado por el administrador del sistema o generado desde el mismo WebKitGTK, sin copiar binarios ajenos silenciosamente a la release. |
| `install_e2e_driver` | función | — |
| `ensure_download_tools` | función | — |
| `install_node_22` | función | — |
| `install_rust_toolchain` | función | — |
| `ensure_rust_components` | función | — |
| `has_ibus_runtime` | función | El plugin GTK de linuxdeploy analiza los módulos de entrada de GTK para incluirlos en el AppImage. Si IBus está instalado parcialmente (o falta su biblioteca de ejecución), linuxdeploy llega a compilar todo Rust y falla en el último paso con `im-ibus.so: libibus-1.0.so.5: cannot open`. Detectarlo aquí permite instalar el paquete correcto antes de gastar varios minutos de compilación. |
| `get_json_value` | función | Función para extraer valores JSON con node |
| `check_path` | función | Función para verificar que una ruta (relativa o absoluta) existe |
| `is_lterminal_running` | función | — |
| `assert_writable_directory` | función | `npm ci` borra y recrea enlaces en `.bin`. Comprobar la escritura antes da una solución clara cuando una ejecución anterior con sudo dejó esos enlaces a nombre de root/nobody, en vez de caer al genérico error EACCES de npm. |
| `dependencies_ready` | función | No destruir un árbol sano: `npm ci` borra node_modules antes de reconstruirlo y puede dejar un binario nativo de esbuild a medio instalar si la build se interrumpe o el sistema de archivos rechaza el reemplazo. Si faltan las piezas mínimas sí se instala de forma reproducible desde el lock. |
| `linux_native_dependencies_ready` | función | `node_modules` puede haberse creado en Windows y reutilizarse desde WSL (ambos comparten el árbol del proyecto). Los ejecutables JS parecen sanos, pero Rollup y esbuild cargan paquetes opcionales específicos de la plataforma; si faltan, svelte-check solo revela el problema bastante más tarde. Detectar aquí la pareja nativa obliga a `npm ci` a reconstruirla antes de empezar los checks o Cargo. |
