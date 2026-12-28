# `scripts/e2e-environment-probes.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/e2e-environment-probes.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Clasifica entornos/acciones que pueden probarse sin efectos reales.

*JavaScript (Node) · 392 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `probeOutputMarkerRows` | función | Summarize terminal rows without retaining or logging arbitrary user output. |
| `probeOutputContainsMarker` | función | True only when the unique marker appears in output, not just in echoed code. |
| `probeOutputContainsExpectedText` | función | The expected identity must come from executed output, after removing echo. |
| `probeOutputHasResultBeforeMarker` | función | True when an evaluated result appears immediately before its unique marker. |
| `languageIdForEnvironment` | función | — |
| `elevationIsSilent` | función | 14-12, Romen: «ejecuta el runner elevado, no va a pedir UAC». WTerminal se prueba sin elevar y sus shells de administrador (gsudo, y NSudo, que pasa por gsudo) se elevan al abrirse. Solo hay ventana de UAC que nadie puede aceptar si Windows la enseña: el usuario es administrador y elevar pregunta (`ConsentPromptBehaviorAdmin` distinto de 0 con UAC encendido). En el equipo de pruebas no pregunta, así que se prueban. |
| `environmentProbe` | función | — |
| `safeEnvironmentMarker` | función | — |
| `parseWslDistroList` | función | Convierte la salida que `wsl.exe --list --quiet` devuelve en Windows a nombres de distribuciones. Es UTF-16LE, salvo con `WSL_UTF8=1` en el entorno: entonces es UTF-8 y leída como UTF-16 salían caracteres CJK que no coincidían con ninguna distro. Igual que `decode_wsl_output` del backend, si en UTF-16 no hay ninguna letra ASCII se lee como UTF-8. WSL no abre shells en sus distros internas de Docker Desktop, así que se excluyen igual que en el backend. |
| `wineProbeSkipReason` | función | Wine cannot create its fixed-address mappings on the legacy WSL1 kernel. |
| `shouldUseWsl1X11Capture` | función | Use X11's native capture for WSL1/Xvfb, where WebKitWebDriver can hang on wide xterm canvases. |
| `quotePosixShellArgument` | función | Quote one argument for POSIX shells used by the E2E fixture runner. |
| `posixPrintfLinesScript` | función | Build a POSIX fixture that emits each marker on its own PTY output line. |
| `optionalEnvironmentProbe` | función | 06-12, Romen: «añade los omitidos, aunque la ganancia sea poca, indica que son opcionales, y el coste». Lo que el recorrido completo omite y la suite opcional `entornos-opcionales` abre igualmente. Nunca escribe credenciales ni contesta a un inicio de sesión: abre el entorno, mira que arranca y lo que enseña, y lo cierra. `null`: no es de los omitidos (o no se abre ni aquí: un móvil real con ADB). - `command` + `expect`: se escribe la orden y su salida (no el eco) tiene que casar con `expect`; - sin `command`: basta con que enseñe algo (`expect`, si lo hay, o cualquier texto) sin colgarse ni cerrarse. |

## Relaciones

**Lo usan:** [`scripts/test-e2e-environment-probes.mjs`](test-e2e-environment-probes.mjs.md), [`tests/e2e/smoke.mjs`](../tests/e2e/smoke.mjs.md)
