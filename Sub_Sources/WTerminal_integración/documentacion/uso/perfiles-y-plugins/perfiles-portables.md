# WTerminal · Perfiles portables

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Perfiles portables y plugins](README.md)

## 1. Perfiles portables

Desde Ajustes se puede exportar un perfil `.lterminal-profile` en Linux,
`.winslim-profile` en Windows o un instalador
reproducible `.sh`/`.ps1`. El script explica lo que guarda, no incluye
contraseñas, tokens, claves privadas ni binarios, comprueba el sistema y la
arquitectura, verifica la descarga cuando GitHub publica `SHA256SUMS.txt` y
busca una instalación existente antes de instalar la aplicación. Después
importa lo que lleve el perfil: ajustes, plugins, la lista de programas,
los proyectos y la Biblioteca, según las partes elegidas (1.5).

### 1.1 Su carpeta

Desde el 17-11 los perfiles tienen una carpeta fija: `perfiles`, dentro de la
configuración de la carpeta propia.

- **Windows:** `%LOCALAPPDATA%\WTerminal\entornos\configuracion\perfiles`.
- **Linux:** `~/.local/share/LTerminal/entornos/configuracion/perfiles`.
- **Si se cambia:** sigue a la carpeta propia (`toolchainStoreDir`) y a la de la
  categoría Configuración si tiene una aparte (`toolchainStoreCategoryDirs`).

Es la misma ruta para todo, y sale de una sola función
(`commands::profiles_dir`):

- **la sugerencia** (abajo);
- **«Exportar perfil» e «Importar perfil»**, que abren el diálogo en ella;
- **«Guardar perfil ahora»**, que guarda sin diálogo como
  `WTerminal-Perfil-AAAA-MM-DD.ps1` (`.sh` en Linux) sin pisar otro del mismo
  día;
- **el diálogo de restablecer;**
- **el desinstalador.**

### 1.2 La sugerencia

Si has cambiado algún ajuste (o tienes plugins) y en la carpeta no hay ningún
perfil, unos 45 s después de arrancar sale un aviso abajo: «Guardar perfil»,
«Ahora no» y «No volver a mostrar» (`offerPortableProfile`). No sale en las
pruebas E2E: el perfil de la prueba siempre trae ajustes propios.

**El perfil automático no cuenta como propio (20-12).** WTerminal guarda solo
un perfil automático que se reescribe con cada cambio de ajustes. Antes el
aviso decía que no había ninguno aunque ese estuviera en la carpeta, y
parecía que no existía (Romen: el aviso «debe explicar que el perfil
automático existe»). Ahora, si solo está el automático, el aviso lo nombra:
ya existe y se reescribe solo, pero no hay ninguno propio, y conviene guardar
uno para tener una copia fija que no cambie (`profile-offer-auto` en
`App.svelte`). Si ya hay uno propio, no sale. La prueba `notices` lo fuerza
con `portableProfileAuto` y comprueba el texto.

### 1.3 Guardar los ajustes que cambias (21-11)

Romen, 21-11: «cuando cambias algún ajuste, no ofrece guardarlo». Si ya hay
algún perfil en su carpeta, al **cerrar Ajustes con cambios** sale abajo:

- **«Guardar en el perfil actual»**: reescribe el perfil más reciente de la
  carpeta (`profile_update`, que solo acepta un archivo que ya existe dentro de
  la carpeta de perfiles: `profile_inside`);
- **«Crear otro perfil»**: lo mismo que «Guardar perfil ahora»;
- **«Cerrar»** y **«No volver a mostrar»** (`offerProfileUpdate`, encendido de
  fábrica; casilla en Sistema › Perfiles portables, y recuperable en
  Avisos).

Se compara la huella de los ajustes al abrir y al cerrar Ajustes
(`src/lib/profile-update.ts`), sin contar lo que la app escribe sola (tamaño de
la terminal y gestor de archivos). Sin ningún perfil sigue mandando la
sugerencia de 1.2.

