# WTerminal · Privacidad y red

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Configuración](README.md)

## 11. Privacidad y red

WTerminal no envía telemetría. Lo único que hace por su cuenta contra la red
o contra el sistema al arrancar tiene su propia opción en Ajustes ›
Aplicación › **Privacidad y red** (`data-testid="settings-privacy-network"`),
porque cada comportamiento automático de la app se tiene que poder apagar:

| Opción | Clave | De fábrica | Qué hace al apagarla |
|---|---|---|---|
| Buscar actualizaciones de WTerminal al arrancar | `checkUpdatesOnStartup` | `true` | `update_check_on_startup` no consulta GitHub: no hay aviso de versión nueva. Ajustes y el panel de Dependencias pueden seguir buscándola a mano |
| Buscar actualizaciones de programas al arrancar | `checkPackageUpdatesOnStartup` | `true` | `package_updates_check` no pregunta a ningún origen (WinGet, Microsoft Store, Chocolatey, Scoop, npm, pip, rustup, cargo, el gestor de la distribución, AUR, Flatpak, Snap, Homebrew o la Mac App Store; ver [Avisos, 12.8](avisos.md)) y lo deja en el log; en Dependencias se sigue pudiendo actualizar |
| Avisar de versiones nuevas de tus proyectos de GitHub | `checkProjectUpdatesOnStartup` | `true` | `projects_updates_check` no pregunta a GitHub por las releases que descargaste ni hace `git ls-remote` en tus clones (ver [Releases](../proyectos-y-github/releases.md)) |
| Si falta WebView2 (solo Windows) | `webview2Missing` | `ask` | `ask` pregunta antes de descargar nada, `download` lo descarga de Microsoft sin preguntar y `never` solo usa un instalador local (ver [WebView2: si falta el runtime](../instalacion/webview2-si-falta-el-runtime.md#8-webview2-si-falta-el-runtime)) |

Lo demás que toca la red lo pide siempre el usuario: clonar o explorar en
GitHub, instalar desde Dependencias, descargar modelos o abrir enlaces. El
modo de bajo consumo (`lowPowerMode`) además retrasa dos minutos la consulta de
actualizaciones de programas.

---

[← Si el entorno inicial ya no existe](si-el-entorno-inicial-ya-no-existe.md) · [Avisos →](avisos.md)
