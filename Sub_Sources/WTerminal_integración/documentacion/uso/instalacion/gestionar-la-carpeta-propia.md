# WTerminal · Gestionar la carpeta propia

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 6. Gestionar la carpeta propia

Se abre en Ajustes → General → «Gestionar la carpeta propia…» (vista
propia `StorePanel.svelte`). Desde ahí se decide dónde va cada categoría, se
apaga lo que no se quiera centralizar, se trae lo que ya estaba instalado
fuera y se exporta la lista para repetirla en otro equipo.

### 6.1 La carpeta de cada categoría

De fábrica todas van dentro de la carpeta
propia; cualquiera puede ir a otro sitio (por ejemplo los modelos de IA a
otro disco). Se guarda en `toolchainStoreCategoryDirs` (`categoría=carpeta`
por línea) y lo aplica `toolchain_store::category_base`. Lo que ya estaba en
la carpeta anterior no se mueve. No se admiten raíces de disco ni carpetas
que pisen la de otra categoría (`safe_category_dirs`), y «Vaciar cachés»
vacía la carpeta de la categoría Cachés solo si no es una raíz de disco, la
carpeta personal ni la de otra categoría.

### 6.2 Apagar un elemento suelto

Cada entrada de una categoría activa se puede
apagar sola (`toolchainStoreDisabled`): las terminales nuevas vuelven a su
sitio de siempre.

### 6.3 Traer lo ya instalado

`config::store_adopt` busca lo que tienes fuera
de la carpeta propia (cachés, herramientas, toolchains, configuración de los
REPL, el perfil de Clink y los programas de «Aplicaciones instaladas» en
Program Files o `%LOCALAPPDATA%\Programs`, y desde el 21-12 GHCup y su Cabal,
que no se registran ahí: `<GHCUP_INSTALL_BASE_PREFIX>\ghcup` y `CABAL_DIR`, de
fábrica `C:\ghcup` y `C:\cabal`, que van a `programas\Haskell.GHCup\ghcup` y
`…\cabal`, donde los instala ya la acción de GHCup) y enseña su espacio y qué se haría.
Al traerlo, primero **copia** sin tocar el original y comprueba que cada
archivo está en la copia; después la variable apunta a la copia (la entrada
queda «traída» en `store-journal.json` y se reubica aunque ya existiera) o,
para un programa, el original pasa a `<carpeta>.wterminal-antes` y en su
sitio queda una unión hacia la copia (si el programa está abierto, no se
toca nada; si falla algo después de copiar, el original recupera su nombre y
la copia se borra). Los programas de **Program Files no se traen**: su copia
quedaría en una carpeta en la que el usuario puede escribir, y un servicio o
una tarea elevada cargaría de ahí sus EXE y DLL; dos programas que irían a
la misma carpeta tampoco se traen juntos.
**Confirmar** borra el original; hasta entonces **Deshacer** lo deja todo
como estaba. Si Confirmar se queda a medias (un archivo en uso), el elemento
queda «confirmando»: ya no se puede deshacer, porque la copia es la única
completa, y se ofrece **Volver a confirmar**. Deshacer tampoco borra la copia
si el original ya no está.
Cada archivo se copia con el nombre `<archivo>.wterminal-parcial` y se
renombra al terminar, y la comprobación mira también el tamaño en lo que no
se mezcla; los enlaces y uniones del original (`npm link`, `rustup toolchain
link`) se vuelven a crear en la copia. El diario se apunta antes de copiar:
una copia cortada (WTerminal cerrado, equipo apagado) sale como fallida y se
repite desde el principio, y lo que dejó el script de un programa que siguió
solo se concilia con el disco al abrir la lista. El diario se escribe en un
temporal que se renombra encima (la versión anterior queda en
`store-journal.json.bak`); si no se puede leer, la vista lo dice y no se
cambia nada. Las cachés y las herramientas se mezclan con lo que ya hubiera
en la carpeta propia; lo demás exige que el destino esté vacío. No se ofrece
traer lo que se pisa (`AdoptConflict`): un origen que es su propio destino,
lo contiene o está dentro de él, que está dentro de la carpeta propia o la
contiene, o que comparte carpeta con otro elemento. «cargo install» no se
trae por separado (su `bin` lleva los proxies de rustup y su registro vive
en CARGO_HOME: va con «Rust (cargo)»), y en Linux `pip --user` tampoco
(su ubicación de siempre es `~/.local`, que es de todo el usuario). Los
programas instalados con **MSI no se traen**: sus actualizaciones fallan si
su carpeta es una unión (mongosh dio el error 1603 al poner permisos); para
ellos, desinstalar e instalar desde Dependencias, que ya los pone en
`programas\<id>`. Con la integración con el PATH activa, las variables de lo
traído se publican también en el usuario (`published_variables`), así que
rustup, cargo o IPython lo siguen encontrando fuera de WTerminal tras borrar
el original; si está apagada, la vista lo avisa.