La huella «de antes» espera al guardado en vuelo (08-12). Al cerrar Ajustes
justo después de un cambio, su guardado automático sigue en marcha; si se
volvía a abrir enseguida, la huella se tomaba sin ese cambio y, al deshacerlo
en la nueva sesión, al cerrar parecía que no había cambiado nada y el aviso no
salía (build 120: 1 de las 3 repeticiones de `settings-search` en las
intermitentes). Ahora la huella se corrige en cuanto acaban los guardados que
ya estaban en la cola al abrir, sin esperar a los que vengan después
(`fingerprintWhenSettled`, `preferencesQueuedSoFar`). Detrás había un fallo
más visible: Ajustes, al abrirse, pedía los valores al backend antes de que
llegara ese guardado y **enseñaba el valor de antes del cambio** (la casilla
recién marcada salía desmarcada). Ahora `load()` espera también a los
guardados que ya estaban en la cola antes de pedirlos. Con solo el primer
arreglo, la prueba con los guardados retrasados falló 2 de 3; con los dos,
ninguna en la build rápida, pero en la 121 volvió a fallar por un tercer
fallo que esa espera hacía más probable: mientras Ajustes carga, sigue
enseñando el borrador de la vez anterior y se puede tocar, y al acabar el
borrador se rehacía con lo leído; **el clic de ese rato se perdía sin decir
nada** (la prueba desmarcó la casilla a los 80 ms de abrir). Ahora lo tocado
mientras carga se pone encima de lo recién leído y se guarda
(`draftAfterLoad`, `src/lib/settings-draft.ts`). Y un cuarto, que la 122 dejó
a la vista con los datos que ahora pide la prueba al fallar (la casilla al
abrir, tras el clic y al cerrar, y el valor guardado): cargar cancela el
guardado automático pendiente, y lo que la sesión anterior cambió sin llegar a
guardarse (cerrar y volver a abrir en menos de 360 ms, o con otro guardado en
vuelo) **se perdía**. Ahora también se vuelve a poner y se guarda; si ya había
llegado al backend, no cambia nada. Por qué sale o no el aviso queda en el
registro de la app (`profile.update.check`: `ofrecido`, `sin-cambios`,
`ya-en-el-perfil`, `ajustes-abierto`, `otra-comprobacion`, `apagado` o
`sin-perfil`, con qué ajustes cambiaron). Para que la prueba no
dependa de la suerte, `settings-search` corre con cada guardado retrasado
3 s (desde el 11-12; antes 1 s) (`LTERMINAL_E2E_SETTINGS_SAVE_DELAY_MS`, solo en E2E y con tope de 5 s;
`e2eSettingsSaveDelayMs` en la información de la app): la carrera se da
siempre.

Con la carrera forzada, el binario release seguía fallando 7 de 8 (09-12), y
el registro dijo por qué: `sin-cambios` en el primer cambio y
`ya-en-el-perfil` en el segundo. La raíz común: el guardado automático de
Ajustes espera 360 ms (o a que acabe el que está en vuelo) **dentro del
panel**, fuera de la cola de preferencias, y al cerrar se quedaba ahí. La
huella «de antes» de la sesión siguiente no lo tenía, la «de después» a veces
se tomaba antes de que llegara, y «Guardar en el perfil actual» podía escribir
el perfil sin él. Ahora, al cerrar Ajustes, lo pendiente sale ya a la cola
(`flushPendingSave` en `SettingsPanel.svelte`); la comprobación espera a eso y
a que acabe todo; la huella «de antes» es una promesa que se espera aunque
Ajustes se cierre antes de tenerla (antes se descartaba); y guardar en el
perfil espera también a la cola.

Y aun así, en la build 123 (intermitentes) falló 1 de 3: la sesión larga
dejaba dos cambios, el primero guardándose y el segundo esperando detrás de él
*dentro del panel*; al cerrar, `flushPendingSave` esperaba a que acabara el
primero para mandar el segundo, y al volver a abrir enseguida la carga lo
cancelaba. Ahora lo que espera detrás de un guardado en vuelo entra en la cola
de la app en el mismo momento de cerrar (la cola los guarda en orden). La
prueba lo fuerza: espera a que el primer cambio esté guardándose antes de hacer
el segundo y cerrar, con cada guardado retrasado 3 s; con eso la build 123
fallaba 2 de 3.

La comparación se hace cuando ha terminado de guardarse el último cambio
(`app.preferencesSettled()`), no a un tiempo fijo: con el equipo cargado,
guardar llegó a tardar 6,6 s y el aviso no salía (build 81, 22-11).

### 1.4 Al restablecer y al desinstalar

- **Restablecer:** el diálogo dice cuántos perfiles hay y dónde, recuerda que
  restablecer no los toca y ofrece «Guardar perfil ahora» antes de confirmar.
- **Desinstalar:** los perfiles se conservan siempre. La configuración es de lo
  que «Borrar la carpeta propia» nunca borra, y «Borrar los datos» no toca la
  carpeta propia. El informe del desinstalador (`[profiles]`, con la ruta y
  cuántos hay) hace que la página de confirmación lo diga en la misma casilla
  de la carpeta propia, o en una nota aparte si esa casilla no sale. Al
  reinstalar, «Importar perfil» abre ya en esa carpeta.

### 1.5 Qué guarda un perfil: por partes (20-12)

