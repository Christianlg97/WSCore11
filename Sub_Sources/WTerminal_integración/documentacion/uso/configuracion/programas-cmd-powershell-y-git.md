# WTerminal · Programas (cmd, PowerShell, Git y más)

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Configuración](README.md)

## 14. Programas (cmd, PowerShell, Git y más)

Desde el 22-11 Ajustes tiene la pestaña **Programas**: ajustes de los
programas que se usan en la terminal, no de la terminal. Romen: «se podrían
añadir ajustes para las aplicaciones de la terminal y no solo para la
terminal».

### 14.1 Qué hay

Son 29 programas y 259 ajustes. Solo salen los programas instalados.

| Programa | Ajustes | Dónde se guarda |
|---|---|---|
| Símbolo del sistema (cmd) | Texto del prompt · Expansión retardada de variables · Extensiones de órdenes · Cómo lista dir · Al copiar encima de un archivo | Variables `PROMPT`, `DIRCMD` y `COPYCMD`, y `HKCU\Software\Microsoft\Command Processor` |
| Windows PowerShell 5 | Modo de edición de la línea · No repetir órdenes en el historial · Tamaño del historial · Pitido · Salida en UTF-8 · Perfil .ps1 de WTerminal (Open-WTerminal) · Tecla Tab · Buscar en el historial con ↑ y ↓ · Cursor al final al traer una orden · Cuándo guarda el historial · Ayuda de cada opción al completar · Sugerencias de PSReadLine · Cómo se ven las sugerencias · Sin barras de progreso | Bloque «WTerminal» al final de `Documentos\WindowsPowerShell\profile.ps1` |
| PowerShell 7 | Modo de edición de la línea · No repetir órdenes en el historial · Tamaño del historial · Pitido · Salida en UTF-8 · Perfil .ps1 de WTerminal (Open-WTerminal) · Tecla Tab · Buscar en el historial con ↑ y ↓ · Cursor al final al traer una orden · Cuándo guarda el historial · Ayuda de cada opción al completar · Sugerencias de PSReadLine · Cómo se ven las sugerencias · Sin barras de progreso · Cómo enseña los errores · Sin telemetría · Avisar de versiones nuevas de PowerShell | Bloque «WTerminal» al final de `Documentos\PowerShell\profile.ps1` y variables de usuario |
| Git | Tu nombre · Tu correo · Rama inicial · Finales de línea · Editor · Pull con rebase · Subir ramas nuevas sin más · Limpiar ramas borradas al traer · Rutas largas · Colores · Cómo enseña un conflicto · Mezclar avanzando · Recordar cómo resolviste un conflicto · Cómo compara archivos · Marcar lo que solo cambió de sitio · Decir de dónde sale cada lado · Ver los cambios al escribir el commit · Guardar lo pendiente al hacer rebase · Unir los commits «fixup!» al hacer rebase · Mover las ramas intermedias al hacer rebase · Qué sube git push · Subir también las etiquetas · Limpiar etiquetas borradas al traer · Descargas a la vez · Llevar los submódulos al día · Recordar lo apartado en git status · Archivos sin seguir en git status · Orden de las ramas · Orden de las etiquetas · Ramas y etiquetas en columnas · Fechas de git log · Órdenes mal escritas · Vigilar los cambios de la carpeta · Recordar los archivos sin seguir · Escribir las tildes como códigos · Número de línea en git grep | `git config --global` |
| Git Bash | Tamaño del historial · No guardar órdenes repetidas ni las que empiezan por espacio · Modo de edición de la línea · Pitido · Completar sin distinguir mayúsculas · Historial guardado en disco · Sumar el historial de todas las pestañas · Guardar la hora de cada orden · Entrar en una carpeta con solo su nombre · Enseñar las opciones al primer Tab · Colores al completar · Buscar en el historial con ↑ y ↓ | Bloque «WTerminal» en `~\.bashrc` y `~\.inputrc` |
| npm | Mensajes de financiación · Auditoría al instalar · Avisar de versiones nuevas de npm · Registro de paquetes · Guardar la versión exacta · Cuánto cuenta npm · Barra de progreso de npm · Respetar la versión de Node que pide cada paquete · No ejecutar scripts al instalar · Días de espera antes de instalar una versión nueva · Usar antes la caché · Conexiones a la vez · Reintentos de descarga · Autor de los proyectos nuevos · Licencia de los proyectos nuevos · Módulos de los proyectos nuevos | `npm config --location=user` |
| pip (Python) | No avisar de versiones nuevas de pip · Tiempo máximo de cada descarga · Índice de paquetes · Instalar solo dentro de un entorno virtual · Barra de progreso de pip · Reintentos de conexión · Al actualizar un paquete · Preferir paquetes ya compilados | `pip config --user` |
| WinGet | Barra de progreso · Desactivar la telemetría de WinGet · Instalar para · Minutos entre actualizaciones del catálogo · Con qué descarga · Sin notas al terminar · Borrar también los datos de los programas portables · Ocultar tu carpeta en las rutas · Iconos de los paquetes · Detalle del registro | Su `settings.json` |
| Python | Modo UTF-8 · No crear __pycache__ · Escribir la salida al momento · Modo de desarrollo · Avisos · Decir dónde se rompió · Ignorar los paquetes del usuario | Variables de usuario |
| Node.js | Historial del REPL · Modo del REPL · Sin avisos de Node · Usar los certificados de Windows | Variables de usuario |
| Claude Code | Modelo · Modo de permisos · Firmar los commits como coautor · Días que guarda las conversaciones · Esfuerzo · Idioma en el que contesta · Estilo de las respuestas · Teclas al escribir · Pantalla · Detalle de lo que hace · Versiones que recibe · Resumir la conversación cuando se llena · Consejos mientras trabaja · Decir cuánto ha tardado · Menos animaciones · Código sin colores · Respetar .gitignore al citar archivos | `~\.claude\settings.json` |
| Codex | Modelo · Intensidad · Cuándo pide permiso · Qué puede tocar · Longitud de las respuestas · Resumen de lo que piensa · Ocultar el razonamiento · Buscar en Internet · Abrir los archivos citados con · Avisar de versiones nuevas de Codex | `~\.codex\config.toml` |
| GitHub CLI | Cómo clona y sube · Editor de gh · Preguntas en la terminal · Escribir los textos en el editor · Paginador de gh · Animación mientras espera · Etiquetas con su color de GitHub · Telemetría de gh | `gh config set` |
| WSL | Memoria · Procesadores · Memoria de intercambio · Devolver la memoria que no usa · Red · Ver en Windows lo que escucha en WSL · Resolver nombres a través de Windows · Usar el proxy de Windows · Programas con ventana · Máquinas virtuales dentro de WSL · Discos que encogen · Telemetría de WSL | `~\.wslconfig` |
| Docker | Consejos al terminar · Cómo enseña docker build · Cómo enseña docker compose · Operaciones de compose a la vez · Quitar los contenedores que sobran · Menú de teclas en compose up · Plataforma de las imágenes | Variables de usuario |
| uv (Python) | Qué Python usa · Descargar Python · Cómo pone los paquetes en cada entorno · Compilar al instalar · Descargas de uv a la vez · Tiempo máximo de cada petición · Usar los certificados del sistema · Sin barras de progreso | Variables de usuario |
| Rust (Cargo) | Compilaciones a la vez · Compilación incremental · Rastro al fallar un programa · Colores de cargo · Enseñar cada orden de rustc · Reintentos de red · Descargar con tu Git · Trabajar sin red · Descargas por HTTP/2 · Limpiar la caché | Variables de usuario |
| Go | Otras versiones de Go · De dónde descarga los módulos · Opciones de siempre · Usar código en C | Variables de usuario |
| .NET | Sin telemetría · Sin mensaje de bienvenida · Idioma de dotnet · Si falta la versión que pide un programa · No avisar de cargas de trabajo nuevas · Lenguaje de los proyectos nuevos | Variables de usuario |
| Gradle | Memoria de Gradle · Compilar módulos a la vez · Reutilizar resultados · Recordar la configuración · Dejar Gradle en marcha · Trabajos a la vez · Aspecto de la salida · Avisos de Gradle · Descargar el JDK que falte | `~\.gradle\gradle.properties` |
| AWS CLI | Región · Formato de salida · Ayuda para completar órdenes · Fechas · Cómo reintenta · Intentos | `~\.aws\config`, perfil `default` |
| Azure CLI | Formato de salida · Telemetría de Azure CLI · Enseñar solo los errores · Sin colores | Variables de usuario |
| Ollama | Contexto · Dejar el modelo cargado · Modelos cargados a la vez · Preguntas a la vez · Atención rápida · Precisión de la memoria del contexto · Sin funciones en la nube | Variables de usuario |
| Gemini CLI | Modo de permisos · Modelo · Teclas de Vim · Actualizarse solo · Sin consejos al arrancar · Sin el logotipo · Números de línea en el código · Enviar estadísticas de uso | `~\.gemini\settings.json` |
| Deno | No avisar de versiones nuevas de Deno · No preguntar por los permisos · Pruebas a la vez | Variables de usuario |
| bat | Colores del código · Qué enseña junto al código · Paginar · Ancho del tabulador | Variables de usuario |
| eza | Iconos · Fechas de eza · Filas mínimas para usar columnas | Variables de usuario |
| fzf | Aspecto · Qué archivos busca | Variables de usuario |
| zoxide | Decir a qué carpeta salta · Cuántas carpetas recuerda | Variables de usuario |

