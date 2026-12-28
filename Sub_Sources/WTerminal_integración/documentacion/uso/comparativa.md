# WTerminal · Comparativa con Alacritty y WezTerm

[WTerminal](../../README.md) › [Documentación](../README.md) › [Guía de uso](README.md)

## Comparativa con Alacritty y WezTerm

Alacritty y WezTerm se estudiaron leyendo su código y su documentación (no se
ejecutaron sus binarios) para decidir qué ideas encajan en WTerminal y cuáles
no. Las cifras no comparan calidad ni rendimiento: WezTerm es un producto mucho
mayor (unos 1.850 archivos y 450 de Rust frente a los 340 y 88 de Alacritty), y
su tamaño explica parte de sus funciones pero también el coste de adoptar sus
modelos.

- **Alacritty** separa el emulador (`alacritty_terminal`: rejilla, historial y
  bucle de la PTY) de la ventana, la entrada y la configuración TOML. No tiene
  pestañas ni divisiones (recomienda un multiplexor externo); sí modo vi,
  búsqueda, selección semántica, *hints* por expresiones regulares y URLs. Sus
  fixtures de rejilla (`alacritty_terminal/tests/ref`) son el modelo de pruebas
  deterministas de VT, reflow, scroll y borrado.
- **WezTerm** separa escapes (`termwiz`), estado del terminal, procesos (`pty`),
  multiplexor (`mux`: pestañas, paneles, dominios locales, WSL, SSH y TLS) y la
  interfaz. Su configuración es Lua y se recarga sola; usa OSC 7 (cwd), OSC 133
  (zonas de prompt, entrada y salida) y OSC 1337 (variables de usuario).

| Capacidad | Alacritty | WezTerm | WTerminal | Decisión |
|---|---|---|---|---|
| PTY ConPTY/Unix | Bucle propio | `pty` multiplataforma | `portable-pty` y ConPTY propio | Mantener la API de WTerminal; comparar invariantes, no portar bucles |
| Reflow y scrollback | Rejilla y fixtures | Superficie estable | xterm.js con la rejilla igual a ConPTY | Verificado con salida larga, clear, resize, divisiones y scrollback |
| Búsqueda en el historial | Sí | Sí, incremental y regex | `@xterm/addon-search` (`Ctrl+Shift+F`) | Regex y búsquedas guardadas, más adelante |
| Borrado explícito del historial | Sí | Sí | Parcial: `clear` interno | Separar «limpiar» de «borrar historial» |
| cwd por OSC 7 | Sí | Sí | Sí, y además prompts de cmd, PowerShell, WSL, MSYS, Wine, Docker y Starship | — |
| Zonas OSC 133 | No | Sí | Parser pasivo (`terminal/semantic_zones.rs`) | Usarlas para seleccionar salidas solo cuando el flujo esté verificado; nunca cambiar lo que recibe la shell |
| Variables OSC 1337 | No | Sí | No | Pospuesto hasta tener un modelo de seguridad y un uso concreto |
| Selección por línea o bloque | Sí | Sí | Selección de xterm y menú contextual | Tras estabilizar el scroll |
| Enlaces y *hints* | Regex y URLs | Hipervínculos y *quick select* | URL `http`/`https`/`file://` (`@xterm/addon-web-links`) e hipervínculos OSC 8 con Ctrl+clic, confirmación opcional con el destino a la vista y validación en Rust (`terminal/links.rs`); un `file:` solo se muestra en su carpeta | Hecho. Sin *hints* por teclado ni *quick select*, y sin detectar rutas sueltas (subrayarían cada prompt de cmd y PowerShell); nunca se abre texto arbitrario |
| Modo vi / copia | Sí | Sí | No | No se porta el modo vi completo |
| Atajos editables | Configuración declarativa | Tablas de teclas | Sí, con grabación en Ajustes | — |
| Paleta de comandos | No | Sí | Sí (`Ctrl+Shift+P`, editable): paneles, buscar, limpiar, pestañas y división, entornos y REPL, tema, fuente e idioma, comandos `:` y acciones fijadas de LTools, con búsqueda sin tildes y manejo completo con teclado | Hecho sin lenguaje de configuración: cada entrada reutiliza el manejador de su atajo, botón o comando, y lo que va a la terminal se teclea por la ruta normal para no separar xterm de ConPTY |
| Configuración externa | TOML e IPC | Lua con recarga | Preferencias en Ajustes y «Exportar/Importar perfil» | Sin recarga automática de un archivo externo |
| Pestañas y divisiones | Ventanas, sin multiplexor | Multiplexor y dominios remotos | Pestañas y hasta 4 paneles locales | Mantener el modelo local; sin multiplexor SSH |
| WSL, contenedores y otros sistemas | Externo | Dominios integrados (WSL, SSH, TLS) | Entornos detectados: distros WSL, contenedores Docker, móviles por ADB y cmd de Wine | Mantener la integración de entornos; sin dominios remotos |
| Imágenes en línea | No | iTerm2, Kitty y Sixel | Sixel, ajustado a la caja que reserva ConPTY | iTerm2 desactivado: ConPTY no lo sigue |
| Sugerencias y colores de la línea de órdenes | De la shell | De la shell | Integra Clink, PSReadLine, ble.sh y los plugins de zsh, configurables en Ajustes | — |
| Herramientas, IA y modelos locales | Fuera del producto | Fuera del producto | Núcleo diferencial: catálogo, detección, CLIs de IA y Ollama | Mejorar evidencia, alcance y caché |
| Pruebas | Fixtures VT | Tests por crate | Unitarias, contratos y E2E visual con capturas y vídeo | Añadir fixtures de secuencias |

Qué no se porta, y por qué:

- El renderer OpenGL/winit de Alacritty: WTerminal usa Tauri, WebView2 y
  xterm.js.
- El multiplexor remoto de WezTerm (dominios SSH/TLS, demonio y protocolo
  persistente): es otro producto, no una mejora de la PTY local.
- La configuración Lua y la recarga automática sin un modelo de permisos y de
  migración de preferencias.
- Cualquier cambio que esconda el desbordamiento horizontal o convierta texto en
  saltos de línea solo para que una captura parezca correcta.
- Reintentos de detección que lancen WinGet o Chocolatey cada vez que se abre un
  panel: el refresco es explícito y la caché se reutiliza.

Con los tres proyectos, compilar, probar, empaquetar y publicar son pasos
separados. En WTerminal, `-Fast` es una build de desarrollo y no valida una
release: la validación completa es `-ReleaseValidation`, que usa el binario
recién generado (ver [Compilación y distribución](../desarrollo/compilacion-y-distribucion/README.md#compilación-y-distribución)).

---

[← Problemas conocidos](problemas-conocidos/README.md)