Romen, 20-12: «modularizar los perfiles… que el usuario elija qué
guardará». Un perfil ya no es solo «ajustes y plugins». Tiene cinco partes, y
en **Sistema › Perfiles portables › Qué guarda un perfil** se marcan las que
se quieren (`profileParts`). De fábrica van todas y siempre queda al menos
una.

| Parte | Qué lleva | Al importar |
| --- | --- | --- |
| **Ajustes** | Todos, o solo los apartados elegidos (los mismos de «Restablecer»; se guardan sus claves en `profileSettingsKeys`, y vacío quiere decir todos, también los de versiones futuras) y los [temas instalables](../configuracion/temas-instalables.md) que tengas. | Solo cambian los ajustes que trae el perfil. Lo demás se queda como está (antes, lo que faltaba volvía al valor de fábrica). |
| **Plugins** | Los manifiestos de los plugins declarativos. | Igual que antes. |
| **Programas** | Los ids de lo instalado desde Entorno y dependencias (la misma lista que «Exportar la lista» de la carpeta propia). No lleva los programas en sí. | Dice cuáles faltan aquí, cada uno con «Instalar», y «Instalar todos» los lanza de uno en uno. |
| **Proyectos de GitHub** | Perfiles y repositorios anclados, y los nombres de los repositorios descargados o importados. | Los añade a los anclados (sin quitar los que ya hay). Los que no están descargados se ven en Proyectos › Anclados para clonarlos. |
| **Biblioteca** | Los scripts de texto de la Biblioteca: hasta 512 KiB cada uno, 8 MiB y 2000 archivos en total. Se saltan los binarios, los enlaces y `.git`, `node_modules`, `__pycache__`, `.venv` y `target`. | No se pisa ninguno. Si ya hay otro distinto con ese nombre, se guarda al lado como `nombre.perfil.ext` (`.perfil-2`…). Si el mismo ya está, no se escribe otra vez. |

Las partes elegidas valen para «Guardar perfil ahora», «Exportar perfil»,
«Guardar en el perfil actual» y el perfil automático.

**Importar.** «Importar perfil» primero enseña qué trae el archivo
(`profile_inspect`), con cuántos elementos tiene cada parte, y se marcan las que
se restauran. Al terminar:

- **Programas.** Si la comprobación de Entorno y dependencias aún no ha
  terminado, no se sabe qué falta. Se ofrece abrir ese panel y «Comprobar otra
  vez» (`profile_missing_programs`). Con la lista, «Instalar todos» lanza cada
  instalación en la pestaña activa, a la vista, como desde Dependencias. Espera
  a que la shell marque el final de cada una (`INSTALL_FINISHED_EVENT`) para
  lanzar la siguiente. Si una shell no marca sus órdenes, «Siguiente» la salta
  a mano, y «Parar la cola» la detiene. Nada se instala sin pulsar.
- **Proyectos** y **Biblioteca**: dicen cuántos se añadieron, qué queda por
  clonar y qué scripts se guardaron al lado.

**Con el script, en otro equipo.** El `.ps1`/`.sh` instala WTerminal y llama a
`--import-profile`, que restaura todas las partes que trae. Los programas no se
pueden ofrecer sin ventana, así que quedan apuntados en
`perfil-programas-pendientes.json` (en la configuración de la app). Al abrir
WTerminal se va a Ajustes › Perfiles, donde salen para instalarlos, hasta
cerrar esa lista.

**Formato.** `schemaVersion: 2` con `parts` (las partes que lleva) y un campo
por parte: `preferences` y `skins` (los temas instalables), `plugins`, `programs.installed`,
`projects.pinnedOwners/pinnedRepos/repositories` y
`library.files[{path, content}]`. Un perfil de antes (`schemaVersion: 1`) se
sigue importando: trae los ajustes y, si los tiene, los plugins. El límite de
tamaño sube de 1 MiB a 16 MiB por la Biblioteca. Las rutas de los scripts se
validan: sin `..`, sin rutas absolutas y sin unidades.

**Si los programas no se saben al guardar** (la comprobación de Dependencias no
ha terminado), se espera hasta 30 s. El perfil automático no espera: reusa la
lista que ya tenía ese archivo. Si no hay ninguna, se guarda lo demás y un aviso
lo dice.

El código está en `src-tauri/src/app/profile_parts.rs` (las partes: recoger,
fusionar y restaurar, con sus pruebas) y en `app/commands.rs`
(`profile_document`, `apply_profile`). En la interfaz, en
`src/lib/profile-parts.ts` y `src/components/ProfileImport.svelte`.

---

[Plugins →](plugins.md)
