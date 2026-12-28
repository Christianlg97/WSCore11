# WTerminal · Argumentos y combinaciones

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 8. Argumentos y combinaciones

Argumentos: `-Clean`/`--clean` borra `node_modules` y `target` antes,
`-SkipChecks`/`--skip-checks` salta todas las comprobaciones, incluidas las que
Tauri dispara dentro de `prebuild`, `-NoRun`/`--no-run` no lanza la app al
terminar. Si Windows no tiene DNS o acceso temporal a Internet, usa
`-AllowOfflineChecks`: convierte en avisos los enlaces, fuentes externas,
catálogo WinGet y registros externos, pero conserva
`svelte-check`, clippy y las pruebas Rust. La batería completa se ejecuta por
defecto; `-FullTests` en Windows o `--full-tests`/`--extended-tests` en Linux
la fuerzan explícitamente. Linux intenta instalar automáticamente el driver
nativo de WebKitGTK si falta; `--no-install` impide instalaciones automáticas.
En Windows, `-FullTests` ejecuta toda la batería y exige que las
herramientas instaladas respondan, pero conserva como diagnóstico las opcionales
que falten; `-StrictTests` convierte también esas ausencias en fallo. La build Linux ejecuta por defecto la batería ampliada y prepara
automáticamente `dash`, PostgreSQL cliente, Fortran y Bottles (Flatpak); usa
`--no-extended-tests` para una compilación rápida o `--no-install` para impedir
instalaciones automáticas. En Arch/CachyOS instala solo esos paquetes y no
actualiza todo el sistema; `LTERMINAL_ALLOW_SYSTEM_UPGRADE=1` habilita la
actualización completa de `pacman` de forma explícita.

Los tres lanzadores rechazan opciones desconocidas y valores ausentes antes de
instalar dependencias. En Windows tampoco se permiten combinaciones
contradictorias como `-Installer` con `-NoInstaller` o
`-FullTests`/`-StrictTests` con `-NoExtendedTests`; en Linux,
`--full-tests`/`--extended-tests` y `--no-extended-tests` siguen la misma regla.

---

[← Validar Linux desde Windows (WSL)](validar-linux-desde-windows-wsl.md) · [La batería ampliada, y los fallos que no paran la release →](la-bateria-ampliada-y-los-fallos-que-no-paran-la-release.md)
