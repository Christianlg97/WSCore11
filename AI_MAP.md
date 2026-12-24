# AI_MAP — WinSlim 11 / WSCore

> Mapa operativo para agentes y mantenedores. Snapshot revisado el **2026-10-28** sobre el commit `f0480fb` (`main`). Si el código contradice este documento, prevalece el código y este mapa debe actualizarse en el mismo cambio.

## 1. Qué es este repositorio

Este árbol contiene las fuentes, scripts y payloads usados para construir y postconfigurar una imagen personalizada de Windows 11 x64 en español. No es una aplicación convencional ni ofrece un build reproducible con un único comando.

El contrato de despliegue es:

- `WSCore/` se integra en la imagen destino como `C:\WSCore`.
- `WinSlimLauncher/autounattend.xml` dirige Windows Setup.
- `WinSlimLauncher/PreOOBE.cmd` prepara el primer inicio de sesión.
- `StarExperienceV3/StartExperienceV3.1.ahk` es la fuente del orquestador de postinstalación.
- `WSCore/StartExperienceV3.exe` es el binario que realmente viaja en el payload.
- `WSCore/Components/Hooks/REGops/Reg-ops.reg` concentra la mayoría de políticas y ajustes declarativos.

Gran parte de `WSCore/` son instaladores, recursos o binarios de terceros. No se debe inferir que todo el contenido sea recompilable desde este repositorio.

## 2. Fuentes de verdad

Usar este orden cuando haya discrepancias:

1. **Comportamiento ejecutable:** [StartExperienceV3.1.ahk](StarExperienceV3/StartExperienceV3.1.ahk), los scripts invocados y [Reg-ops.reg](WSCore/Components/Hooks/REGops/Reg-ops.reg).
2. **Cadena de arranque:** [autounattend.xml](WinSlimLauncher/autounattend.xml), [PreOOBE.cmd](WinSlimLauncher/PreOOBE.cmd) y [wslauncher2.vbs](WSCore/Components/Hooks/WSLauncher/wslauncher2.vbs).
3. **Payload efectivo:** archivos bajo `WSCore/`.
4. **Historial:** [CHANGELOG.md](CHANGELOG.md) y Git.
5. **Documentación descriptiva:** [README.md](README.md), [StartExperienceV3_Documentation.md](StarExperienceV3/StartExperienceV3_Documentation.md) e `Installer_Customize/`.

El README y la documentación de StartExperience contienen referencias antiguas. No deben emplearse como prueba única del comportamiento actual.

## 3. Flujo de instalación

```mermaid
flowchart TD
    A[Windows Setup<br/>autounattend.xml] --> B[specialize<br/>activar Administrator/Administrador]
    B --> C[C:\Windows\Setup\Scripts\PreOOBE.cmd]
    C --> D[RunOnce: WSLauncher]
    D --> E[Inicio de sesión]
    E --> F[wslauncher2.vbs]
    F --> G[RunOnce: WSStartExperience]
    F --> H[Reinicio forzado]
    H --> I[Siguiente inicio de sesión]
    I --> J[C:\WSCore\StartExperienceV3.exe]
    J --> K[Registro, BCD, energía, red y Defender]
    K --> L[Dependencias, aplicaciones y personalización]
    L --> M[Selección manual de variante de Thorium]
    M --> N[Limpieza y RunOnce de autoborrado]
    N --> O[Reinicio final]
```

Detalles que forman parte del contrato:

- `autounattend.xml` selecciona `amd64`, `es-ES`, zona horaria `GMT Standard Time` e imagen índice `1`.
- Configura autologon de `Administrador` con contraseña vacía y un `LogonCount` muy alto.
- El XML llama al **CMD**, no a `PreOOBE.vbs`. El VBS es una alternativa no conectada al flujo actual.
- `PreOOBE.cmd` añade exclusiones de Defender, ajusta red y perfil Default y crea `HKLM\...\RunOnce\WSLauncher`.
- `wslauncher2.vbs` valida `C:\WSCore\StartExperienceV3.exe`, crea `RunOnce\WSStartExperience` y reinicia. Sale con código `10` si falta el EXE y `11` si no puede escribir RunOnce.
- StartExperience necesita interacción para elegir Thorium AVX2, AVX, SSE3 o AVX-512.
- El último reinicio deja un RunOnce que elimina los archivos `StartExperience*`/`StarExperience*` del payload.

