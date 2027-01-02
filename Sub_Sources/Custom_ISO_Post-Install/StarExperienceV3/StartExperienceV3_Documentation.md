# WinSlim 11 · StartExperienceV3

[Proyecto](../../../README.md#arquitectura-y-wscore) · [Compilación y validación](../../../AI_MAP.md#9-compilación-integración-y-validación) · [Recursos visuales](../../../Custom_Visuals/README.md)

[StartExperienceV3.1.ahk](StartExperienceV3.1.ahk) es el orquestador de postinstalación de WinSlim. Está escrito en AutoHotkey v2 para x64. La carpeta se llama `StarExperienceV3`, mientras que la fuente y el ejecutable comienzan por `StartExperience`.

## Archivos de trabajo y despliegue

| Elemento | Ubicación y uso |
| --- | --- |
| Fuente y recursos de desarrollo | `Sub_Sources/Custom_ISO_Post-Install/StarExperienceV3/` contiene el [AHK](StartExperienceV3.1.ahk), el [icono](experience.ico), un [logo de referencia](logo.png) y esta guía. |
| Ejecutable | Compilar con Ahk2Exe x64 y guardar el resultado como [WSCore/StartExperienceV3.exe](../../../WSCore/StartExperienceV3.exe). El lanzador espera `C:\WSCore\StartExperienceV3.exe`. |
| Logotipo en pantalla | El AHK lee [WSCore/Components/Visuals/Logo/logo.png](../../../WSCore/Components/Visuals/Logo/logo.png). Cambiar el PNG situado junto al AHK no modifica el logo desplegado. |
| Aplicaciones y automatizaciones | [WSCore/Components](../../../WSCore/Components/) incluye los instaladores, temas, scripts y herramientas que invoca el motor. |
| Dependencias | [WSCore/Dependencies](../../../WSCore/Dependencies/) contiene los runtimes, DirectX y los paquetes `sxs` de .NET Framework 3.5. |

## Cómo se inicia

1. Durante `specialize`, [autounattend.xml](../autounattend.xml) ejecuta `C:\Windows\Setup\Scripts\PreOOBE.cmd`. El [CMD de integración](../$OEM$/$$/Setup/Scripts/PreOOBE.cmd) registra `RunOnce\WSLauncher`. [PreOOBE_Backup](../PreOOBE_Backup/) conserva los respaldos.
2. En el primer inicio de sesión, [wslauncher2.vbs](../../../WSCore/Components/Hooks/WSLauncher/wslauncher2.vbs) comprueba el EXE, escribe `RunOnce\WSStartExperience` y reinicia. Si el EXE falta, devuelve `10`. Si falla la escritura del registro, devuelve `11`.
3. En la sesión siguiente arranca StartExperience, solicita elevación cuando la necesita y prepara la interfaz de progreso. La variante de Thorium se elige según las instrucciones que admite la CPU, sin intervención del usuario.

## Fases de postinstalación

`ProgressMaxSteps := 41` incluye «Hemos terminado». El aviso «Reiniciando...» muestra el 100 % sin incrementar el contador. Si se añade o quita una llamada normal a `UpdateStep`, ajustar el total.

| Fase | Archivos y comportamiento |
| --- | --- |
| Registro y arranque | Importa [Reg-ops.reg](../../../WSCore/Components/Hooks/REGops/Reg-ops.reg) en varias fases, prepara el perfil Default y el usuario actual, ajusta BCD e importa [WinSlimBoost.pow](../../../WSCore/Components/PowerPlan/WinSlimBoost.pow). Las importaciones posteriores pueden sobrescribir valores anteriores. |
| Memoria y servicios | Tras desactivar la hibernación, llama a [WinSlim_SmartPageFile.vbs](../../../WSCore/Components/Hooks/AutoPageFile/WinSlim_SmartPageFile.vbs) y a [SvchostSplit.cmd](../../../WSCore/Components/Hooks/SvcHostSplit/SvchostSplit.cmd). La tabla `servicesStartup` ajusta el inicio de siete servicios si existen. |
| Red, tareas y dependencias | Aplica la configuración de red, Defender y tareas. Instala .NET Framework, Visual C++, .NET Desktop Runtime, DirectX y Java. |
| Entorno del usuario | Configura Twinkle Tray, el [tema SlimBlack](../../../WSCore/Components/Visuals/Theme/), los sonidos y el [navegador](../../../WSCore/Components/Browser/). Continúa con Store, Lightshot, Open-Shell, [USBLinker](../../../WSCore/Components/Hooks/USBLinker/), EXEfinder, VLC y gadgets. |
| Cierre | Reaplica el registro. En los Ryzen X3D de dos CCD activa después el plan Equilibrado y programa un aviso para el siguiente inicio de sesión. Limpia instaladores, temporales y registros del sistema, y programa la retirada de StartExperience mediante `RunOnce\WinSlim_CleanStartExperience`. |

### Menú Inicio de Open-Shell

[OpenShellInstall.cmd](../../../WSCore/Components/StartMenu/OpenShellInstall.cmd) detiene `explorer.exe` y `StartMenu.exe`, ejecuta `OpenShellSetup.msi` con `ADDLOCAL=StartMenu` e instala en `%SystemDrive%\WSCore\Components\StartMenu`. Copia los [accesos anclados](../../../WSCore/Components/Hooks/Shortcuts/) a `%AppData%\OpenShell\Pinned`, borra el MSI y vuelve a iniciar Explorer.

[Settings.xml](../../../WSCore/Components/StartMenu/Settings.xml) y las [skins](../../../WSCore/Components/StartMenu/Skins/) se incluyen en la carpeta del menú. El CMD no llama a una importación explícita del XML. Verifica el menú, el perfil y los accesos en la sesión de prueba.

## Servicios y tareas de diagnóstico

El REG y `servicesStartup` fijan `Start=4` para `DiagTrack` y `MapsBroker`. El instalador también comunica ambos cambios al administrador de servicios mediante `sc.exe config`. El reinicio final permite aplicar el ajuste si alguno estaba iniciándose. Se conserva la desactivación de `whesvc` del perfil WinSlim, que puede limitar la captura de trazas de rendimiento. Deshabilitar `MapsBroker` impide a las aplicaciones consultar mapas descargados.

El grupo `extraTasks` deshabilita, entre otras, las seis tareas siguientes sin borrarlas. Las rutas parten de `\Microsoft\Windows\`.

- `Customer Experience Improvement Program\Consolidator` y `Customer Experience Improvement Program\UsbCeip`.
- `Feedback\Siuf\DmClient` y `Feedback\Siuf\DmClientOnScenarioDownload`.
- `Sustainability\SustainabilityTelemetry` y `DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector`.

Tras reiniciar la VM, comprueba el inicio deshabilitado de los servicios con `sc.exe qc` y el estado de cada tarea presente con `Get-ScheduledTask`.

## Diagnóstico y pruebas

- El motor reemplaza `C:\WSCore\Logs\StarExperience_Log.txt` al arrancar. Guarda el registro antes de repetir una prueba. SmartPageFile escribe sus diagnósticos en `%ProgramData%\WinSlim\SmartPageFile\`.
- `RunAdmin(cmd)` ejecuta el comando mediante `cmd.exe /c`. `RunTI(cmd)` utiliza [NSudoLC.exe](../../../WSCore/Components/Hooks/NSudo/) con `-U:T -P:E -Wait` y recurre al contexto de administrador si falta NSudo. Si editas el análisis de comandos, conserva el acceso a capturas mediante `m["exe"]` y `m["args"]`.
- Ambos esperan al proceso y registran el código de salida. Marcan `0` como `OK`, los códigos distintos de cero como `ERROR` y una excepción de ejecución como `-1`. La secuencia puede continuar tras un fallo. Comprueba el resultado de cada componente.

> [!IMPORTANT]
> Usa una copia completa de `WSCore/` en una VM con instantánea. El orquestador modifica el sistema, consume parte de la copia desplegada y reinicia el equipo. Para validar el arranque completo, prepara el medio siguiendo la [guía de despliegue](../../../README.md#despliegue).
