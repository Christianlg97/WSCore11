# WTerminal · Niveles de validación (Windows)

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 10. Niveles de validación (Windows)

### 10.1 Los niveles

Todas las pruebas E2E salen de un catálogo único, `tests/e2e/suites.mjs`, y
pasan por el mismo ejecutor, `scripts/run-e2e-suite.mjs`, que deja un resumen
comparable (`summary.md`) con el resultado, la duración y el detalle de cada
escenario.

| Nivel | Qué ejecuta |
|---|---|
| `-NoExtendedTests` | Solo el smoke mínimo de arranque (iteración de desarrollo). |
| Por defecto o `-FullTests` | Checks, sondas de shells/herramientas, cada paquete abierto como recién descargado con Defender activo, recorrido E2E completo sobre el ejecutable (con `-SingleFile`, también sobre el `.exe` único, copiado solo a una carpeta vacía), y la suite `focused` de regresiones (pie de Ajustes, Entornos y descargas, PATH, escribir tras redimensionar, entrada en cola, primera orden en pestañas nuevas ×3 y con la carrera forzada, casilla diminuta que crece, seguimiento del cursor en entradas largas, integridad horizontal, estilos ANSI, parpadeo del cursor, selección con el ratón, anchos Unicode, imágenes Sixel, sugerencias con el color elegido en Ajustes en cada shell, asistentes de IA con Claude Code de la app de escritorio y una acción de cmd en una sola línea, y apariencia: temas sobre la base neutra, recolorear todo, tema propio, paleta ANSI propia y Biblioteca abierta al marcar). |
| `-ReleaseValidation` | Todo lo anterior más el recorrido completo con vídeo, descargas reales con pip/npm/Deno/Bun/Go (necesita red), la auditoría completa del catálogo de dependencias y una instalación real del NSIS: un único aviso de UAC, comprobación de archivos, registro, accesos directos y binario, E2E sobre lo instalado y desinstalación verificada. Desde el 21-12 añade también (`-ExtraSuites`) las suites que antes iban a mano: `components` (eco e integridad con Clink y PSReadLine), `nuevas` (atajos, avisos, barrido de idiomas, casillas de Ajustes), `intermitentes` (las que fallaron a ratos, tres veces cada una, ~55 min), `entornos-opcionales` (gsudo, NSudo, asistentes de IA, clientes de bases de datos, k9s), `distribution` (prueba corta de la forma de distribución) y, la última, `admin-actions` (gsudo tecleado, actualizaciones de administrador y quitar y volver a poner Ant y Maven, sin UAC; hasta 2 h 30). Suma varias horas. Es el nivel que permite dar una release por buena. |
| `-QuickValidation` | Las mismas comprobaciones sin repetirlas: un solo recorrido completo, con vídeo y sobre la carpeta desempaquetada; la suite `distribution` (shells, un REPL, paneles y PATH) sobre lo instalado, que lleva los mismos archivos comprobados por hash; `focused`, descargas e instalador igual; y la auditoría solo recorre acción por acción en su segunda pasada, con menos fotogramas por segundo y sin segmentos nativos. Tarda alrededor de un tercio menos. |

`-ReleaseValidation`, `-QuickValidation` y la build por etapas pasan además,
antes de compilar, los trabajos de Windows de
[la suite GitHub](../pruebas/la-suite-github.md) en una copia limpia. Si GitHub
fuera a rechazar el commit, no se compila nada. `-NoGitHubSuite` la quita y
`-GitHubSuite` la añade a cualquier otro nivel.

### 10.1.1 Las distros en WSL1, aparte (23-12)

Si alguna distro está en **WSL1** (`wsl --list --verbose`, columna VERSION),
los E2E dejan fuera WSL entero y lo avisan al empezar («AVISO: se omite
WSL…»), con el motivo también en el informe (`environment-probe-skipped`). En
la VM de pruebas, el controlador de WSL1, `LXCORE.SYS` 10.0.26100.8521, tumbó
Windows siete veces en dos días con un pantallazo azul
**KMODE_EXCEPTION_NOT_HANDLED (0x1E)**. Siempre fue mientras los E2E abrían
pestañas y REPL de Ubuntu. El minidump del 22-12 lo señala: escritura
inválida (`c0000005`) en `LXCORE+0x8dd7d`, con el proceso `dash`
(`/bin/sh`). Con la misma distro en WSL2, que trae su propio núcleo de Linux
y no usa `LXCORE.SYS`, no se ha vuelto a caer.

