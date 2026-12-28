# WTerminal · Cómo se agrupan los entornos

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entornos y shells](README.md)

## 1. Cómo se agrupan los entornos

El selector agrupa los entornos por familia:

| Grupo | Contenido |
|---|---|
| Shells del sistema | cmd, PowerShell, PowerShell 7, Git Bash, Nushell, Xonsh, Elvish, bash, zsh, fish, sh, distribuciones WSL y sus shells, `cmd.exe · Wine` |
| Lenguajes · intérprete interactivo | REPL detectados bajo demanda: Python, Node.js, Ruby, Java, PHP, Lua, R, Groovy, Deno, Bun, Perl, Julia, C#/F#, Haskell, Scala, Clojure, Elixir, Erlang, OCaml, Racket, Forth y Rust mediante evcxr |
| Docker · contenedores en ejecución | Entrar en un contenedor vivo |
| Docker · imágenes | Crear un contenedor nuevo y efímero |
| Android (ADB) | Un entorno por dispositivo conectado |
| Inteligencia artificial | Claude Code, Gemini CLI, Codex CLI, GitHub Copilot CLI, Qwen Code, opencode, aider, Amp, Crush, Continue CLI (`cn`), Grok CLI, AIChat, mods, llm (en modo `chat`) y ShellGPT (`sgpt --repl`) si están instalados, y un chat por cada modelo local de Ollama. Claude Code se detecta también fuera del PATH: instalador nativo (`~/.local/bin`), npm y la CLI que trae la app de escritorio de Claude (`%APPDATA%\Claude\claude-code\<versión>\<hash>\claude.exe`, la versión más alta) |

**Dónde se busca Git Bash** (`environments::find_git_bash`): primero en
`Program Files\Git` y `%LOCALAPPDATA%\Programs\Git`. Si no está, junto al
`git.exe` del PATH (`<raíz>\cmd`, `<raíz>\bin`, `<raíz>\mingw64\bin` o
`<raíz>\ucrt64\bin`, el de Git for Windows 2.56) y en la
carpeta de programas de WTerminal (`WTERMINAL_PROGRAMS\Git.Git`), que es donde
lo deja el catálogo de Dependencias con la carpeta propia activa. Solo vale una
carpeta que sea de Git for Windows de verdad (con `git-bash.exe` o
`cmd\git.exe`): el `git.exe` de MSYS2 no convierte su bash en Git Bash. Hasta
el 04-12 solo se miraban las dos primeras, y un Git instalado desde la propia
app no salía en el selector.

**La primera tecla tras cambiar el tamaño** (`pty::PtySession::spare_first_key`):
el runtime de MSYS2 y Cygwin (visto en la 3.6.12, la que trae Git Bash) se come
1 de cada 3 veces la primera tecla que se escribe después de redimensionar la
ventana, en cualquier terminal: `clear` llega como `lear`. WTerminal lo evita
en esas shells: antes de esa tecla manda otro aviso de tamaño (una fila más y
vuelta), que es lo que el runtime descarta. La tecla espera como mucho 130 ms y
solo la primera vez tras cada cambio. No cubre un `bash` abierto a mano desde
una pestaña de cmd o PowerShell.

**Nushell, Xonsh y Elvish en Windows:** si están en el PATH salen con su nombre,
igual que en Linux: se abren en el modo seguro de REPL (sin alias inyectados,
porque su sintaxis es propia) y no se eligen solas como entorno de fábrica.

---

[El inventario detallado →](el-inventario-detallado.md)
