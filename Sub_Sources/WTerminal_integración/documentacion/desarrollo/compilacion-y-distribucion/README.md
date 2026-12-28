# WTerminal · Compilación y distribución

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › Compilación y distribución

> El menú de build, los builders, la firma, la validación cruzada, las releases y qué produce cada build.

## Compilación y distribución

## Contenido

| Página | De qué trata |
|---|---|
| [El menú de `build-tools/`](el-menu-de-build-tools.md) | Para no tener que recordar las combinaciones de argumentos, el punto de entrada recomendado es el menú de `build-tools/`: |
| [Permisos de administrador al arrancar](permisos-de-administrador-al-arrancar.md) | En Windows, WTerminal arranca **sin** permisos de administrador y no escribe por su cuenta la marca de compatibilidad `RUNASADMIN`. |
| [WTerminal en el `PATH`](wterminal-en-el-path.md) | En el primer inicio, WTerminal se añade automáticamente al `PATH` del usuario para poder invocarse como `wterminal`. |
| [Firma de los commits de Git](firma-de-los-commits-de-git.md) | La firma de commits Git es independiente de la compilación y de la firma Ed25519 de las releases. |
| [Los builders directos](los-builders-directos.md) | Los menús llaman a los builders mantenidos que siguen debajo de `linux/` y `windows/`; esos puntos directos se conservan para CI y automatización avanzada. |
| [Validar Windows desde Linux (Wine)](validar-windows-desde-linux-wine.md) | Para validar la compatibilidad Windows desde Linux: |
| [Validar Linux desde Windows (WSL)](validar-linux-desde-windows-wsl.md) | En Windows, `-CrossLinux` utiliza WSL. |
| [Argumentos y combinaciones](argumentos-y-combinaciones.md) | Argumentos: |
| [La batería ampliada, y los fallos que no paran la release](la-bateria-ampliada-y-los-fallos-que-no-paran-la-release.md) | En Windows, la batería ampliada se ejecuta automáticamente tanto en modo interactivo como no interactivo; solo `-NoExtendedTests` la omite. |
| [Niveles de validación (Windows)](niveles-de-validacion-windows.md) | Todas las pruebas E2E salen de un catálogo único, `tests/e2e/suites.mjs`, y pasan por el mismo ejecutor, `scripts/run-e2e-suite.mjs`, que deja un resumen… |
| [Resumen al final de la build](resumen-al-final-de-la-build.md) | `windows/build.ps1` termina con **Resumen de la build** (`Write-BuildSummary`): |
| [Qué produce cada build](que-produce-cada-build.md) | En Windows, `release/` contiene **exactamente lo que se sube a GitHub**: |
| [Seguridad de las releases](seguridad-de-las-releases.md) | Las actualizaciones exigen `SHA256SUMS.txt`, la firma Ed25519 detached `SHA256SUMS.txt.sig` y una segunda firma OpenSSH/SSHSIG `SHA256SUMS.txt.sshsig`. |
| [Publicar una release](publicar-una-release.md) | Windows y Linux salen **juntos**, en una sola release con un solo `SHA256SUMS.txt`: |
| [Comprobaciones que hacen los scripts, y por qué](comprobaciones-que-hacen-los-scripts-y-por-que.md) |  |
