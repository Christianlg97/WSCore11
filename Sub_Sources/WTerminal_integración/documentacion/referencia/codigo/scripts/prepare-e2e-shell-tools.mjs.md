# `scripts/prepare-e2e-shell-tools.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/prepare-e2e-shell-tools.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Solo para `E2E_SHELL_ASSIST_ONLY`: descarga a `artifacts/e2e-tools` (ignorado por git) Clink portable y el PSReadLine actual con versión y SHA-256 fijados, comprueba la firma de Microsoft de PSReadLine y los reutiliza; el smoke los pone delante en `PATH` y `PSModulePath`. No instala nada.

**Lo que dice el propio archivo:**

> Herramientas de línea de órdenes que usa SOLO el E2E de sugerencias y
> colores (`E2E_SHELL_ASSIST_ONLY`): Clink portable para cmd y el PSReadLine
> actual para Windows PowerShell 5.1, que trae la 2.0 sin predicciones. Se
> descargan con versión y SHA-256 fijados a `artifacts/e2e-tools` (ignorado
> por git) y se reutilizan: no se instala nada ni se toca el perfil del
> usuario. El smoke las pone delante en PATH y PSModulePath del proceso.
>
> Para bash en WSL descarga además ble.sh (la misma versión fijada que ofrece
> el catálogo) y lo instala en el `/tmp` de la distro de pruebas, nunca en su
> carpeta personal; el smoke pasa esa ruta a la app con
> `LTERMINAL_E2E_BLESH_PATH`, que solo se acepta en modo E2E.

*JavaScript (Node) · 235 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `CLINK` | constante | — |
| `PSREADLINE` | constante | — |
| `BLESH` | constante | Igual que `BLESH_URL`/`BLESH_SHA256` de `packages/actions.rs`. |
| `E2E_BLESH_PREFIX` | constante | Carpeta de la distro donde el E2E instala ble.sh (`--install` crea `blesh/`). `/var/tmp` y no `/tmp`: con systemd (Ubuntu 26.04) `/tmp` es tmpfs y se vacía cada vez que la instancia de la distro se detiene por inactividad, así que ble.sh desaparecía entre la preparación y la pestaña de bash. |
| `DEFAULT_TOOLS_DIR` | constante | — |
| `prepareShellTools` | función | Prepara (o reutiliza) las herramientas y devuelve sus carpetas. |
| `BLESH_REQUIRED_COMMANDS` | constante | Órdenes que ble.sh exige al cargarse: igual que `BLESH_REQUIRED_COMMANDS` de `packages/actions.rs`. Sin alguna, `ble.sh --install` no termina: en la build 22, FedoraLinux-44 (sin awk) agotó el plazo y tumbó la suite. |
| `WSL_PROBE_SCRIPT` | constante | Lo que el E2E necesita en la distro: bash, las órdenes de ble.sh y algo con que extraer el .tar.xz. Imprime `ok` o `falta: …`. |
| `prepareWslBashWithBlesh` | función | Distro WSL para el E2E de bash, con ble.sh ya instalado en ella: la pedida, Ubuntu si existe y luego las demás. La pedida y Ubuntu se reintentan ante un fallo pasajero de WSL; una distro a la que le falta algo, o donde ble.sh no se instala, cede el turno a la siguiente. `null` si no hay WSL o ninguna sirve. `deps` sustituye a WSL en los tests. |
| `prepareBleshInWsl` | función | Instala ble.sh en el `/tmp` de la distro y devuelve la ruta de su `ble.sh` dentro de ella. Se reinstala en cada ejecución (es local y tarda un segundo): `/tmp` de WSL se vacía al reiniciar la distro. |

## Relaciones

**Usa:** [`tests/e2e/powershell-env.mjs`](../tests/e2e/powershell-env.mjs.md)

**Lo usan:** [`scripts/test-e2e-shell-tools.mjs`](test-e2e-shell-tools.mjs.md), [`tests/e2e/smoke.mjs`](../tests/e2e/smoke.mjs.md)
