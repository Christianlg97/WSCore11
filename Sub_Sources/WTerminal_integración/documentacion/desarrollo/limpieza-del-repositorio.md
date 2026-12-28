# WTerminal · Limpieza del repositorio

[WTerminal](../../README.md) › [Documentación](../README.md) › [Desarrollo](README.md)

## Limpieza del repositorio

Los limpiadores eliminan únicamente salidas reproducibles, artefactos de
auditoría visual, cachés e informes conocidos, incluidos los Markdown que tienen
nombre de informe generado. No tocan documentación mantenida. En `%TEMP%` (o
`/tmp`) solo consideran nombres reservados por LTerminal para backups de versión,
descargas de herramientas, logs de build, Wine, smoke y E2E. Las extracciones
AppImage —que usan un nombre genérico con hash— solo se limpian si contienen el
ejecutable y el desktop de LTerminal; se conservan si algún proceso las está
usando o no se puede comprobar su actividad. No se borran temporales genéricos
de otras aplicaciones. El builder Windows guarda los instaladores temporales en
`winslim-terminal-build-*`, que elimina al terminar o el limpiador recoge si el
proceso se interrumpe. También retiran logs de build en AppData y cachés privadas
de LTerminal. `release/` y todo su contenido están protegidos y nunca se borran.
Por seguridad, la vista previa es el comportamiento predeterminado; el borrado
requiere una opción explícita.

```powershell
powershell -ExecutionPolicy Bypass -File scripts/clean-repository.ps1
powershell -ExecutionPolicy Bypass -File scripts/clean-repository.ps1 -Apply
powershell -ExecutionPolicy Bypass -File scripts/clean-repository.ps1 -Light -Apply
```

```bash
scripts/clean-repository.sh
scripts/clean-repository.sh --apply
scripts/clean-repository.sh --light --apply
```

**Modo ligero** (`-Light` / `--light`): quita solo los restos y conserva
`node_modules`, `target` y los logs de la app, así que el siguiente build sigue
siendo rápido. Su vista previa termina sugiriendo la orden ligera completa
(`-Light -KeepDays N -Apply`); antes sugería solo `-Apply`, que es la limpieza
completa. Restos que recoge:

- logs sueltos de la raíz (`build-*.log`…) y `dist/`;
- las releases anteriores que la build completa aparta en
  `src-tauri/target/dist/release-anterior`;
- las evidencias de `artifacts/` con más de `-KeepDays`/`--keep-days` días (3
  de fábrica);
- los temporales de pruebas con nombre propio (`wterminal-e2e-*`,
  `winslim-terminal-webview2-e2e-*`, `wtools-path-repro*`…) y las sesiones
  `%TEMP%\wterminal\<pid>` de procesos que ya no existen.

En Windows también retira del PATH de usuario las entradas que apuntan a
carpetas que ya no existen dentro de `%TEMP%` o del `release\` del repositorio
(restos de pruebas y de builds anteriores); las demás entradas, aunque no
existan, son del usuario y no se tocan. El PATH se lee y se reescribe sin
expandir, conservando las `%VARIABLES%`. Todo sale en la vista previa antes de
borrar nada.

No usa `git clean`: no borra `.git`, código fuente ni configuraciones locales.
Tampoco atraviesa enlaces simbólicos o junctions: conserva una salida raíz
enlazada y evita borrar logs/cachés a través de carpetas padre enlazadas; dentro
de una carpeta generada, quita el enlace sin tocar su destino.
Los datos de usuario (`settings.json`, scripts, plugins y proyectos) se
conservan; solo se elimina la carpeta `logs` y las sesiones temporales antiguas.
Si Windows mantiene un artefacto abierto, elimina lo que esté libre y termina
con error indicando la ruta exacta que queda por cerrar. Las sesiones temporales
de procesos activos se conservan para no interrumpir una terminal en uso.

### Codificación

El repositorio no usa ANSI. Rust, Svelte, JSON, Bash, Node (`.mjs` incluidos),
tests y archivos de configuración son **UTF-8 sin BOM**. Los `.ps1` y
`.ps1.in` usan **UTF-8 con BOM** para que Windows PowerShell 5 lea correctamente
`ñ`, tildes y el resto de Unicode. Los `.cmd`/`.bat` se mantienen ASCII por
compatibilidad con `cmd.exe`; al abrir una sesión CMD, `init.cmd` activa
`chcp 65001` antes de leer banner y ayuda UTF-8. `npm run check:encoding`
verifica esta política y rechaza ANSI, BOM indebidos o una regresión que vuelva
a degradar Unicode a ASCII.

---

[← Entorno de desarrollo](entorno-de-desarrollo.md) · [Convenciones del código →](convenciones.md)
