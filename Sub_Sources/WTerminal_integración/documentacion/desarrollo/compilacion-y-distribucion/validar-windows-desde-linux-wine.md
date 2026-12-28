# WTerminal · Validar Windows desde Linux (Wine)

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 6. Validar Windows desde Linux (Wine)

Para validar la compatibilidad Windows desde Linux:

```bash
linux/build-windows.sh --version 1.0.0 --wine-smoke
```

Esta ruta compila en `src-tauri/target/windows-cross/x86_64-pc-windows-gnu/release/`
por defecto y, al terminar, publica una carpeta portable y un ZIP en la raíz
del proyecto: `release/WTerminal-<versión>/` y
`release/WTerminal-Unpacked-<versión>.zip`. Con `--fast`, ambos quedan
bajo `release/dev/` y llevan el sufijo `-dev`. También actualiza el
`SHA256SUMS.txt` de esa variante. El target conserva la salida técnica y la
caché de Cargo; el paquete limpio para probar o compartir queda en `release/`,
sin tener que rebuscar entre los intermedios. Esta es una compilación GNU x64
útil para compatibilidad y Wine,
no genera el instalador NSIS; la release oficial con MSVC sigue produciéndose
en Windows mediante `windows/build.ps1`. `--skip-checks` y `--no-install`
tienen el mismo sentido que en la build Linux; `--clean` elimina únicamente la
salida Windows cruzada. `LTERMINAL_WINDOWS_TARGET_DIR` permite cambiar esa
carpeta sin compartir locks con otra compilación. `--version X.Y.Z` fija la
versión antes de validar dependencias; si se omite en una consola interactiva,
se pregunta al principio y Enter conserva la versión actual. `--fast` usa el
perfil incremental. `--wine-smoke` ejecuta el smoke headless por defecto;
`LTERMINAL_WINE_GUI_SMOKE=1` solicita el smoke gráfico opcional. `--full-tests`
añade la batería Rust y `--wine-repeats N` repite el smoke (1–10). Las opciones
desconocidas y los valores ausentes se rechazan antes de empezar.
La cross-build usa un job de Cargo por defecto para no agotar la memoria durante
LTO y los tests PE bajo Wine; `CARGO_BUILD_JOBS=2` o superior queda como ajuste
explícito para máquinas con memoria suficiente. La batería PE bajo Wine dispone
de 1800 segundos para incluir una compilación de tests fría; se puede ajustar con
`LTERMINAL_WINE_TEST_TIMEOUT`.

Para hacer la validación cruzada completa desde Linux, incluyendo la batería
Rust compilada como PE Windows y tres arranques aislados bajo Wine:

```bash
linux/build.sh --full-tests --cross-windows
```


---

[← Los builders directos](los-builders-directos.md) · [Validar Linux desde Windows (WSL) →](validar-linux-desde-windows-wsl.md)
