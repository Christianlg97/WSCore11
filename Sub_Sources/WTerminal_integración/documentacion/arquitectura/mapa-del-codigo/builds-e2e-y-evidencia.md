# WTerminal · Builds, E2E y evidencia

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Mapa del código](README.md)

## Builds, E2E y evidencia

```mermaid
flowchart TD
    SRC["build-tools/build.ps1<br/>(menú) → windows/build.ps1"] --> CHK{"npm run check"}
    CHK -->|falla| STOP[Se para la build]
    CHK -->|pasa| PRE[scripts/prebuild.mjs]
    PRE --> FRONT[scripts/build-frontend.mjs → Vite]
    FRONT --> WIN[Invoke-TauriBuild → cargo/Tauri]
    WIN --> UN["Carpeta desempaquetada<br/>src-tauri/target/dist"]
    WIN --> INS[Instalador NSIS]
    WIN --> ZIP[ZIP portable]
    WIN -->|"solo con -SingleFile"| ONE["Portable de un solo archivo<br/>create-single-file-portable.mjs"]
    INS --> DL["windows/test-downloaded-packages.ps1<br/>abrir como recién descargado"]
    ZIP --> DL
    UN --> E2E["tests/e2e/smoke.mjs,<br/>directo y desde<br/>run-e2e-suite.mjs"]
    ONE --> E2E
    INS --> E2E
    E2E --> REPORT[Informe JSON y main.log]
    E2E --> MEDIA[Capturas, segmentos y MP4]
    MEDIA --> FRAMES["audit-video-frames.py<br/>extract-video-frames.py"]
    REPORT --> VERIFY{verify-e2e-report.mjs}
    FRAMES --> BLACK{"¿tramos en negro,<br/>huecos o vídeo cortado?"}
    VERIFY -->|"fases incompletas o<br/>errores en main.log"| FAIL["Suite en rojo:<br/>NO-PUBLICAR.txt se queda"]
    BLACK -->|sí| FAIL
    VERIFY -->|ok| OK[Suite en verde]
    BLACK -->|no| OK
    OK --> INF["build-report.mjs: informe de la versión,<br/>zip de adjuntos y plantilla por rellenar"]
    FAIL --> INF
```

`scripts/run-dependency-audit.mjs` ejecuta la variante de Dependencias;
`scripts/e2e-native-driver.mjs` conecta el WebView2 y controla captura nativa.
El informe funcional y las capturas son evidencias complementarias: el estado
`passed` de un JSON no certifica continuidad del MP4 ni ausencia de clipping,
saltos del cursor o parpadeos. La aprobación visual exige auditar el vídeo
completo de la misma build, con duración y segmentos correspondientes al E2E.

### Validación estandarizada

Los E2E no dependen de lo que tenga instalado el equipo. Se comprobó en la VM
con todo el catálogo instalado (75 programas de WinGet y más de 200
herramientas de pip, npm, cargo, go, dotnet, gem y cabal):

- el aviso «Hay actualizaciones disponibles… WinGet» no se consulta en pruebas
  (`package_updates_check` con `LTERMINAL_E2E_TESTING=1`; una prueba que lo
  necesite pone `LTERMINAL_E2E_PACKAGE_UPDATES=1`): en ventanas pequeñas
  tapaba las casillas que mide `tiny-grow`;
- `ai-environments` quita de su PATH las carpetas con un Claude Code u Ollama
  reales, que si no ganaban a los simulados, y se las oculta también al PATH
  persistente que la app vuelve a leer del registro
  (`LTERMINAL_E2E_HIDDEN_PATH_DIRS`, solo con `LTERMINAL_E2E_TESTING=1`);
  `ai-tui` hace lo mismo con Amp y Claude Code para usar el simulador, y
  `ai-real` usa precisamente las reales (una que no esté instalada se omite);
- la descarga real (`downloads`) se salta los gestores cuya variable de caché
  ya define el usuario (`userDefinedSkipped` en el informe): WTerminal respeta
  su carpeta y no hay nada que comprobar en la propia;