## 4. Estructura del repositorio

```text
.
├── AI_MAP.md                    # Este mapa
├── README.md                    # Descripción pública; contiene datos desactualizados
├── CHANGELOG.md                 # Historial y sección Unreleased
├── WinSlimLauncher/             # Windows Setup, specialize y pre-OOBE
├── StarExperienceV3/            # Fuente AHK, documentación, icono y EXE de desarrollo
├── USBLinker/                   # Fuente C# y script de compilación de USBLinker.exe
├── WSCore/                      # Payload que se convierte en C:\WSCore
│   ├── StartExperienceV3.exe    # Orquestador desplegado
│   ├── Dependencies/            # Runtimes/DirectX; se consume durante la instalación
│   └── Components/              # Aplicaciones, hooks, recursos e instaladores
├── Installer_Customize/         # Recursos/notas para personalizar WinPE
├── Wallpaper/                   # Copia de recursos de fondo
├── Tests/                       # Pruebas de USBLinker y del limpiador de shaders
├── .OLD/                        # Backups históricos versionados; no son fuente activa
├── Base/                        # ISO base local ignorada por Git
├── Builds/                      # Salidas locales ignoradas por Git
└── Updates/                     # OTAs/updater locales ignorados por Git
```

### Contenido versionado y local

- Hay **358 archivos versionados** en este snapshot.
- `Base/`, `Builds/`, `Updates/`, ISOs, `desktop.ini` y `Fix_desktop_ini.cmd` están ignorados.
- `.OLD/` y `Tests/` sí están versionados.
- Git LFS gestiona los cuatro instaladores de Thorium y `WSCore/Dependencies/dotnetfx35.exe`.
- En este checkout, `dotnetfx35.exe` aparece como puntero LFS no hidratado; comprobar LFS antes de construir una imagen.
- `Updates/` puede existir localmente, pero no se puede asumir que esté disponible en otro clon o en CI.

## 5. Puntos de entrada y responsabilidades

| Ruta | Papel | Observaciones |
| --- | --- | --- |
| `WinSlimLauncher/autounattend.xml` | Respuesta de Windows Setup | Arquitectura, idioma, OOBE, autologon, índice de imagen y llamada a PreOOBE. |
| `WinSlimLauncher/PreOOBE.cmd` | Preparación activa de specialize | Es la copia invocada por el XML. |
| `Installer_Customize/$OEM$/$$/Setup/Scripts/PreOOBE.cmd` | Copia para árbol `$OEM$` | Actualmente es byte a byte idéntica a la anterior; mantenerlas sincronizadas. |
| `WinSlimLauncher/PreOOBE.vbs` | Alternativa de preparación | No está conectada al XML. |
| `WSCore/Components/Hooks/WSLauncher/wslauncher2.vbs` | Puente entre sesiones | Registra el EXE para la sesión siguiente y fuerza el reinicio. |
| `StarExperienceV3/StartExperienceV3.1.ahk` | Fuente principal | AutoHotkey v2, GUI GDI+, logging y secuencia de instalación. |
| `WSCore/StartExperienceV3.exe` | Ejecutable desplegado | Es el artefacto que usa el flujo real. |
| `WSCore/Components/Hooks/REGops/Reg-ops.reg` | Configuración central | UX, privacidad, seguridad, scheduler, GPU, red, energía, update y menús Toolbox. |
| `WSCore/Components/Hooks/USBLinker/StorageLinker_Install.ps1` | Instalador de USBLinker | Instala `USBLinker.exe` o, si no arranca, el monitor PowerShell embebido; registra tarea y se autoborra salvo `-KeepInstaller`. |
| `WSCore/Components/Hooks/USBLinker/USBLinker.exe` | Monitor nativo desplegado | Artefacto compilado y versionado; no editar a mano. |
| `USBLinker/USBLinker.cs` | Fuente del monitor nativo | C# 5 para el compilador incluido en .NET Framework 4.x. |
| `USBLinker/Build-USBLinker.ps1` | Compilación | Genera `USBLinker.exe` en el payload con el `csc.exe` de Windows. |
| `Tests/USBLinker/Test-USBLinker.ps1` | Suite aislada | Analiza el instalador como datos y prueba el monitor PowerShell sin tocar escritorio/tareas reales. |
| `Tests/USBLinker/Test-USBLinkerNative.ps1` | Suite aislada | Compila la fuente C# en memoria y prueba el monitor nativo, su compatibilidad con el PowerShell y el binario versionado. |
| `Tests/USBLinker/Update-USBLinker.ps1` | Instalador de desarrollo | Sí modifica un WinSlim instalado; tiene backup, `-Restore` y `-Status`. |

