# `linux/build-windows.sh`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `linux/build-windows.sh`

**Lo que dice el propio archivo:**

> Compila la carpeta desempaquetada de Windows desde Linux.
>
> Es una build de compatibilidad x86_64-pc-windows-gnu: sirve para validar la
> aplicación y ejecutar un smoke bajo Wine. La release oficial de Windows debe
> seguir produciéndose en Windows con windows/build.ps1, porque el toolchain
> MSVC y el empaquetado nativo no se pueden validar completamente desde Linux.
> El smoke headless no necesita WebView2 Runtime; el smoke GUI opcional localiza
> automáticamente un prefijo y, si no existe, prepara uno privado persistente
> en la caché del usuario. WINE_SMOKE_PREFIX sigue permitiendo fijarlo.
> También se admite Proton con LTERMINAL_WINE_RUNNER=proton y
> LTERMINAL_PROTON=/ruta/al/proton. Proton usa un compatdata aislado para no
> mezclar su wineserver con una sesión Wine normal.

*Bash · 1029 líneas · lo ejecuta `npm run dist:win:linux`, `npm run dist:win:linux:fast`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `configure_cargo_profile` | función | Se mantiene --release para que la salida cruzada conserve su estructura y los verificadores de PE/runtime sigan encontrando el ejecutable. El perfil rápido solo cambia los ajustes de Cargo; no altera el target Windows ni el empaquetado de recursos. |
| `step` | función | — |
| `ok` | función | — |
| `warn` | función | — |
| `fail` | función | — |
| `backup_version_manifests` | función | — |
| `restore_version_manifests` | función | — |
| `on_exit` | función | — |
| `package_manager` | función | — |
| `run_as_root` | función | — |
| `install_cross_tools` | función | — |
| `install_wine` | función | — |
| `ensure_node_and_rust` | función | — |
| `ensure_zip` | función | — |
| `load_local_signing_material` | función | — |
| `validate_release_signing` | función | — |
| `ensure_mingw` | función | — |
| `ensure_target` | función | — |
| `run_wine_rust_tests` | función | — |
| `webview2_registry_key` | función | — |
| `prefix_has_webview2` | función | — |
| `download_webview2_installer` | función | — |
| `install_webview2_in_prefix` | función | — |
| `prepare_wine_webview2_prefix` | función | — |
| `run_wine_smoke` | función | — |
