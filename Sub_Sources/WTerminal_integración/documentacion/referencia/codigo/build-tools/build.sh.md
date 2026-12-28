# `build-tools/build.sh`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `build-tools/build.sh`

*Bash · 497 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `pause_menu` | función | — |
| `run_action` | función | — |
| `ask_yes_no` | función | — |
| `run_linux_build` | función | — |
| `run_windows_cross_build` | función | — |
| `development_menu` | función | — |
| `run_debug_build` | función | 22-11 (Romen: «usa y mejora mis scripts, con builds por pasos y opciones»). La versión de depuración sin pruebas: la más rápida para probar a mano. |
| `run_targeted_tests` | función | Pruebas dirigidas con la compilación rápida (scripts/dev-test.mjs). |
| `build_menu` | función | — |
| `tests_menu` | función | — |
| `clean_menu` | función | — |
| `read_default` | función | — |
| `read_option` | función | read_option «título» opción1 opción2… → número elegido (1 por defecto). |
| `build_memory_dir` | función | — |
| `get_build_memory` | función | — |
| `set_build_memory` | función | — |
| `read_signing_choice` | función | Paso «firma»: deja en SIGN_KEYS la carpeta de claves o vacío. |
| `read_copy_choice` | función | Paso «copia»: deja en COPY_DIR la carpeta destino o vacío. |
| `copy_build_output` | función | — |
| `read_devtest_tests` | función | Pruebas tras compilar con dev-test: deja los argumentos en DEVTEST_TESTS. |
| `native_build_wizard` | función | — |
| `cross_build_menu` | función | — |
| `test_build_menu` | función | — |
| `sign_menu` | función | — |