## 6. StartExperienceV3

### Entorno y helpers

- Calcula la raíz desde `%SystemDrive%\WSCore`; varias integraciones secundarias todavía fijan `C:\WSCore`.
- Log actual: `C:\WSCore\Logs\StarExperience_Log.txt`. El log anterior se elimina al iniciar.
- Se autoeleva si el proceso no es administrador.
- `RunAdmin(cmd)` ejecuta mediante `cmd.exe /c`, espera y registra el código de salida.
- `RunTI(cmd)` usa `NSudoLC.exe -U:T -P:E -Wait`; si NSudo falta, continúa como administrador.
- Los helpers suelen registrar el fallo y devolver el código, pero la secuencia general continúa. El mensaje final no prueba que todas las fases hayan terminado bien.

### Fases actuales

`ProgressMaxSteps := 39`. Hay 39 llamadas normales hasta `Hemos terminado.` y una llamada especial a `Reiniciando...` que no incrementa el contador.

Las fases se agrupan así:

1. **Sistema:** importar REG, BCD/timers, hipervisor, plan de energía, perfil Default y usuario actual.
2. **UX y políticas:** barra de tareas, búsqueda/telemetría, hibernación, SvcHost split, red, Defender y tareas programadas.
3. **Runtimes:** .NET Framework 4.8.1/3.5, Visual C++ x86/x64, .NET Desktop Runtime 8/9/10, DirectX y Java.
4. **Aplicaciones:** Twinkle Tray, tema/sonido, Thorium, Store, Lightshot, Open-Shell, USBLinker, EXEfinder, VLC y gadgets.
5. **Cierre:** reaplicar REG, limpiar instaladores/temporales/logs, registrar autoborrado y reiniciar.

El REG se importa varias veces y puede sobrescribir valores escritos antes por AHK. Para entender el valor final hay que leer la secuencia completa; por ejemplo, AHK escribe `VisualFXSetting=2`, mientras el REG contiene `VisualFXSetting=3` y se vuelve a importar después.

### Ciclo de vida destructivo del payload

No ejecutar StartExperience directamente desde el árbol de desarrollo. Durante una instalación correcta puede:

- borrar `WSCore/Dependencies`;
- borrar los instaladores de Thorium;
- borrar toda la carpeta `Components/Store`;
- borrar instaladores de Bright, Open-Shell, VLC y gadgets;
- vaciar temporales, caché de Windows Update y logs de Windows/Panther;
- eliminar su propio EXE tras el reinicio.

Por ello el flujo no es idempotente ni transaccional y debe probarse sobre una copia del payload dentro de una VM desechable.

## 7. Mapa de `WSCore/Components`

