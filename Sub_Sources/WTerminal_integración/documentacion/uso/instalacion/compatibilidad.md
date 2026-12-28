# WTerminal · Compatibilidad

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## Compatibilidad

Qué funciona dónde, y qué está comprobado de verdad en cada build. «Validado»
quiere decir que pasa por las pruebas E2E de la build sobre una ventana real;
«soportado», que el código lo contempla pero la build de Windows no lo ejecuta.

### 1. Sistemas operativos

| Sistema | Estado | Distribución | Detalle |
|---|---|---|---|
| Windows 11 x64 | **Validado en cada build** | Instalador NSIS y carpeta desempaquetada en ZIP | La VM de la build: Windows 11 IoT Enterprise LTSC 2024 (24H2, compilación 26100), con WSL2 y Ubuntu |
| Windows 10 x64, 1809 o posterior | Soportado | Las mismas | ConPTY existe desde la 1809 y la release lleva su propia `conpty.dll` + `OpenConsole.exe`. WebView2 viene con los Windows 10 al día; si falta, el arranque lo instala (`--install-webview2`) |
| Windows anterior a 10 1809, o de 32 bits | No | — | Sin ConPTY no hay pseudoconsola. Solo hay build x64 |
| Windows en ARM64 | No hay build | — | El código no depende de x64, pero no se compila ni se prueba |
| Linux x64 | Soportado; se valida en Linux nativo, aparte | AppImage (WebKitGTK 2.40 o posterior) | Se llama **LTerminal**. Los gestores de paquetes que entiende son apt, dnf, pacman, zypper, apk, xbps, emerge, eopkg, yum, rpm-ostree y transactional-update, más Homebrew como store de usuario; se eligen por la familia de os-release, no por el nombre de la distro ([Cualquier Linux](../entorno-y-dependencias/cualquier-linux-gestores-permisos-y-solo-lectura.md)). La build y sus E2E se hacen en una máquina Linux real, no en esta VM |
| macOS | No | — | No hay build. Algunas tablas internas ya tienen columna de macOS (`command_not_found.rs`) |

### 2. Runtimes que necesita

| Pieza | Windows | Linux |
|---|---|---|
| Vista | WebView2 (Edge Chromium); lo instala el arranque si falta | WebKitGTK 2.40+ de la distribución |
| JavaScript | ES2023 en las dos | ES2023 |
| Pseudoconsola | ConPTY propia (`conpty.dll` y `OpenConsole.exe` junto al `.exe`) | PTY del sistema (`portable-pty`) |
| Para compilar | Node.js ≥ 22.12, Rust ≥ 1.77, Build Tools de Visual Studio (C++ y SDK) | Node.js ≥ 22.12, Rust ≥ 1.77, desarrollo de WebKitGTK |

### 3. Shells y entornos (Windows)

| Entorno | Se detecta | Integración |
|---|---|---|
| cmd | Siempre (`COMSPEC`, con `/d`) | Banner, alias, marcas de orden OSC 133 (código 9009 para órdenes que no existen), Clink si está instalado |
| Windows PowerShell 5.1 | `powershell.exe` | Banner, alias, marcas con código de salida, PSReadLine |
| PowerShell 7 | `pwsh.exe` | Como la 5.1 |
| Git Bash | Program Files, `%LOCALAPPDATA%\Programs\Git`, junto al `git.exe` del PATH o en la carpeta de programas de WTerminal | Banner, alias, marcas, rutas `/c/…` |
| Nushell | `nu.exe` en el PATH | Modo seguro de REPL: sin alias ni banner inyectados |
| Xonsh y Elvish | `xonsh` o `elvish` en el PATH | Como Nushell |
| Shells de administrador | gsudo (`gsudo:cmd`, `gsudo:powershell`) y NSudo (TrustedInstaller) | Piden UAC o un padre elevado; no se eligen solas |
| WSL 1 y 2 | Cada distro instalada y sus shells (bash, zsh, fish, sh) | Banner, alias, marcas y ble.sh en bash; carpeta traducida a `/mnt/c/…` |
| REPL de lenguajes | Los intérpretes del PATH (y los de cada distro WSL) | Prompt reconocido por lenguaje; ver «Un REPL no es una shell» |
| Docker | Contenedores en marcha e imágenes | Entrar en uno vivo o crear uno efímero |
| Android (ADB) | Un entorno por dispositivo conectado | Shell del dispositivo |
| IA de terminal | Las CLI instaladas y cada modelo de Ollama | Pestaña al ancho visible; chat lateral |

### 4. Herramientas de línea de órdenes

| Herramienta | Shell | Para qué |
|---|---|---|
| Clink | cmd | Sugerencias del historial, colores y edición de línea |
| PSReadLine | PowerShell | Lo mismo en PowerShell (viene con él) |
| ble.sh | bash de WSL y Linux | Lo mismo en bash |
| pyreadline3 | REPL de Python 3.12 o anterior en Windows | Tab, historial y edición |
| gsudo / NSudo | cmd y PowerShell | Elevar en la misma pestaña |

### 5. Idiomas

Español, inglés, francés, alemán, italiano, portugués, rumano, ruso,
ucraniano, polaco, chino, japonés, coreano, hindi y árabe (15). Todos tienen
las mismas claves (lo comprueba `verify-i18n`). La disposición no se invierte
para el árabe: los textos están traducidos, pero la interfaz sigue de
izquierda a derecha.

---

[← conpty.dll](conpty-dll.md) · [Windows portable →](windows-portable.md)
