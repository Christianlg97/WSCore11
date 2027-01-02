# AI_MAP — WinSlim 11 / WSCore

> Mapa operativo para agentes y mantenedores. Estructura revisada el **24 de diciembre de 2026** en `main` (`c212118`). Si el código contradice este mapa, comprobar la implementación y actualizar la documentación afectada.

## 1. Qué es este repositorio

Este árbol contiene las fuentes, scripts y payloads usados para construir y postconfigurar una imagen personalizada de Windows 11 x64 en español. No es una aplicación convencional ni ofrece un build reproducible con un único comando.

La versión que declara [Reg-ops.reg](WSCore/Components/Hooks/REGops/Reg-ops.reg) es `R1.6 - P-2.4.1_241226_Rev.91`, con manifiesto `WS11OTA_2.4.1`. La reorganización cambia el lugar donde se editan los archivos. El sistema instalado sigue esperando `C:\WSCore` y `C:\Windows\Setup\Scripts\PreOOBE.cmd`.

## 2. Fuentes de verdad

| Para comprobar… | Consultar |
| --- | --- |
| El arranque de Setup | [autounattend.xml](Sub_Sources/Custom_ISO_Post-Install/autounattend.xml), [PreOOBE.cmd](Sub_Sources/Custom_ISO_Post-Install/$OEM$/$$/Setup/Scripts/PreOOBE.cmd) y [wslauncher2.vbs](WSCore/Components/Hooks/WSLauncher/wslauncher2.vbs). |
| El orden de ejecución y las políticas | [StartExperienceV3.1.ahk](Sub_Sources/Custom_ISO_Post-Install/StarExperienceV3/StartExperienceV3.1.ahk), los scripts que llama y [Reg-ops.reg](WSCore/Components/Hooks/REGops/Reg-ops.reg). |
| Qué recibe el usuario | El contenido de [WSCore](WSCore/) y los archivos integrados en el medio. Varias aplicaciones se distribuyen como binarios sin sus fuentes. |
| El historial de un archivo | `git log --follow -- ruta/al/archivo` desde la raíz. El [resumen de cambios](README.md#changelog) recoge las revisiones principales. |
| El procedimiento de integración | [README](README.md#despliegue), [guía del orquestador](Sub_Sources/Custom_ISO_Post-Install/StarExperienceV3/StartExperienceV3_Documentation.md) y [recursos visuales](Custom_Visuals/README.md). |

## 3. Flujo de instalación

```mermaid
flowchart TD
    A[Windows Setup<br/>autounattend.xml] --> B[specialize<br/>activar Administrator/Administrador]
    B --> C[C:\Windows\Setup\Scripts\PreOOBE.cmd]
    C --> D[RunOnce: WSLauncher]
    D --> E[Inicio de sesión]
    E --> F[wslauncher2.vbs]
    F --> G[RunOnce: WSStartExperience]
    G --> H[Reinicio forzado]
    H --> I[Siguiente inicio de sesión]
    I --> J[C:\WSCore\StartExperienceV3.exe]
    J --> K[Registro, BCD, energía, red y Defender]
    K --> L[Dependencias, aplicaciones y personalización]
    L --> M[Variante de Thorium según la CPU]
    M --> N[Limpieza y RunOnce de autoborrado]
    N --> O[Reinicio final]
```

Detalles que forman parte del contrato:

- `autounattend.xml` selecciona `amd64`, `es-ES`, zona horaria `GMT Standard Time` e imagen índice `1`.
- Configura autologon de `Administrador` con contraseña vacía y un `LogonCount` muy alto.
- En `specialize` el XML llama al CMD de `Windows\Setup\Scripts`. Los archivos de `PreOOBE_Backup/` quedan fuera de esa cadena.
- `PreOOBE.cmd` añade exclusiones de Defender, ajusta red y perfil Default y crea `HKLM\...\RunOnce\WSLauncher`.
- `wslauncher2.vbs` valida `C:\WSCore\StartExperienceV3.exe`, crea `RunOnce\WSStartExperience` y reinicia. Sale con código `10` si falta el EXE y `11` si no puede escribir RunOnce.
- StartExperience elige Thorium AVX-512, AVX2, AVX o SSE3 con `IsProcessorFeaturePresent`, sin preguntar.
- El último reinicio deja un RunOnce que elimina los archivos `StartExperience*`/`StarExperience*` del payload.

## 4. Estructura del repositorio

Todas las rutas de desarrollo parten de la raíz del repositorio. El [árbol del README](README.md#estructura-del-repositorio) resume la distribución. Para localizar qué hay que editar y dónde se utiliza, seguir esta tabla.

| Directorio | Contenido y destino |
| --- | --- |
| [Sub_Sources/Custom_ISO_Post-Install](Sub_Sources/Custom_ISO_Post-Install/) | XML de Setup, árbol `$OEM$` del medio, respaldos de PreOOBE y fuente de StartExperience. |
| [Sub_Sources/USBLinker](Sub_Sources/USBLinker/) | Fuente C# y script de compilación del monitor. La salida va a `WSCore/Components/Hooks/USBLinker/`. |
| [Custom_Visuals](Custom_Visuals/) | Recursos de WinPE, `Web/`, `Wallpaper/`, `Insignia_Winver/` y otra copia de `$OEM$`. Integrar cada recurso en su destino según la guía. |
| [WSCore](WSCore/) | Copiar el contenido a `C:\WSCore`. Incluye el orquestador, `Components/` y `Dependencies/`. |
| [Tests](Tests/) | Pruebas de USBLinker y shaders. `Update-USBLinker.ps1` modifica una instalación real. |
| [.OLD](.OLD/) | Copia histórica de `WinSlimBoost.pow`. El plan activo está en [Components/PowerPlan](WSCore/Components/PowerPlan/). |

### Contenido versionado y local

- El repositorio incluye [README.md](README.md), [AI_MAP.md](AI_MAP.md), [LICENSE](LICENSE), `img0.jpg` y dos utilidades CMD para los archivos INI de Drive. Ninguno de estos archivos de la raíz interviene en la cadena de arranque descrita arriba.
- [.gitignore](.gitignore) excluye `Base/`, `Builds/`, `Updates/`, las ISO, `desktop.ini`, `Thumbs.db` y `fix_desktop_ini.cmd`. La copia local puede contener materiales que falten en otro clon.
- [.gitattributes](.gitattributes) asigna a Git LFS los instaladores de Thorium y `WSCore/Dependencies/dotnetfx35.exe`. Verificar los objetos antes de preparar una imagen. Para habilitar .NET 3.5 el AHK usa DISM con [Dependencies/sxs](WSCore/Dependencies/sxs/).

## 5. Puntos de entrada y responsabilidades

| Ruta | Papel | Observaciones |
| --- | --- | --- |
| `Sub_Sources/Custom_ISO_Post-Install/autounattend.xml` | Respuesta de Windows Setup | Arquitectura, idioma, OOBE, autologon, índice de imagen y llamada a PreOOBE. |
| `Sub_Sources/Custom_ISO_Post-Install/$OEM$/$$/Setup/Scripts/PreOOBE.cmd` | Preparación en `specialize` | Integrar el árbol `$OEM$` en `sources\$OEM$` del medio. |
| `Custom_Visuals/$OEM$/$$/Setup/Scripts/PreOOBE.cmd` | Segunda copia de integración | Compararla con la anterior antes de montar el medio. Ambas se dirigen al mismo archivo de Windows. |
| `Sub_Sources/Custom_ISO_Post-Install/PreOOBE_Backup/` | Respaldo | Incluye `PreOOBE.cmd` y la variante `PreOOBE.vbs`. |
| `WSCore/Components/Hooks/WSLauncher/wslauncher2.vbs` | Puente entre sesiones | Registra el EXE para la sesión siguiente y fuerza el reinicio. |
| `Sub_Sources/Custom_ISO_Post-Install/StarExperienceV3/StartExperienceV3.1.ahk` | Fuente principal | AutoHotkey v2, GUI GDI+, logging y secuencia de instalación. |
| `WSCore/StartExperienceV3.exe` | Ejecutable desplegado | Es el artefacto que usa el flujo real. |
| `WSCore/Components/Hooks/REGops/Reg-ops.reg` | Configuración central | UX, privacidad, seguridad, scheduler, GPU, red, energía, update y menús Toolbox. |
| `WSCore/Components/Hooks/USBLinker/StorageLinker_Install.ps1` | Instalador de USBLinker | Instala `USBLinker.exe` o, si no arranca, el monitor PowerShell embebido; registra tarea y se autoborra salvo `-KeepInstaller`. |
| `WSCore/Components/Hooks/USBLinker/USBLinker.exe` | Monitor nativo desplegado | Artefacto compilado y versionado; no editar a mano. |
| `Sub_Sources/USBLinker/USBLinker.cs` | Fuente del monitor nativo | C# 5 para el compilador incluido en .NET Framework 4.x. |
| `Sub_Sources/USBLinker/Build-USBLinker.ps1` | Compilación | Usa `csc.exe` de Windows. Indicar `-OutputPath` para escribir en el directorio desplegable. |
| `Tests/CacheCleaner/Test-ShaderCache.ps1` | Pruebas de shaders | Ejecuta el paso de limpieza en una copia temporal con datos sintéticos. |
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

`ProgressMaxSteps := 40`. Hay 40 llamadas normales hasta `Hemos terminado.` y una llamada especial a `Reiniciando...` que no incrementa el contador.

Las fases se agrupan así:

1. **Sistema:** importar REG, BCD/timers, hipervisor, plan de energía, perfil Default y usuario actual.
2. **UX y políticas:** barra de tareas, búsqueda/telemetría, hibernación, SmartPageFile, SvcHostSplit, inicio de siete servicios, red, Defender y tareas programadas.
3. **Runtimes:** .NET Framework 4.8.1/3.5, Visual C++ x86/x64, .NET Desktop Runtime 8/9/10, DirectX y Java.
4. **Aplicaciones:** Twinkle Tray, tema/sonido, Thorium, Store, Lightshot, Open-Shell, USBLinker, EXEfinder, VLC y gadgets.
5. **Cierre:** reaplicar REG, limpiar instaladores/temporales/logs, registrar autoborrado y reiniciar.

El REG se importa varias veces y puede sobrescribir valores escritos antes por AHK. Para entender el valor final hay que leer la secuencia completa; por ejemplo, AHK escribe `VisualFXSetting=2`, mientras el REG contiene `VisualFXSetting=3` y se vuelve a importar después.

### Archivos que consume la instalación

Probar StartExperience sobre una copia de `WSCore/` en una VM con instantánea. La instalación puede realizar las siguientes operaciones.

- Vaciar `WSCore/Dependencies` y recrear la carpeta.
- Borrar la carpeta `Components/Store` y los instaladores de Thorium, Bright, Open-Shell, VLC y gadgets.
- Vaciar temporales, caché de Windows Update y registros de Windows y Panther.
- Eliminar su propio EXE tras el reinicio.

Para repetir la instalación hay que recuperar el estado inicial de la VM y del contenido desplegado.

## 7. Mapa de `WSCore/Components`

| Carpeta | Contenido/consumidor |
| --- | --- |
| `Bright/` | Instalador renombrado de Twinkle Tray; lo consume StartExperience. |
| `Browser/` | Instaladores Thorium por ISA; LFS; se instala el más avanzado que admite la CPU y luego se borran. |
| `Drivers/` | Herramienta binaria de drivers; accesible mediante shortcuts, no instalada por el AHK. |
| `Gadgets/` | MSI de gadgets clásicos; lo instala y borra StartExperience. |
| `Media/` | Sonido de inicio y VLC. |
| `PowerPlan/` | `WinSlimBoost.pow`, importado bajo GUID fijo. |
| `ScreenShot/` | Instalador de Lightshot. |
| `StartMenu/` | [OpenShellInstall.cmd](WSCore/Components/StartMenu/OpenShellInstall.cmd), `OpenShellSetup.msi`, `Settings.xml`, skins y accesos. El CMD instala `ADDLOCAL=StartMenu` y copia los anclados desde `Hooks/Shortcuts/`. |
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
| `AutoPageFile/` | `WinSlim_SmartPageFile.vbs` se invoca desde el AHK y gestiona la paginación y Adaptive Boot. `WinSlim_RestorePageFile.vbs` permite restaurar la configuración. |
| `WSLauncher/` | `wslauncher2.vbs` registra el EXE en RunOnce y solicita el reinicio. |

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

El binario se compila al preparar WinSlim y se distribuye ya compilado. El cambio de directorio afecta a las rutas predeterminadas de dos scripts. Desde la raíz, indicar `-OutputPath` para la compilación y `-SourcePath` para la prueba nativa.

### Compilar USBLinker

Esta orden sobrescribe el ejecutable del proyecto. Usarla únicamente al actualizar la fuente C#.

```powershell
$destino = Join-Path $PWD 'WSCore\Components\Hooks\USBLinker\USBLinker.exe'
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\Sub_Sources\USBLinker\Build-USBLinker.ps1 -OutputPath $destino
```

### Pruebas aisladas de USBLinker

```powershell
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\Tests\USBLinker\Test-USBLinker.ps1
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\Tests\USBLinker\Test-USBLinkerNative.ps1 -SourcePath .\Sub_Sources\USBLinker\USBLinker.cs
```

La suite PowerShell contiene 30 casos, incluido un rechazo simulado del Programador de tareas. La nativa contiene 33 casos y comprueba la compatibilidad del manifiesto entre motores, `ready.json`, enlaces simbólicos, archivos de solo lectura y el binario versionado. Ambas usan temporales y no modifican el escritorio, el registro ni las tareas reales.

### Pruebas sobre una instalación real

Reservar este procedimiento para una instalación de prueba. La instalación y la restauración requieren elevación y modifican el sistema.

```powershell
# Instalar/reinstalar la fuente actual y conservar backup de la versión previa
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Tests\USBLinker\Update-USBLinker.ps1

# Consultar estado
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Tests\USBLinker\Update-USBLinker.ps1 -Status

# Restaurar el backup original
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Tests\USBLinker\Update-USBLinker.ps1 -Restore
```

## 9. Compilación, integración y validación

### StartExperience

1. Editar [StartExperienceV3.1.ahk](Sub_Sources/Custom_ISO_Post-Install/StarExperienceV3/StartExperienceV3.1.ahk). Al añadir o eliminar fases normales, ajustar `ProgressMaxSteps`.
2. Compilar con Ahk2Exe y una base AutoHotkey v2 x64. Usar [experience.ico](Sub_Sources/Custom_ISO_Post-Install/StarExperienceV3/experience.ico) como icono. La receta histórica usa UPX (`/compress 2`).
3. Colocar el resultado en `WSCore/StartExperienceV3.exe`. El EXE de esta revisión declara la versión de archivo `2.0.35`. El número de versión por sí solo no permite identificar la revisión del AHK utilizada.
4. Probar desde una copia completa de `WSCore/` en una VM con instantánea. Revisar `C:\WSCore\Logs\StarExperience_Log.txt`, los reinicios y el estado efectivo del sistema.

### PreOOBE

El XML señala una ruta del sistema instalado, `C:\Windows\Setup\Scripts\PreOOBE.cmd`. Para preparar el medio, tomar como referencia el [árbol de postinstalación](Sub_Sources/Custom_ISO_Post-Install/$OEM$/). Si se modifica el CMD integrado, revisar también la [copia bajo Custom_Visuals](Custom_Visuals/$OEM$/). El directorio [PreOOBE_Backup](Sub_Sources/Custom_ISO_Post-Install/PreOOBE_Backup/) sirve como respaldo y puede conservar una versión anterior.

Desde la raíz, comparar los dos archivos de integración en PowerShell. Las comillas simples conservan los signos `$` de las rutas.

```powershell
$copias = @(
    '.\Sub_Sources\Custom_ISO_Post-Install\$OEM$\$$\Setup\Scripts\PreOOBE.cmd'
    '.\Custom_Visuals\$OEM$\$$\Setup\Scripts\PreOOBE.cmd'
)
$hashes = Get-FileHash -LiteralPath $copias -Algorithm SHA256 -ErrorAction Stop
$hashes | Format-List Path, Hash
if ($hashes[0].Hash -ne $hashes[1].Hash) { throw 'Las copias de integración de PreOOBE difieren.' }
```

### Comprobaciones antes de entregar

Ejecutar desde la raíz y revisar el resultado de cada comando. Para USBLinker, ejecutar las [dos pruebas aisladas](#pruebas-aisladas-de-usblinker) de la sección anterior.

```powershell
git status --short
[xml](Get-Content -Raw -LiteralPath '.\Sub_Sources\Custom_ISO_Post-Install\autounattend.xml') | Out-Null
[xml](Get-Content -Raw -LiteralPath '.\WSCore\Components\StartMenu\Settings.xml') | Out-Null
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\Tests\CacheCleaner\Test-ShaderCache.ps1
git lfs ls-files
```

En la lista de LFS, `*` identifica el contenido disponible y `-` indica que el archivo es un puntero. Revisar los objetos necesarios antes de empaquetar el contenido de `WSCore/`. Una VM permite validar REG, BCD, Store, instaladores, asociaciones, OOBE y el ciclo completo de reinicios.

## 10. Recetas de cambio

### Añadir o cambiar una fase de postinstalación

- Modificar el AHK, no el EXE a mano.
- Usar `RunAdmin` o `RunTI` según el contexto y registrar el resultado.
- Evitar rutas de perfil fijas; preferir variables de entorno y helpers AHK.
- Actualizar `ProgressMaxSteps` si cambia el número de fases.
- Considerar el orden de las reimportaciones de REG.
- Actualizar la [guía del orquestador](Sub_Sources/Custom_ISO_Post-Install/StarExperienceV3/StartExperienceV3_Documentation.md) y el [resumen de cambios](README.md#changelog) cuando corresponda.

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

- Un cambio de comportamiento va en los dos motores: `Sub_Sources/USBLinker/USBLinker.cs` y el monitor embebido en `StorageLinker_Install.ps1`.
- Tras editar el C#, [compilar USBLinker](#compilar-usblinker) con `-OutputPath` y versionar el `USBLinker.exe` resultante.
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
- No hay rollback general de StartExperience. WinRE se deja intacto, pero eso no equivale a un snapshot ni a una recuperación verificada.
- La limpieza final reduce evidencia diagnóstica al borrar logs y Panther.
- No ejecutar scripts de instalación o Toolbox sobre la máquina de desarrollo salvo petición expresa y con un objetivo exacto.

## 12. Rutas que requieren atención

- El valor predeterminado de `-OutputPath` en [Build-USBLinker.ps1](Sub_Sources/USBLinker/Build-USBLinker.ps1) resuelve la salida bajo `Sub_Sources`. El de `-SourcePath` en [Test-USBLinkerNative.ps1](Tests/USBLinker/Test-USBLinkerNative.ps1) busca la fuente en la raíz. Usar las órdenes de la [sección 8](#8-usblinker).
- El AHK conserva rutas alternativas de desarrollo para Thorium, Lightshot y VLC que no existen en la estructura actual. Verificar los instaladores en `WSCore/Components/Browser/`, `ScreenShot/` y `Media/vlc/` antes de preparar la imagen.
- EXEfinder fija el perfil base `C:\Users\Administrador` y WSLauncher fija `C:\WSCore`. Comprobar estas rutas si cambia el perfil o la unidad de destino.

## 13. Reglas para futuros agentes

1. Leer este mapa, comprobar `git status` y abrir los archivos directamente implicados antes de cambiar nada.
2. No ejecutar el pipeline en el host: usar una copia y una VM con snapshot.
3. No editar ni regenerar binarios si la tarea solo pide documentación o análisis.
4. No tratar `Base/`, `Builds/` o `Updates/` como entradas reproducibles: son estado local ignorado.
5. No modificar `.OLD/` salvo una tarea histórica explícita.
6. No atribuir funciones internas a un EXE sin fuente basándose solo en su nombre.
7. Mantener sincronizados fuente, payload, progreso, logs y documentación afectada.
8. Verificar el estado final, no solo el código de salida: muchos comandos silencian errores o permiten continuar.
9. Conservar los cambios ajenos del worktree y evitar limpiezas destructivas del repositorio.
10. Cuando cambie la arquitectura o una discrepancia de esta lista, actualizar `AI_MAP.md` en el mismo commit.