| Carpeta | Contenido/consumidor |
| --- | --- |
| `Bright/` | Instalador renombrado de Twinkle Tray; lo consume StartExperience. |
| `Browser/` | Instaladores Thorium por ISA; LFS; se elige uno manualmente y luego se borran. |
| `Drivers/` | Herramienta binaria de drivers; accesible mediante shortcuts, no instalada por el AHK. |
| `Gadgets/` | MSI de gadgets clásicos; lo instala y borra StartExperience. |
| `Media/` | Sonido de inicio y VLC. |
| `PowerPlan/` | `WinSlimBoost.pow`, importado bajo GUID fijo. |
| `ScreenShot/` | Instalador de Lightshot. |
| `StartMenu/` | Open-Shell, perfil XML, skins y recursos. |
| `Store/` | AppX/AppxBundle, licencias y `Add-Store.cmd`; la carpeta completa se borra al final. |
| `TaskSniper/` | Aplicación compilada y sonido; no hay fuente aquí. |
| `Uninstaller/` | Geek Uninstaller binario. |
| `Visuals/` | Tema, fondos, cursores, iconos, logo y botón Inicio. |
| `WinSlimCenter/` | Aplicación compilada; no hay fuente aquí. |
| `WinSlimUpdate/` | Aplicación compilada, DLLs, config y PDB; su fuente vive en otro proyecto. |
| `Hooks/` | Automatizaciones persistentes, menús contextuales, elevación y utilidades. |

### Mapa de hooks

| Hook | Función |
| --- | --- |
| `REGops/` | REG central y registro de WinSlim Toolbox. |
| `NSudo/` | Binarios/DLLs de elevación a TrustedInstaller. |
| `USBLinker/` | Instalador, monitor nativo `USBLinker.exe` y monitor PowerShell de respaldo para unidades USB/fijas secundarias. |
| `EXEfinder/` | Recorre unidades distintas de C: y crea accesos a EXE. |
| `SvcHostSplit/` | Calcula `SvcHostSplitThresholdInKB` desde la RAM instalada. |
| `StartupSoundHook/` | Reproduce `BootSound.wav` al inicio. |
| `ForceLocks/` | Bloqueo de Cross-Device Resume. |
| `WinSlimToolbox/` | Acciones VBS de permisos, limpieza, hardware, hipervisor, timer, formateo e iconos de la bandeja. `ShowTrayIcons.vbs /logon` corre en cada inicio de sesión desde `HKCU\...\Run\WinSlimTuner_TrayIcons`, activo por defecto vía `Reg-ops.reg` (también en el perfil Default); `HideTrayIcons.vbs` lo desactiva desde WinSlim Tuner®. |
| `SysInternals/` | Handle, PsExec y EmptyStandbyList empaquetados. |
| `Shortcuts/` | Accesos fijados por Open-Shell. |
| `WSActivate/` | Hook manual que descarga y ejecuta código remoto; no forma parte de StartExperience. |
| `AutoPageFile/` | Directorio vacío en el conjunto versionado actual; no está conectado al AHK. |

## 8. USBLinker

Los dos motores de USBLinker 25.1 comparten el manifiesto (`state.json`, formato 24.0), el mutex por usuario y `ready.json`.

- **El motor nativo** `USBLinker.exe` se ejecuta en un único proceso sin consola. Recibe `WM_DEVICECHANGE` en una ventana oculta de nivel superior y atiende la reanudación mediante `WM_POWERBROADCAST`. Calcula SHA-256 con `bcrypt.dll` y solo carga `mscorlib` y `System`.
- **El monitor PowerShell de respaldo** se incluye en el instalador como here-string. Usa WMI y depende de VBScript.

Ambos motores agrupan avisos durante un máximo de 500 ms y revisan las unidades al reanudar el sistema. Tras un cambio hacen dos comprobaciones espaciadas 2 y 5 s. En reposo comprueban las letras y la disponibilidad de medios cada 60 s. La revisión completa cada 300 s sustituye al sondeo coincidente. Si falta la suscripción de volumen de WMI, PowerShell comprueba cada 3 s hasta recuperarla. Los errores se reintentan con esperas de 1, 2, 5, 15, 30 y hasta 60 s.

El instalador:

- requiere Windows PowerShell 5.1 y administrador;
- espera `USBLinker.exe` junto a sí mismo (así lo coloca el payload) y comprueba su versión de archivo;
- prueba primero el motor nativo y, si el binario no está disponible, falla su instalación o no confirma el arranque, instala `USB_Monitor.ps1` y `StartMonitor.vbs` y registra la tarea con ellos;
- abandona el intento nativo a los 15 s si el proceso ni siquiera aparece (bloqueado al lanzarse);
- si no hay sesión de escritorio durante la instalación, registra el motor disponible y difiere el primer arranque al inicio de sesión;
- no exige VBScript si el motor nativo está disponible;
- registra la tarea `WinSlim_USB_Monitor` para el grupo Users, con prioridad 7 (por debajo de lo normal);
- guarda estado por usuario en `%LOCALAPPDATA%\WinSlim\USBLinker`;
- crea accesos propios en el escritorio con manifiesto, hash y marcador de propiedad;
- migra una vez los shortcuts heredados de v23.3;
- se elimina a sí mismo tras instalar, salvo que se use `-KeepInstaller`; el binario se queda.

El binario se compila una sola vez al preparar WinSlim y se versiona; no se compila en cada equipo. Compilar en destino haría único cada ejecutable para la reputación de los antivirus y se parece a la técnica "compilar tras la entrega" que vigilan.

Pruebas aisladas:

```powershell
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\Tests\USBLinker\Test-USBLinker.ps1
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\Tests\USBLinker\Test-USBLinkerNative.ps1
```

La suite PowerShell contiene 30 casos, incluido un rechazo simulado del Programador de tareas. La nativa contiene 33 casos y comprueba la compatibilidad del manifiesto entre motores, `ready.json`, enlaces simbólicos, archivos de solo lectura y el binario versionado. Ambas usan temporales y no modifican el escritorio, el registro ni las tareas reales.

Pruebas sobre una instalación real —estas sí mutan el sistema y piden elevación—:

```powershell
# Instalar/reinstalar la fuente actual y conservar backup de la versión previa
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Tests\USBLinker\Update-USBLinker.ps1

# Consultar estado
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Tests\USBLinker\Update-USBLinker.ps1 -Status

# Restaurar el backup original
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Tests\USBLinker\Update-USBLinker.ps1 -Restore
```

## 9. Build, integración y validación

### StartExperience

No hay proyecto de compilación, lockfile ni CI. La fuente usa sintaxis AutoHotkey v2 y debe compilarse para x64. El compilador no estaba disponible en `PATH` al revisar este snapshot.

Flujo esperado para un cambio:

1. Editar `StarExperienceV3/StartExperienceV3.1.ahk`.
2. Si se añade o elimina una fase normal, ajustar `ProgressMaxSteps`.
3. Compilar con Ahk2Exe: base `AutoHotkey64.exe` v2.0.33, icono `StarExperienceV3/experience.ico` y compresión UPX (`/compress 2`), la misma configuración del EXE actual.
4. Colocar el resultado desplegable en `WSCore/StartExperienceV3.exe`.
5. Probar desde una copia completa de `WSCore` en una VM con snapshot.
6. Revisar `C:\WSCore\Logs\StarExperience_Log.txt`, el estado efectivo del sistema y todos los reinicios.

`WSCore/StartExperienceV3.exe` está compilado desde el `StartExperienceV3.1.ahk` actual con esa configuración (versión de archivo `2.0.33`, SHA-256 `0A7CD0CB…338A`). Si se edita el AHK sin recompilar, dejan de corresponderse.

### PreOOBE

Si cambia `WinSlimLauncher/PreOOBE.cmd`, replicar el cambio en `Installer_Customize/$OEM$/$$/Setup/Scripts/PreOOBE.cmd` y comprobar que siguen siendo idénticos.

```powershell
Get-FileHash -Algorithm SHA256 `
  .\WinSlimLauncher\PreOOBE.cmd, `
  '.\Installer_Customize\$OEM$\$$\Setup\Scripts\PreOOBE.cmd'
```

### Comprobaciones mínimas antes de entregar