### 6.4 Exportar e importar la lista

(`wterminal-store-v1`): la configuración
de la carpeta propia y las acciones «Instalar» del catálogo que ya están
hechas. Lo hecho se saca de la comprobación completa de Dependencias, que
quita las instalaciones que su sonda da por hechas: son las del catálogo sin
filtrar (`probed_install_ids`) que no salen en ella. Sin esa comprobación
(Dependencias sin abrir, justo después de instalar algo, bajo consumo),
exportar e importar esperan a la de fondo y, si no hay, piden abrir
Dependencias. Al importar se aplican los ajustes y la vista enseña lo que
falta, cada cosa con su botón «Instalar» (en una pestaña visible, como desde
Dependencias); lo que ya está instalado aquí no se cuenta, y lo que este
catálogo no conoce se lista aparte.

### 6.5 Los modelos de Ollama

Con Ollama hay un matiz: los modelos los guarda su servidor, que suele
arrancar la aplicación de Ollama fuera de WTerminal con su propia carpeta. Por
eso `OLLAMA_MODELS` solo se fija si todavía no tienes modelos; entonces es la
carpeta que usa «Arrancar el servidor de Ollama» desde el panel, y la detección
de modelos del selector la lee también. Los modelos que ya tienes no se tocan.

### 6.6 «Entornos y descargas» en Ajustes

Ajustes → General → «Entornos y descargas» tiene el interruptor general,
uno por categoría (con lo que cambia cada una), la carpeta, el tamaño de cada
entrada y dónde está: con su categoría apagada (o el interruptor general
apagado) cada entrada sigue apareciendo con la **ubicación de siempre** de la
herramienta y su espacio (`%LOCALAPPDATA%\npm-cache`, `%APPDATA%\npm`,
`~\.cargo`, `~\go\bin`, `%APPDATA%\Python`, `~\.node_repl_history`…, marcada
«sin centralizar · ubicación actual»; `system_location` en
`config/toolchain_store.rs`), y con una variable tuya, tu carpeta. Además hay
otras ubicaciones conocidas (solo lectura) y «Vaciar cachés», que solo borra
las cachés que están en la carpeta propia. El espacio de las ubicaciones de
siempre se mide una vez y se reutiliza 10 minutos (`cached_system_size`), igual
que el de las ubicaciones externas: recorrer `~\.cargo` o el npm global
tardaba de 7 a 11 s en cada apertura de Ajustes y, como el comando retiene su
hilo mientras mide, varias aperturas seguidas dejaban el guardado automático
esperando. Las carpetas que define el usuario con su variable siguen la misma
regla. Medir una carpeta (`directory_size`) toma el tipo y el tamaño de cada
archivo del propio listado del directorio, sin abrirlo: con una consulta por
ruta, las ubicaciones externas de la VM con todo el catálogo tardaban ~3,7 min
y ahora de 3 a 7 s (06-12, build 112). Las cachés de la carpeta propia se miden siempre en el momento. Ajustes
espera como mucho 3 s a todas esas mediciones (`STATUS_MEASURE_BUDGET`): con
las variables apuntando a carpetas grandes (en la VM con todo el catálogo,
GOPATH, `pip --user` con PyTorch y TensorFlow o el npm global) medirlas pasaba
de 20 s y la lista no salía; lo que no termina se ve como «…» (`measuring`) y
la medición sigue en segundo plano para la siguiente apertura o «Recalcular».
Los tres comandos de esta sección (`toolchain_store_status`,
`toolchain_store_external_sizes` y `toolchain_store_clear_caches`) son `async`
y miden en `spawn_blocking`: la primera medición externa pasa del minuto en
frío y cada apertura de Ajustes pedía otra que esperaba a la anterior dentro
de un hilo del runtime; con ocho aperturas la app dejaba de responder.

### 6.6.1 Limpiar lo que se puede volver a generar

Debajo de «Vaciar cachés», **«Limpiar archivos que se pueden volver a
generar»** (`config/regenerable.rs`, 24-11) junta en una sola limpieza, que se
elige por partes, todo lo que WTerminal puede volver a crear:

| Parte | Qué borra | Qué pasa después |
|---|---|---|
| Cachés de la carpeta propia | npm, pip, Go… (lo mismo que «Vaciar cachés») | Se vuelven a descargar al hacer falta |
| Descargas del panel | Instaladores y archivos que bajan las acciones (`entornos\descargas`) | Se vuelven a bajar si se repite la acción |
| Caché de detección | Entornos, discos, hardware y programas | La próxima detección tarda algo más |
| Copia antigua del registro | `main.log.1` | Nada: el registro actual se queda |