- los tests de Rust no suponen que falte una herramienta concreta (uno daba por
  hecho que Busted no estaba instalado), ni que Rust o Go estén ya en su
  carpeta de siempre: tres de `config/toolchain_store.rs` daban por hecho
  `~/.cargo`, `~/.rustup` y `~/go` y fallaron en la VM nueva (28-11), donde
  Rust se instaló en la carpeta propia y no había Go. Las pruebas de
  herramientas dejan fuera la categoría de toolchains
  (`SOLO_CACHES_DESCARGAS_E_IA`, `DE_FABRICA_SIN_TOOLCHAINS`); su regla la
  prueba `las_toolchains_solo_se_reubican_si_no_estaban_ya_instaladas`;
- `python-width` se omite, como `ai-real` con lo que falta, si no hay un Python
  de verdad en el PATH (`realPythonOnPath`): en un Windows limpio `python` es
  el alias de la Microsoft Store, que no abre ningún `>>>`;
- `fastfetch-matrix` da una línea del banner por cortada si llega a las
  columnas visibles de la casilla (`data-display-cols`), no a la fila más larga
  del texto: en la VM nueva «Sistema  Windows 11 IoT Enterprise 24H2» era la
  más larga y salía cortada en los 32 casos, hasta a 1360 px. Falla también si
  la shell se queja de la orden de limpiar: en Git Bash llegó un `lear` tras
  redimensionar y la prueba pasaba porque el banner seguía en su sitio.

`tests/e2e/suites.mjs` es el catálogo único de suites: `focused` (regresiones
enfocadas: pie de Ajustes, Entornos y descargas, PATH, escribir tras
redimensionar, entrada en cola, primera orden en pestañas nuevas ×3 y con la
carrera forzada, casilla diminuta que crece, seguimiento del cursor en
entradas largas, integridad horizontal, estilos ANSI, parpadeo del cursor,
selección con el ratón y enlaces clicables con Ctrl+clic, `terminal-links`, que
comprueba qué se pide abrir sin lanzar el navegador, y la paleta de comandos,
`command-palette`, que la maneja con el teclado y comprueba el efecto de cada
acción, las marcas de orden en cmd, PowerShell y Git Bash, `command-marks`,
renombrar pestañas y guardar la salida, `tab-tools`, el Intro con la ventana
minimizada, `hidden-enter` (una orden larga y una corta de PowerShell se tienen
que ejecutar aunque la ventana no se vea), y los permisos de administrador, `admin-permissions`, que recorre
también la ruta de NSudo a través de un gsudo simulado sin pedir nunca el
UAC; las shells de administrador DE VERDAD, `admin-real` (22-11): abre las de
gsudo y NSudo (cmd y PowerShell), pregunta a Windows si de verdad son
administrador (`net session` / `IsInRole`) y comprueba que empiezan en la
carpeta del usuario, con el prompt `C:\…#` que pone gsudo (en un equipo sin
UAC que pregunte; gsudo tarda hasta un minuto en abrir). Desde el 05-12 retrasa
el inventario 15 s (`LTERMINAL_E2E_DETECTION_DELAY_MS`) y abre el menú de
entornos con solo las shells: cuando llega el resto, ninguna opción ya pintada
se mueve y lo nuevo va detrás. Las distros WSL van en «Shells del sistema»,
detrás de Nushell y encima de NSudo y gsudo: en la build 106 su tanda llegó con
el menú abierto, bajó esas opciones y el clic en NSudo abrió «WSL: Ubuntu ·
fish». Con WSL en el equipo la prueba espera a esa tanda; el catálogo guardado
por otra build, `stale-catalog` (22-11): antes de abrir la app planta un
`install-actions-snapshot.json` «de otra build» con una orden falsa y exige
que la app lo tire, lo diga en el registro y no ofrezca esa orden (así se
coló la orden vieja de VirtualBox en la 82); además la sugerencia de importar repositorios al hacer `cd`,
`import-suggestion`; el tamaño de la interfaz escrito a mano (80, 137, 150,
200, 300 y 500 %, con el tope por el ancho de la ventana), con un control entero a la vista en
cada panel (también en la ventana mínima), la cabecera quieta al enfocar un
tema con el teclado y sus atajos, `ui-scale`; las IA de terminal a pantalla completa con un simulador
(`tests/e2e/fake-ai-tui.mjs`): ancho visible en su pestaña y al redimensionar,
lanzadas desde cmd en pantalla alternativa y en línea, sin parpadeo ni
bloqueo, y la shell intacta al salir, `ai-tui`; las IA reales que haya
instaladas (Claude Code, Gemini, Codex, OpenCode, Qwen, Amp) sin teclear
nada que inicie sesión, escribiendo sin enviar en las que ya enseñan su caja,
`ai-real`; la sugerencia del modo de bajo consumo en un equipo de 2 hilos
simulado, `low-power`; `python` tecleado en cmd, que pasa al ancho visible
mientras corre, vuelve a la reserva al salir y respeta la opción de Ajustes,
con el tiempo de una línea en cada modo registrado en el informe,
`python-width`; y el banner con fastfetch en cmd, PowerShell y Git Bash
a varios tamaños, `fastfetch-matrix`), `full`, `video`, `downloads` (descarga real,
necesita red), `dependency-audit`, `distribution` (prueba corta de una forma de
distribución) e `installer`. Un escenario puede llevar un bloque `quick` con las
variables y el límite del modo reducido (`--quick` o `--level quick`), que se
suman a las suyas sin cambiar el modo largo. `scripts/run-e2e-suite.mjs` las ejecuta
contra cualquier binario mediante `tests/e2e/run-scenario.mjs` (salida, informe
y log por escenario, límite de tiempo que mata el árbol de procesos) y escribe
`summary.json` y `summary.md`. No se detiene en el primer fallo, avisa si el
procesador está cargado y comprueba con `tests/e2e/windows-path-guard.mjs` que
el PATH del usuario (HKCU) queda idéntico, y con
`tests/e2e/powershell-profile-guard.mjs` que sus `profile.ps1` también. Si se lanza desde PowerShell 7, el
ejecutor, el smoke y la preparación de herramientas quitan el `PSModulePath`
heredado (`tests/e2e/powershell-env.mjs`): con él, el Windows PowerShell 5.1
que lanzan no podía cargar ni `Get-AuthenticodeSignature`.