```powershell
git status --short

# Parsear los XML principales
[xml](Get-Content -Raw .\WinSlimLauncher\autounattend.xml) | Out-Null
[xml](Get-Content -Raw .\WSCore\Components\StartMenu\Settings.xml) | Out-Null

# Ejecutar las suites seguras disponibles
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass `
  -File .\Tests\USBLinker\Test-USBLinker.ps1
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass `
  -File .\Tests\USBLinker\Test-USBLinkerNative.ps1

# Verificar objetos LFS necesarios
git lfs ls-files
```

La validación completa requiere una VM. No existe una prueba automatizada para REG, BCD, Store, instaladores, asociaciones, OOBE o el ciclo entero de reinicios.

## 10. Recetas de cambio

### Añadir o cambiar una fase de postinstalación

- Modificar el AHK, no el EXE a mano.
- Usar `RunAdmin` o `RunTI` según el contexto y registrar el resultado.
- Evitar rutas de perfil fijas; preferir variables de entorno y helpers AHK.
- Actualizar `ProgressMaxSteps` si cambia el número de fases.
- Considerar el orden de las reimportaciones de REG.
- Añadir la nota correspondiente a `CHANGELOG.md` bajo `Unreleased`.

### Cambiar una política o tweak

- Buscar el valor tanto en el AHK como en `Reg-ops.reg` antes de editar.
- Comprobar HKLM, HKCU y la transformación para `HKU\DefUser`.
- Documentar efecto, compatibilidad y forma de verificar el valor final.
- No presentar un tweak como mejora de rendimiento sin medición reproducible.

### Actualizar un instalador o binario

- Identificar versión, arquitectura, procedencia y argumentos silenciosos.
- Comprobar si StartExperience borra el archivo y cuándo.
- Revisar licencia y redistribución; la licencia MIT del proyecto no cubre automáticamente terceros.
- Usar Git LFS para binarios grandes y verificar que el objeto esté hidratado.
- Probar instalación, código de salida, ruta final y cleanup en VM.

### Cambiar la limpieza de shaders

- `WSCore/Components/Hooks/WinSlimToolbox/WinSlim_Ultra_CacheCleaner.vbs` es autónomo y usa UTF-16LE con BOM y CRLF. `CleanShaders` cuenta las raíces compartidas sin recorrerlas. `WriteShaderScript` genera un auxiliar de Windows PowerShell 5.1 solo para Steam.
- Solo son candidatas las carpetas numéricas bajo `steamapps\shadercache`. Se contrastan las bibliotecas accesibles, los manifiestos, los directorios instalados y los perfiles locales. Para limpiar por inactividad, el manifiesto y al menos un perfil deben aportar fechas de uso válidas anteriores al límite de 90 días. Una señal reciente protege el juego o el archivo.
- `%LOCALAPPDATA%\WinSlim\ShaderHistory.json` registra hasta 4096 juegos con caché, con un límite de 2 MB. Un huérfano debe haber figurado como instalado. La ausencia se confirma en dos ejecuciones separadas al menos 14 días. `/dryrun` respeta el historial. No se borran cachés de Steam si el cliente está abierto o falta una biblioteca.
- Para validar, ejecutar `powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\Tests\CacheCleaner\Test-ShaderCache.ps1`. La prueba aísla el paso de shaders y usa archivos sintéticos en una carpeta temporal.

### Cambiar USBLinker

- Un cambio de comportamiento va en los dos motores: `USBLinker/USBLinker.cs` y el monitor embebido en `StorageLinker_Install.ps1`.
- Tras editar el C#, recompilar con `USBLinker/Build-USBLinker.ps1` y versionar el `USBLinker.exe` resultante.
- Si cambia la versión, actualizarla a la vez en `Monitor.ProductVersion` y los atributos de ensamblado del C#, en `$ProductVersion` y el monitor embebido del instalador, y en `$ExpectedVersion` de `Update-USBLinker.ps1`. La suite nativa comprueba que coincidan.
- Ejecutar siempre las dos suites aisladas (30 + 33 casos).
- Ningún archivo del payload puede llevar la marca de la web (`Zone.Identifier`). WinSlim fija por directiva la política `Unrestricted`, que pide confirmación para scripts descargados, y el instalador oculto de StartExperience se quedaría esperando. Quitarla con `Unblock-File`; la suite nativa lo comprueba para el instalador y el binario.
- Usar `Update-USBLinker.ps1` solo en una instalación de prueba y conservar la ruta de restauración.