- Lo recomendable es pasarla a WSL2: `wsl --set-version <distro> 2`. Hace
  falta el hipervisor de Windows (en una VM, la virtualización anidada).
- Para probar igualmente las distros en WSL1 está la suite **`wsl1`**, que
  no entra en ningún nivel: `npm run e2e:suite -- --suite wsl1 --binary
  <exe>` (o `E2E_ALLOW_WSL1=1`). **Puede tumbar Windows**: guarda el trabajo
  antes y, si cae, el minidump queda en `C:\Windows\Minidump` (si los
  volcados están activados: `CrashDumpEnabled` distinto de 0).
- `E2E_SKIP_WSL=1` sigue dejando fuera WSL por cualquier otro motivo.

### 10.2 Piezas sueltas y suites sin recompilar

Las piezas de `-ReleaseValidation` también se pueden pedir sueltas con
`-VideoTest`, `-DownloadTests`, `-DependencyAudit`, `-InstallerTest` y
`-ExtraSuites`, y
`-NoFocusedTests` omite la suite de regresiones. Las suites se ejecutan al
final, contra los artefactos ya firmados, y su resumen queda en
`artifacts/release-validation/WTerminal-<versión>-<fecha>/summary.md`. La
prueba del instalador se niega a actuar si ya hay un WTerminal instalado (no
toca la instalación del usuario) y deja el equipo como estaba. La build lo
avisa al empezar, porque una prueba omitida la deja con `NO-PUBLICAR.txt`; más
abajo está cómo completarla sin repetirla. Las suites
avisan si el procesador está cargado al empezar, porque los E2E dependen de
tiempos, y comprueban que el PATH del usuario queda idéntico.

Sin recompilar: `npm run e2e:suite -- --binary <wterminal.exe> --suite focused,video`
(`--list` muestra el catálogo, `--level release` lo selecciona todo y `--only appearance,shell-assist` repite solo esos escenarios) y
`npm run e2e:installer -- --installer release\WTerminal-<versión>-x64-setup.exe`.

Si la única validación pendiente es la del instalador, se desinstala WTerminal
(los ajustes se quedan) y se completa la misma build. `video` va con ella para
que también se grabe lo instalado:

```powershell
node scripts/run-e2e-suite.mjs --binary src-tauri\target\dist\WTerminal-<versión>\wterminal.exe --suite video,installer --installer release\WTerminal-<versión>-x64-setup.exe --release-dir src-tauri\target\dist\WTerminal-<versión> --out artifacts\release-validation\WTerminal-<etiqueta>-instalador
npm run report:build -- --label <etiqueta> --validation-dir artifacts\release-validation\WTerminal-<etiqueta> --validation-dir artifacts\release-validation\WTerminal-<etiqueta>-instalador --compile-report artifacts\builds\WTerminal-<versión>-<fecha>\e2e-desempaquetado\e2e-report.json --compile-report artifacts\builds\WTerminal-<versión>-<fecha>\e2e-portable\e2e-report.json --repeat-reason test
npm run report:build -- --label <etiqueta> --release --keys-dir <carpeta de claves>
```