### 14.2 Con qué criterio

Hasta el 27-12 había 11 programas con entre 1 y 10 ajustes, sin una regla. Romen:
«apenas hay una fracción minúscula de ellos… me gustaría hacer algún criterio y
aplicarlo». Es este, y vale igual para todos (`config/programs_catalog.rs`):

- **Entra un programa** que se usa en la terminal y que documenta dónde guarda
  sus ajustes: una variable de usuario, su orden `config` o un archivo.
- **Entra un ajuste** que el programa documenta, que se nota al trabajar (cómo
  se escribe, qué enseña, historial, red y descargas, velocidad, memoria,
  avisos, telemetría o valores de los proyectos nuevos) y cuyos valores se
  pueden comprobar.
- **No entra** lo que quita seguridad (omitir permisos, saltarse certificados,
  abrir un servicio a la red), las claves, lo que solo tiene sentido en cada
  proyecto (`tsconfig`, `bunfig.toml`), lo que pide administrador (Chocolatey)
  ni las carpetas, que lleva «Entornos y programas».
- Los programas que se configuran escribiendo código (Neovim, Nushell) tampoco:
  no hay un valor que cambiar sin tocar el archivo del usuario.

Además, tiene que **notarse dentro de WTerminal**. Los de la ventana clásica de
cmd (fuente, tamaño, colores del clic derecho › Propiedades) no: WTerminal
pinta su propia terminal y esos se ajustan en Personalización y Terminal. Tampoco el
«AutoRun» de cmd (WTerminal abre cmd con `/d`) ni la directiva de ejecución de
PowerShell (WTerminal abre PowerShell con `-ExecutionPolicy Bypass`): solo se
notarían fuera. El prompt de cmd se respeta (WTerminal solo le añade las marcas
de orden) y WTerminal ya pone UTF-8 en cmd.