- Cada parte enseña lo que ocupa; «Limpiar lo marcado» pide confirmación con
  el total.
- Nunca toca programas instalados, ajustes, chats ni proyectos. Las descargas
  solo se vacían si su carpeta no es la raíz de un disco, no contiene tu
  carpeta personal y no se cruza con otra categoría.
- Los temporales de sesión no hace falta: se borran solos al arrancar.
- **Limpieza automática** (`regenerableAutoClean`, **apagada** de fábrica): al
  abrir WTerminal, si pasaron `regenerableAutoCleanDays` días (30 de fábrica)
  desde la última, limpia las partes marcadas. Las casillas son los mismos
  ajustes para la limpieza a mano y la automática (`regenerableCleanCaches`,
  `…Downloads`, `…Detection` y `…Logs`, encendidos).

### 6.7 Todas las carpetas que usa WTerminal

En esa misma sección están **todas las carpetas que usa WTerminal** y las de
otras herramientas, con su tamaño. Al pasar el ratón (o el foco del teclado)
por cualquiera, una tarjeta explica para qué sirve, quién la crea y si se puede
borrar, con un punto de color: verde, se puede borrar (temporales, registros o
cachés que se vuelven a generar); ámbar, con cuidado (contiene programas
instalados o configuración); rojo, no se borra a mano (se gestiona con su
propia herramienta). La tarjeta se coloca siempre dentro del panel de Ajustes,
debajo de la fila o encima si no cabe, y se recoloca tras medirse si la ruta
o el texto la hacen más alta (`src/lib/floating-tip.ts`).

| Carpeta | Qué es | ¿Se puede borrar? |
|---|---|---|
| Ajustes (`%APPDATA%\wterminal\settings.json`) | Tus preferencias | No: volverías a la configuración de fábrica (usa «Exportar perfil») |
| Biblioteca de scripts | Los scripts que guardas | Solo si ya no los quieres |
| Plugins | Plugins instalados y sus copias de seguridad | Mejor desde Ajustes → Plugins |
| Registros (`logs`) | Diagnóstico (`main.log`, rota solo) | Sí, se vuelve a crear |
| Caché de detección | Resultados de Entorno y dependencias, discos, hardware y programas | Sí, la próxima detección tarda algo más |
| Chats con IA (`agent-chats`) | Tus conversaciones del chat, los abiertos y los fijados | Solo si ya no las quieres; mejor desde el historial del chat |
| Datos de la interfaz (WebView2/WebKitGTK) | Caché y almacenamiento del motor de la interfaz | Sí, con la app cerrada |
| Temporales de sesión (`%TEMP%\wterminal`) | Scripts de inicio y banners, una carpeta por proceso | Sí; WTerminal borra al arrancar las de procesos que ya no existen |
| Proyectos | Tus repositorios clonados | No: es tu trabajo |
| Componentes del portable (`runtime`) | ConPTY que extrae el `.exe` único (`-SingleFile`) | Sí, con la app cerrada; se vuelve a extraer |
| Perfil de Clink | Historial y ajustes de Clink en cmd | Sí, pero pierdes el historial de cmd |
| Cachés centralizadas (npm, pip, Go…) | Descargas de cada gestor | Sí, «Vaciar cachés» |
| Descargas del panel (`entornos\descargas`) | Archivos que bajan las acciones antes de instalar | Sí |
| Modelos de IA (`entornos\ia`) | Hugging Face y, si los había, modelos de Ollama | Sí, pero hay que volver a descargarlos (mejor «Borrar» cada modelo) |
| Herramientas nuevas (`entornos\herramientas`) | Lo instalado con npm -g, cargo, go o pip --user con la categoría activa | No a mano: desinstálalas desde el panel |
| Historial de los REPL (`entornos\historial`) | Historial de Node, Python, SQLite y psql | Sí, se pierde ese historial |
| Cargo, rustup, Go, Bun, npm global | Herramientas y compiladores instalados | Con cuidado: usa su desinstalador |
| Cachés de npm, pip, pnpm, Yarn, uv, Deno, NuGet | Descargas de cada gestor | Sí, con su orden de limpieza |
| Gradle, Maven | Dependencias y configuración (con credenciales) | Conserva `gradle.properties` y `settings.xml` |
| Modelos de Ollama | Modelos de IA locales | Con `ollama rm` o desde el panel |
| WinGet, Chocolatey, Scoop, Docker, distros WSL | Programas, contenedores o sistemas completos | No a mano: con su propia herramienta (`wsl --unregister`, `docker system prune`…) |

---

[← Carpeta propia: cachés, descargas, modelos, herramientas e historial](carpeta-propia-caches-descargas-modelos-herramientas.md) · [Cómo se actualiza cada forma de distribución →](como-se-actualiza-cada-forma-de-distribucion.md)
