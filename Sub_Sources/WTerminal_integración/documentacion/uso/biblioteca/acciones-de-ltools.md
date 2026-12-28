# WTerminal · Acciones de LTools

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Biblioteca de scripts](README.md)

## 6. Acciones de LTools

Si encuentra `ltools-cli`, `ltools`, `winslim-tools`, una AppImage/EXE versionada
de Tools o su variante Windows en el `PATH`, en las carpetas de instalación
convencionales (`~/.local/bin`, `~/.local/share/ltools`) o en el checkout/release
local de `Darkeiser003/Tools`, la Biblioteca muestra un único apartado de
**Acciones fijadas de LTools**. También admite `LTOOLS_PATH` para una instalación en
otra ubicación. Solo inspecciona carpetas candidatas y nombres conocidos; no
recorre el HOME completo ni ejecuta archivos encontrados sin validar su
catálogo.
En Windows busca `wtools-cli.exe` (el nombre que publica la release de
WTools), en `Program Files\WTools` (instalador) y en carpetas portables
`WTools-<versión>`; la GUI `wtools.exe` no se usa porque exige elevación y no
puede consultarse desde una terminal no elevada.
Si hay varias copias, manda `LTOOLS_PATH`, después el `PATH` y, entre las
encontradas en carpetas conocidas (incluido el `Tools-main` que deja el
«Download ZIP» de GitHub), la más reciente: al actualizar Tools la Biblioteca
no se queda con una release antigua descargada antes.

### 6.1 Preparada para que Tools cambie

La terminal está preparada para que Tools cambie sin tocarla: los campos
nuevos del catálogo se ignoran, una acción que esta versión no entiende se
descarta sola (queda anotada en el registro) sin vaciar las demás, y un
catálogo de más de 1000 acciones se recorta en vez de rechazarse. El catálogo
se lee entero aunque ocupe decenas de KB (el de WTools 1.0.0 son 72 KB y 75
acciones): `process::run_with_timeout` vacía la salida mientras el proceso
corre. Antes solo la leía al terminar, el CLI se quedaba bloqueado escribiendo
en la tubería llena y la Biblioteca decía «LTools no respondió». El plazo es de
15 s porque la primera ejecución de un `.exe` recién actualizado puede esperar
al antivirus.
Lee el catálogo versionado `ltools-actions-v1` mediante
`actions list --format json` y transmite el idioma activo como `--lang <idioma>`;
el CLI publica `id`, `actionKey`, `scope`, `operation`, `category`, `group`,
`command`, `args`, `target`, `mutating`, `profile`, confirmación y alias.
También puede publicar `label`, `shortLabel`, `description` y `quick`; son
metadatos de presentación opcionales, con fallback seguro si faltan o no son
válidos. `actionKey` identifica la acción de forma estable, mientras `scope` y
`operation` permiten presentar nombres claros aunque varias acciones compartan
un título. LTerminal no duplica nombres ni separa cadenas de comandos a mano. El usuario puede elegir
tantas acciones sin objetivo obligatorio como quiera y la selección se guarda
por perfil y sistema. Las acciones nuevas compatibles aparecen sin modificar
LTerminal; las que tienen un objetivo (disco, servicio, usuario,
etc.), una shell distinta o argumentos no compatibles se excluyen del panel de
botones seguros para no inventar parámetros; las que modifican el sistema piden
confirmación. La E2E optativa comprueba también
que la selección sobrevive a cerrar y reabrir la Biblioteca. También puedes
abrir esta misma configuración desde **Ajustes → Sistema** o escribiendo
`:ltools` / `:tools`; ambos accesos llevan al único selector compartido.

### 6.2 Al pulsar una acción

Al pulsar una acción, LTerminal vuelve a consultar el catálogo, valida el ID y
escribe `ltools actions run <id>` con argumentos separados en una shell visible.
No ejecuta comandos arbitrarios recibidos desde la interfaz ni oculta la salida.
La orden lleva el mismo marco que el resto de acciones (cabecera «Ejecutar ·
LTools · …» y cierre con cómo acabó, ver [Cómo se escribe cada acción en la
terminal](../entorno-y-dependencias/como-se-escribe-cada-accion-en-la-terminal.md#8-cómo-se-escribe-cada-acción-en-la-terminal)) y respeta «Escribir de
una vez las órdenes de las acciones». En PowerShell la ruta va con el operador
de llamada (`& 'C:\…\ltools.exe' actions run <id>`): entre comillas y sin él,
PowerShell la tomaba por un texto y daba «token inesperado».
Si LTools no está instalado, **Obtener LTools** consulta la última release
estable de `Darkeiser003/Tools`, elige el paquete CLI de la plataforma, lo
descarga mediante los hosts permitidos y deja la AppImage ejecutable cuando
corresponde. Después vuelve a escanear las rutas locales. Si GitHub todavía no
ha publicado ninguna release o no hay un paquete compatible, abre el repositorio
para que la instalación manual sea explícita; mientras tanto, la Biblioteca
mantiene visible el estado y el botón de obtención para que el usuario sepa qué
falta, sin ejecutar descargas silenciosas.

---

[← Acceso rápido](acceso-rapido.md) · [El filtro de tipos →](el-filtro-de-tipos.md)