### 14.3 Seguridad y deshacer

- Cada valor se valida antes de guardarlo (opciones cerradas, números en su
  rango, sin saltos de línea; un valor no puede colar una orden en el perfil).
- Antes de cada cambio se apunta el valor anterior en
  `USER_DATA_DIR/programas/deshacer.json`; **Deshacer el último cambio**
  devuelve, programa a programa, el anterior.
- El prompt de cmd vale en las pestañas nuevas sin reiniciar: además de
  guardarse, se pone en el entorno de WTerminal, del que nacen las pestañas.
- Un archivo que no está en UTF-8 no se toca: se avisa y se explica. Antes de
  cambiar `.wslconfig`, `gradle.properties`, `~\.aws\config` o los ajustes de
  Claude Code, Codex, Gemini CLI y WinGet, se guarda una copia
  (`*.wterminal-bak`).
- Volver al valor de fábrica quita la variable o la clave: no deja rastro.
- Solo salen los programas instalados; Linux, por ahora, sin esta pestaña.
- **Valores recomendados** (`applyProgramDefaults`, encendido de fábrica,
  23-11): a cada programa instalado, también si se instala después, WTerminal
  le pone UNA vez y sin pisar lo que tuviera el usuario: Git Bash completa sin
  distinguir mayúsculas, npm sin mensajes de financiación, WinGet sin
  telemetría, Windows PowerShell 5 y PowerShell 7 con salida en UTF-8, Python
  en modo UTF-8 (`PYTHONUTF8=1`, lo que Python 3.15 trae de serie) y Git con
  rutas largas (`core.longpaths`) (`RECOMMENDED`; lo ya mirado en
  `programas/recomendados.json`). Se hace al arrancar (en segundo plano, 45 s
  después) y al abrir la pestaña. Los cuatro últimos, desde el 07-12: Romen los
  ponía a mano en su equipo. Las pestañas de WTerminal ya iban en UTF-8; lo
  del perfil es para PowerShell fuera de WTerminal. No se tocan los demás
  ajustes de Git (rebase, ramas, limpieza), que cambian cómo se trabaja, ni
  «Firmar los commits como coautor» de Claude Code: declarar que un commit lo
  hizo una IA lo decide cada usuario.
- **Salida en UTF-8 sin BOM** (07-12): el bloque del perfil ponía
  `[Text.Encoding]::UTF8`, con BOM, y Windows PowerShell 5 lo metía delante de
  lo que se pasa por tubería a otro programa. Ahora pone
  `[Text.UTF8Encoding]::new($false)`, como las pestañas de WTerminal
  (`aliases.rs`). Al arrancar, el bloque escrito por una versión anterior se
  reescribe en su sitio con las órdenes de esta, sin tocar lo de fuera ni los
  valores (`refreshed_profile`, `refresh_profile_blocks`), aunque los
  recomendados estén apagados.
- **Caché** (23-11): lo último leído se guarda en `programas/cache.json`; la
  pestaña lo enseña al momento y lo de ahora llega detrás («Comprobando los
  valores actuales…»). Los programas se leen a la vez, cada uno en su hilo, y
  tras un cambio solo se relee ese programa (antes la casilla quedaba
  deshabilitada varios segundos mientras se releían npm y pip).
- **Aspecto:** cada programa en su desplegable, con cuántos ajustes has
  cambiado; los desplegables enseñan el valor que rige (por ejemplo «master»)
  y «Lo que trae el programa» solo cuando no se sabe cuál es.

### 14.4 Lo que falta

Falta: bash y zsh dentro de WSL (sin hipervisor en la VM no se pueden probar)
y Qwen (sus ajustes cambian mucho entre versiones). WTools y
LTools no tienen un archivo de ajustes propio: su integración está en Sistema y
sus acciones fijadas en la Biblioteca (`config/programs_more.rs`).

---

[← Las pestañas de Ajustes](las-pestanas-de-ajustes.md)