## 11. Riesgos y límites

- El proyecto modifica HKLM/HKCU, BCD, tareas, servicios/políticas, Defender, energía, red, permisos y asociaciones.
- `RunTI` puede ejecutar como TrustedInstaller.
- Se desactivan hipervisor/HVCI y distintas protecciones o comportamientos predeterminados; esto afecta compatibilidad y postura de seguridad.
- Se usan `ExecutionPolicy Bypass`, utilidades privilegiadas y binarios de terceros.
- `WSActivate/Win-activate.cmd` ejecuta `irm https://get.activated.win | iex`; nunca invocarlo como parte de pruebas automáticas.
- El updater local ignorado `Updates/WinSlim Updates Source/WinSlimUpdate.vbs` vacía el destino antes de descargar un ZIP `Latest`, sin hash fijado ni rollback transaccional.
- No hay rollback general de StartExperience. WinRE se deja intacto, pero eso no equivale a un snapshot ni a una recuperación verificada.
- La limpieza final reduce evidencia diagnóstica al borrar logs y Panther.
- No ejecutar scripts de instalación o Toolbox sobre la máquina de desarrollo salvo petición expresa y con un objetivo exacto.

## 12. Discrepancias conocidas

Estas diferencias deben resolverse o mantenerse visibles; no deben ocultarse en nuevas contribuciones:

- El README todavía enlaza `WSCore_DEV/WSCore`; la ruta real es `WSCore/`.
- El build efectivo declarado en el REG es `R1.6 - P-2.3.1_251026_Rev.74`; README y changelog muestran identificadores diferentes.
- El README habla de 44/46 pasos; el AHK actual implementa 39 fases más el mensaje especial de reinicio.
- La documentación dice que se configuran 227 servicios, pero el AHK y el REG actuales no contienen esa tabla de inicio de servicios.
- La documentación antigua da `C:\WSCore\StarExperienceV3_LOG.txt`; la ruta real es `C:\WSCore\Logs\StarExperience_Log.txt`.
- El README describe `DISM /ResetBase`; el AHK actual no contiene esa llamada.
- Los dos EXE de StartExperience tienen hashes y versiones distintos.
- `PreOOBE.cmd` tiene dos copias activamente mantenidas; hoy son idénticas.
- El AHK conserva fallbacks a `WSCore(Dev)` y `WSCore_DEV` que no existen en este árbol.
- EXEfinder fija el perfil base `C:\Users\Administrador`; limita la portabilidad.
- `Hooks/AutoPageFile/` está vacío y no existe una fase activa de AutoPageFile.

## 13. Reglas para futuros agentes

1. Leer este mapa, comprobar `git status` y abrir los archivos directamente implicados antes de cambiar nada.
2. No ejecutar el pipeline en el host: usar una copia y una VM con snapshot.
3. No editar ni regenerar binarios si la tarea solo pide documentación o análisis.
4. No tratar `Base/`, `Builds/` o `Updates/` como entradas reproducibles: son estado local ignorado.
5. No modificar `.OLD/` salvo una tarea histórica explícita.
6. No atribuir funciones internas a un EXE sin fuente basándose solo en su nombre.
7. Mantener sincronizados fuente, payload, progreso, logs, changelog y documentación afectada.
8. Verificar el estado final, no solo el código de salida: muchos comandos silencian errores o permiten continuar.
9. Conservar los cambios ajenos del worktree y evitar limpiezas destructivas del repositorio.
10. Cuando cambie la arquitectura o una discrepancia de esta lista, actualizar `AI_MAP.md` en el mismo commit.