El primero tiene que acabar en verde. El segundo rehace el informe con las dos
pasadas y lo dice en él; el tercero lo copia a `release\` y vuelve a firmar las
sumas. Entonces se borra `release\NO-PUBLICAR.txt`, que ya no dice la verdad.

Lo mismo sirve si una suite falló por algo ajeno a la aplicación (alguien usó el
ratón en la ventana de la prueba, o el fallo era de la prueba): se repite esa
suite sobre los mismos artefactos y el informe dice que antes falló. Si el fallo
es de la aplicación, no: hay que corregirla y volver a compilar.

### 10.3 La versión y los pasos de cada build

Al comenzar, los scripts de empaquetado preguntan la versión a generar y
proponen la actual; pulsar Enter la conserva. Se puede evitar el diálogo con
`-Version 1.0.0 -NonInteractive` en Windows o `--version 1.0.0` en Linux.

Cada script comprueba los requisitos, instala dependencias, pasa `npm run check`,
compila, monta el artefacto, hace una comprobación de humo (abre la app y mira
que no se cierre sola) y publica la release con su SHA-256 en `release/`.
Por defecto los builders publican ahí. `LTERMINAL_RELEASE_DIR` permite elegir
otra carpeta; las rutas relativas se resuelven desde la raíz del proyecto. Para
mantener la estructura estándar, usa `LTERMINAL_RELEASE_DIR="$PWD/release"`:
Linux y Windows cruzado publicarán en la única carpeta de artefactos del
proyecto.

### 10.4 El manifiesto y el volcado a disco

El manifiesto `SHA256SUMS.txt` se actualiza por artefacto y de forma atómica:
conserva los hashes de las demás arquitecturas, plataformas y perfiles de la
misma versión, y solo sustituye la entrada del archivo que se acaba de generar.
Las builds tampoco eliminan AppImage/ZIP anteriores del directorio de release.
En Windows, tras firmar, `Sync-PublishedFiles` vuelca a disco cada archivo de
`release\` (`FlushFileBuffers`): un apagado brusco a los pocos minutos de un
build dejó el instalador con su final a ceros y `SHA256SUMS.txt`, `.sig` y
`.sshsig` llenos de ceros porque Windows aún no los había escrito.

### 10.5 La comprobación de enlaces

La comprobación estricta de enlaces distingue HTTP de repositorios Git: las
URLs normales usan el timeout corto configurado y `git ls-remote` dispone de
hasta 30 segundos y reintentos propios, para no rechazar una build porque la
negociación de un repositorio grande tarde más que una petición web.
`git ls-remote` se lanza sin ayudantes de credenciales ni preguntas
(`credential.helper=`, `GIT_TERMINAL_PROMPT=0`, `GCM_INTERACTIVE=never`): un
repositorio inexistente o privado falla al instante como enlace roto en vez de
abrir Git Credential Manager y su inicio de sesión en el navegador en mitad del
build. Los tests de «Mi GitHub» usan la cuenta fixture `owner`.
También respeta la plataforma: las fuentes AUR no bloquean una build nativa de
Windows y sí se comprueban en Linux o dentro de WSL; las URLs fijas de fixtures
de tests y el esquema remoto de Tauri no se consideran dependencias de red del
build.
Los enlaces que solo son destinos informativos de una acción de usuario se
comprueban igualmente, pero están marcados como no bloqueantes: por ejemplo,
`www.codeweavers.com` se abre en el navegador y no aporta ningún archivo al
binario, y `ffmpeg.org` solo aparece en el mensaje que pide instalar ffmpeg a
mano (el builder lo instala con WinGet). Si ese tercero responde con timeout/5xx, el informe muestra un aviso y
la build estricta continúa; una URL que sí sea fuente o dependencia de build
sigue siendo un fallo estricto.

No se descargan las URL que no pueden ser destinos reales: hosts locales, los
dominios reservados para ejemplos y pruebas (`example.com`, `example.net`,
`example.org`, `.example`, `.test` e `.invalid`, RFC 2606 y 6761) y los
fragmentos sin dominio completo (`https://ex`, `https://xn--`) con los que los
tests de enlaces clicables trocean una URL. `scripts/verify-links.mjs`
comprueba esas reglas al arrancar.

Cada URL HTTP se prueba con HEAD y GET en dos intentos de 8 s
(`LTERMINAL_LINK_CHECK_TIMEOUT_MS`, `LTERMINAL_LINK_CHECK_RETRIES`). Si todos
agotan el plazo, un último GET con el triple de plazo decide antes de dar la
URL por caída: un servidor lento (ffmpeg.org tardó más de 8 s una vez y paró
una build de release en la VM) ya no detiene la build, y una URL caída de
verdad sigue fallando.

Si el equipo está temporalmente sin DNS o sin acceso a Internet, se puede
comprobar y compilar con `LTERMINAL_LINK_CHECK=warn npm run check` o anteponer
`LTERMINAL_LINK_CHECK=warn` a `npm run build`, `npm run dist:linux` o
`npm run dist:win:linux`. En ese modo las URLs y los registros externos quedan
marcados como avisos y no se consideran validados; para publicar una release
conviene repetir después el ciclo estricto con red disponible. En Windows
nativo, `windows\build.ps1 -AllowOfflineChecks` aplica este modo a toda la
build, incluidas las comprobaciones que lanza `prebuild`.

---

[← La batería ampliada, y los fallos que no paran la release](la-bateria-ampliada-y-los-fallos-que-no-paran-la-release.md) · [Resumen al final de la build →](resumen-al-final-de-la-build.md)