`scripts/test-installer.mjs` prueba el NSIS de verdad con un único UAC: se
niega si ya hay un WTerminal instalado; si hay un `SHA256SUMS.txt` junto al
instalador, su huella debe coincidir antes de pedir el UAC (`installerIntegrity`:
un instalador dañado solo hacía que NSIS devolviera «código 2»);
`windows/test-installer-elevated.ps1`
instala en silencio y espera, se comprueban archivos, entrada de
desinstalación, accesos directos y que el ejecutable instalado es el de la
release salvo la marca `__TAURI_BUNDLE_TYPE_VAR_` que escribe el empaquetador,
se ejecuta el recorrido completo sobre lo instalado y se desinstala
verificando que no queda nada. Suelto, `node scripts/test-installer.mjs
--installer <setup.exe> --release-dir <carpeta desempaquetada> --video` graba
además ese recorrido sin repetir la suite `video`.

`windows/build.ps1` añade `focused` a la batería ampliada (salvo
`-NoFocusedTests`) y con `-ReleaseValidation` o `-QuickValidation` (o
`-VideoTest`, `-DownloadTests`, `-DependencyAudit`, `-InstallerTest`) el resto,
siempre contra los artefactos ya firmados. El resumen queda en
`artifacts/release-validation/WTerminal-<versión>-<fecha>/summary.md`; un
fallo o una validación omitida se listan al final y el código de salida es 1.
`scripts/test-e2e-suite.mjs` comprueba sin abrir la app el catálogo, los
niveles, los argumentos, el resumen y la comparación de binarios del
instalador.

---

[← Diagrama de paneles e IPC](diagrama-de-paneles-e-ipc.md) · [Mapa de scripts y pruebas →](mapa-de-scripts-y-pruebas.md)
