
<p align="center">
  <img
    src="https://github.com/user-attachments/assets/1d145bb9-1147-484d-8980-c659c426aa49"
    alt="WinSlim"
    width="801"
    style="border-radius: 16px;"
  />
</p>


# WinSlim 11 · WSCore

**Ingeniería, automatización y despliegue de Windows 11 para gaming y uso diario.**

WinSlim configura Windows como un conjunto de subsistemas interdependientes: servicios, planificación, red, energía, gráficos, aplicaciones y mantenimiento. **WSCore** es su framework de postinstalación: coordina los cambios, despliega componentes y prepara el entorno del usuario.

> **Optimizar Windows sin destruir su funcionalidad.**
>
> El objetivo es reducir actividad innecesaria y buscar un equilibrio entre latencia, frametime, multitarea, estabilidad y compatibilidad. Es una intención de diseño, no una garantía de rendimiento ni de compatibilidad universal.

**Versión declarada en el código** · `R1.6 · P-2.4.1_241226 · Rev.91` · `WS11OTA_2.4.1`. Los identificadores proceden de [OEMInformation en Reg-ops.reg](WSCore/Components/Hooks/REGops/Reg-ops.reg). La fecha de revisión del árbol es el **24 de diciembre de 2026**.

[Estructura](#estructura-del-repositorio) · [Arquitectura](#arquitectura-y-wscore) · [Cambios](#cambios-sobre-windows) · [Despliegue](#despliegue) · [Compatibilidad](#compatibilidad-y-trade-offs) · [Seguridad](#security-considerations) · [Changelog](#changelog) · [Desarrollo](#desarrollo)

## Filosofía

- **Rendimiento real:** valorar respuesta bajo carga y convivencia entre juego, audio, captura y aplicaciones de fondo; contar procesos o RAM libre no basta.
- **Optimización razonada:** distinguir el cambio solicitado, su efecto efectivo en cada build y el resultado medido.
- **Compatibilidad explícita:** conservar funciones útiles y documentar las que la configuración restringe.
- **Transparencia y mantenimiento:** localizar decisiones en el código y revisar sus dependencias. Hay separación de componentes, aunque el orquestador y el registro central siguen siendo archivos grandes.

WinSlim configura el scheduler de Windows; no lo reemplaza. Este árbol no aporta una suite reproducible de benchmarks que permita prometer aumentos de FPS o reducciones cuantificadas de latencia.

## Estructura del repositorio

Para preparar la imagen, trabaja en [Sub_Sources](Sub_Sources/) y [Custom_Visuals](Custom_Visuals/). El contenido de [WSCore](WSCore/) se integra en `C:\WSCore`. Las pruebas y las fuentes de desarrollo se quedan fuera de ese directorio.

```text
.
├── README.md
├── AI_MAP.md
├── LICENSE
├── .OLD/                               # Plan de energía histórico
├── Custom_Visuals/                     # Recursos de la ISO y de Windows
│   ├── $OEM$/$$/Setup/Scripts/         # Segunda copia de integración de PreOOBE
│   ├── Insignia_Winver/                # Insignia de Winver y del menú de apagado
│   ├── Wallpaper/                      # Fondos por resolución
│   └── Web/                            # Recursos de escritorio y bloqueo
├── Sub_Sources/
│   ├── Custom_ISO_Post-Install/
│   │   ├── autounattend.xml            # Respuesta de Windows Setup
│   │   ├── $OEM$/$$/Setup/Scripts/     # PreOOBE.cmd para la imagen
│   │   ├── PreOOBE_Backup/             # Copias de referencia CMD y VBS
│   │   └── StarExperienceV3/           # Fuente AHK, icono, logo y guía
│   └── USBLinker/                      # Fuente C# y compilación del monitor
├── Tests/
│   ├── CacheCleaner/                   # Pruebas de limpieza de shaders
│   └── USBLinker/                      # Pruebas y actualizador de desarrollo
└── WSCore/
    ├── StartExperienceV3.exe           # Orquestador de postinstalación
    ├── Components/                     # Hooks, aplicaciones, temas y menú Inicio
    └── Dependencies/                   # Runtimes, DirectX y paquetes sxs
```

| Para modificar… | Punto de entrada |
| --- | --- |
| El instalador, los fondos o la insignia | [Guía de recursos visuales](Custom_Visuals/README.md). El tema y el botón Inicio desplegados se encuentran en [Components/Visuals](WSCore/Components/Visuals/). |
| El primer inicio de sesión | [Configuración de Setup](Sub_Sources/Custom_ISO_Post-Install/) y [WSLauncher](WSCore/Components/Hooks/WSLauncher/wslauncher2.vbs). |
| Las fases de postinstalación | [Guía de StartExperience](Sub_Sources/Custom_ISO_Post-Install/StarExperienceV3/StartExperienceV3_Documentation.md) y [REGops](WSCore/Components/Hooks/REGops/Reg-ops.reg). |
| El menú Inicio | [StartMenu](WSCore/Components/StartMenu/) contiene el instalador, el perfil y las skins de Open-Shell. Los accesos anclados proceden de [Hooks/Shortcuts](WSCore/Components/Hooks/Shortcuts/). |
| El monitor de unidades | [Fuente de USBLinker](Sub_Sources/USBLinker/), [instalador y binario](WSCore/Components/Hooks/USBLinker/) y [pruebas](Tests/USBLinker/). |
| El limpiador de cachés | [WinSlim Ultra Cache Cleaner](WSCore/Components/Hooks/WinSlimToolbox/WinSlim_Ultra_CacheCleaner.vbs) y [pruebas de shaders](Tests/CacheCleaner/). |

[AI_MAP.md](AI_MAP.md) detalla las rutas de compilación y validación. La carpeta [.OLD](.OLD/) conserva una copia histórica del plan de energía. [.gitignore](.gitignore) excluye `Base/`, `Builds/`, `Updates/` y las ISO. Los instaladores grandes que gestiona Git LFS se definen en [.gitattributes](.gitattributes).

## Arquitectura y WSCore

El código del orquestador está en [StartExperienceV3.1.ahk](Sub_Sources/Custom_ISO_Post-Install/StarExperienceV3/StartExperienceV3.1.ahk) con **AutoHotkey v2 x64**. La carpeta se llama `StarExperienceV3` y el ejecutable que carga Windows es `C:\WSCore\StartExperienceV3.exe`.

```mermaid
flowchart TD
    A[Windows Setup: autounattend.xml] --> B[specialize: activar la cuenta de administrador]
    B --> C[PreOOBE.cmd: preparar registro y RunOnce]
    C --> D[Continuación de Windows Setup y OOBE]
    D --> E[Inicio de sesión: wslauncher2.vbs]
    E --> F[Registrar WSStartExperience y reiniciar]
    F --> G[Siguiente sesión: StartExperienceV3.exe]
    G --> H[Registro, arranque, energía, red y servicios]
    H --> I[Dependencias, interfaz y aplicaciones]
    I --> J[Variante de Thorium según la CPU]
    J --> K[Integraciones restantes, limpieza y RunOnce]
    K --> L[Reinicio final]
    L --> M[Escritorio con componentes y hooks de WSCore]
```

| Elemento | Responsabilidad real |
| --- | --- |
| [autounattend.xml](Sub_Sources/Custom_ISO_Post-Install/autounattend.xml) | Selecciona arquitectura `amd64`, idioma `es-ES`, imagen índice 1 y autologon de `Administrador`. Ejecuta PreOOBE en `specialize`. |
| [PreOOBE.cmd](Sub_Sources/Custom_ISO_Post-Install/$OEM$/$$/Setup/Scripts/PreOOBE.cmd) | Añade exclusiones de Defender, ajusta red/perfil Default y registra `RunOnce\WSLauncher`. El CMD no ejecuta por sí mismo el reinicio. |
| [wslauncher2.vbs](WSCore/Components/Hooks/WSLauncher/wslauncher2.vbs) | Comprueba el EXE, registra `RunOnce\WSStartExperience` y fuerza el reinicio. Devuelve 10 si falta el EXE y 11 si falla el registro. |
| StartExperienceV3 | Presenta la interfaz, encadena operaciones y registra su ejecución. Cuenta 40 fases hasta «Hemos terminado». El aviso de reinicio queda fuera del contador. |
| `RunAdmin` / `RunTI` | Ejecutan comandos con espera y registran códigos de salida. `RunTI` utiliza NSudoLC con `-U:T -P:E -Wait`; si falta NSudo, continúa con el contexto administrador disponible. |
| `Components/Hooks` | Integra registro, paginación, agrupación de servicios, accesos directos, monitor de unidades y herramientas de mantenimiento. |

Windows Setup busca `C:\Windows\Setup\Scripts\PreOOBE.cmd`. [PreOOBE_Backup](Sub_Sources/Custom_ISO_Post-Install/PreOOBE_Backup/) conserva el CMD y la variante VBS como referencia. Durante la postinstalación StartExperience instala la variante de Thorium más avanzada que admite la CPU (AVX-512, AVX2, AVX o SSE3).

### Registro y diagnóstico

El motor crea `C:\WSCore\Logs\StarExperience_Log.txt`, con fecha, proceso, estado y comando. **Reemplaza el log anterior al arrancar.** Los helpers registran los errores, pero la secuencia generalmente continúa; el mensaje final de éxito no es una validación global de todas las fases.

El REG se importa repetidamente: como máquina, sobre el usuario actual y mediante una copia que transforma HKCU para el perfil Default. Debe analizarse el orden completo de escrituras: la importación final puede sobrescribir valores aplicados antes por AHK. Por ejemplo, el AHK escribe `VisualFXSetting=2`, pero el REG reimportado contiene `3`.

## Cambios sobre Windows

Las referencias principales son el [orquestador AHK](Sub_Sources/Custom_ISO_Post-Install/StarExperienceV3/StartExperienceV3.1.ahk) y [REGops](WSCore/Components/Hooks/REGops/Reg-ops.reg). El efecto de los ajustes de la tabla depende de Windows, las directivas y el hardware.

| Área | Implementación actual |
| --- | --- |
| **Servicios** | La tabla `servicesStartup` del AHK comprueba cada servicio antes de modificar `Start`. Deja `StorSvc` en manual y deshabilita `CscService`, `DiagTrack`, `MapsBroker`, `SharedAccess`, `whesvc` y `WSearch`. `MapsBroker` impide el acceso a mapas sin conexión cuando está deshabilitado. |
| **Scheduler / MMCSS** | `Win32PrioritySeparation=0x26`; perfil multimedia `Games` con prioridad 2 y categoría `Medium`; `SystemResponsiveness=10`, `NetworkThrottlingIndex=0xFFFFFFFF` y `NoLazyMode=1`. |
| **Red** | Auto-Tuning normal, heurísticas desactivadas, Fast Open/fallback y RSS/RSC/checksum offload. Intenta desactivar EEE si el controlador expone `*EEE`; deshabilita únicamente `ms_implat` en adaptadores físicos no deshabilitados. |
| **Energía y memoria** | Importa y activa `WinSlimBoost.pow`; desactiva hibernación, Fast Startup y Power Throttling. [SmartPageFile](WSCore/Components/Hooks/AutoPageFile/) evalúa RAM, disco y volcado para ajustar la paginación y gestiona la tarea Adaptive Boot. SvcHostSplit calcula el umbral según RAM. |
| **Boot y temporizadores** | Elimina los valores BCD de reloj, TSC y `disabledynamictick`. Configura `hypervisorlaunchtype off`. La solicitud de 1 ms es una herramienta opcional de Toolbox, no una fase permanente de instalación. |
| **Gráficos** | Solicita HAGS (`HwSchMode=2`), ajustes de presentación/VRR y Auto HDR desactivado. |
| **Interfaz y aplicaciones** | Tema SlimBlack, Open-Shell, preferencias de Explorer, ajustes de Game Bar/captura, políticas de privacidad y menús de WinSlim Toolbox. Incluye una excepción de segundo plano para Xbox Accessories. |
| **Actualizaciones** | Configura `NoAutoUpdate=1`, desactiva la tarea Schedule Scan y ofrece WinSlim Update como aplicación separada. No equivale al funcionamiento predeterminado de Windows Update. |

MMCSS prioriza **threads de aplicaciones que participan en sus tareas multimedia**; no reserva automáticamente el 90 % de CPU para todos los juegos ni elimina esperas de disco, GPU o sincronización. Los valores presentes tampoco demuestran que todos los parámetros tengan efecto en Windows actual. Véase el [contrato de MMCSS de Microsoft](https://learn.microsoft.com/en-us/windows/win32/procthread/multimedia-class-scheduler-service).

En red, el comentario AHK indica que no fuerza ECN, pero el REG escribe `EcnCapability=0`. No hay comandos actuales en ese bloque que impongan CUBIC, HyStart o PRR, ni que desactiven los bindings SMB. No se documentan como ajustes aplicados.

### Componentes e integraciones

StartExperience instala .NET Framework 4.8.1/3.5, Visual C++ 2005–2022, .NET Desktop Runtime 8/9/10, DirectX y Java, además de Thorium, Twinkle Tray, Lightshot, Open-Shell, VLC y gadgets. Store se provisiona mediante [Add-Store.cmd](WSCore/Components/Store/Add-Store.cmd) y paquetes AppX locales.

- **StorageLinker (USBLinker 25.1)** mantiene los accesos directos del escritorio mediante eventos de Windows. Comprueba las unidades cada 60 segundos en reposo y las revisa en detalle cada cinco minutos. Crea una tarea de inicio de sesión para el monitor nativo `USBLinker.exe`. Si el binario no arranca, instala el monitor PowerShell de respaldo.
- **EXEfinder:** recorre unidades disponibles distintas de C: y crea accesos a ejecutables. No es un sustituto del índice de Windows Search.
- **Toolbox:** ofrece acciones manuales para cachés, RAM, permisos, archivos bloqueados, formateo, dispositivos, hipervisor y Defender. Incluye consulta de archivos en VirusTotal por SHA-256.
  - **Ultra Cache Cleaner** conserva las cachés compartidas de shaders. Con Steam cerrado, puede limpiar cachés exclusivas de juegos con más de 90 días de inactividad corroborada o tras 14 días de desinstalación confirmada. La simulación `/dryrun` conserva los archivos y el historial de shaders.
- **Iconos de la bandeja (WinSlim Tuner®):** activo por defecto. En cada inicio de sesión, `HKCU\...\Run\WinSlimTuner_TrayIcons` lanza `ShowTrayIcons.vbs /logon`, que pone `IsPromoted=1` en `HKCU\Control Panel\NotifyIconSettings` durante los dos primeros minutos, sin reiniciar el Explorador. El submenú WinSlim Tuner® lo desactiva (`HideTrayIcons.vbs`: quita la entrada y devuelve todos los iconos al comportamiento por defecto) o lo reactiva. Un programa que muestra su icono por primera vez a mitad de sesión aparece visible a partir del siguiente inicio.
- **KernelTimerBoost:** solicita 1 ms mediante `NtSetTimerResolution` y mantiene PowerShell residente; tiene interruptor OFF. La solicitud no demuestra la resolución efectiva ni una mejora medible.
- **WinSlim Update, WinSlim Center y TaskSniper:** hay ejecutables, pero no sus fuentes completas en este árbol. No se atribuyen funciones internas basándose únicamente en su nombre o interfaz documentada.

## Despliegue

> [!IMPORTANT]
> Este árbol contiene fuentes y payloads utilizados para preparar una imagen de WinSlim. **No ofrece un instalador general para aplicar WSCore a cualquier Windows existente ni un proceso completo de construcción de ISO con un solo comando.**

### Preparación de la imagen

1. Preparar una imagen Windows x64 compatible con el idioma `es-ES` y el índice `1` del XML. Comprobar los objetos de Git LFS con `git lfs ls-files`.
2. Si se ha modificado el AHK o el C#, seguir las [instrucciones de compilación](AI_MAP.md#9-compilación-integración-y-validación) y actualizar el ejecutable correspondiente en `WSCore/`.
3. Integrar los archivos de la tabla en el medio o en la imagen de destino. Para los fondos y la insignia, seguir la [guía de personalización](Custom_Visuals/README.md).
4. Arrancar la ISO en una máquina virtual, completar OOBE y esperar a que termine StartExperience. Revisar `C:\WSCore\Logs\StarExperience_Log.txt` y el estado del sistema después del último reinicio.

| Origen en el repositorio | Destino |
| --- | --- |
| [autounattend.xml](Sub_Sources/Custom_ISO_Post-Install/autounattend.xml) | Raíz del medio de instalación. |
| [Árbol `$OEM$` de postinstalación](Sub_Sources/Custom_ISO_Post-Install/$OEM$/) | `sources\$OEM$` del medio. Debe quedar `C:\Windows\Setup\Scripts\PreOOBE.cmd` en Windows. |
| [Contenido de WSCore](WSCore/) | `C:\WSCore` en la imagen, con `StartExperienceV3.exe` directamente en esa carpeta. |

El orquestador consume la copia desplegada. Elimina instaladores, vacía `Dependencies`, borra `Components\Store` y limpia temporales y registros. Probar siempre con una copia y conservar una instantánea para repetir la instalación.

## Compatibilidad y trade-offs

| Configuración verificada | Objetivo | Consecuencia o límite |
| --- | --- | --- |
| Hipervisor desactivado; VBS desactivado por registro | Cambiar el entorno de virtualización y ejecución | Afecta Hyper-V, WSL2, Sandbox y Docker cuando depende de esos motores. El interruptor AUTO solo cambia BCD: no instala componentes ni revierte todas las políticas. [Referencia WSL](https://learn.microsoft.com/en-us/windows/wsl/troubleshooting). |
| `WSearch` deshabilitado y `EnablePrefetcher=0` | Reducir actividad de fondo | Puede afectar a la indexación y a los tiempos de carga. |
| Plan Boost y ahorro energético restringido | Priorizar respuesta | El `.pow` contiene CPU mínima AC de 100 % y boost AC=2/DC=4; no es un perfil uniforme AC/DC. Puede aumentar consumo y temperatura. |
| Restricción de aplicaciones en segundo plano | Limitar actividad | Excepción expresa para `Microsoft.XboxDevices_8wekyb3d8bbwe`; otras aplicaciones pueden necesitar revisión. |
| Actualizaciones automáticas restringidas | Controlar el mantenimiento | Requiere gestionar y verificar las actualizaciones. |
| Limpieza de logs y volcados | Recuperar espacio | El motor intenta borrar `Windows\Logs` y `Windows\Panther`; Toolbox también limpia diagnósticos. Reduce la evidencia disponible para investigar fallos. |

Se ocultan estas páginas de Configuración: `notifications`, `windowsupdate`, `home`, `delivery-optimization`, `crossdevice`, `remotedesktop`, `aicomponents` y `troubleshoot`.

**Recuperación:** el motor no ejecuta una desactivación de WinRE y el REG solicita mantener System Restore habilitado. Eso no verifica que WinRE esté registrado ni crea un punto de restauración. No se encontró una implementación de WinSlim Rollback con snapshots previos a updates, retención o restauración WIM/FFU; no se presenta como función disponible.

## Security Considerations

WSCore necesita elevación para modificar HKLM, servicios, BCD, energía, red y componentes protegidos. NSudo permite ejecutar parte de ese trabajo como TrustedInstaller; disponer de esos permisos no garantiza que cada operación termine correctamente.

La configuración **se aparta de la seguridad predeterminada de Windows**:

- PreOOBE añade la exclusión de Defender para `C:\WSCore`; no se encontró retirada posterior en los scripts. StartExperience desactiva las tareas de escaneo programado y verificación de Defender.
- El REG solicita desactivar Smart App Control, y evita el cifrado automático del dispositivo. La aplicación efectiva de configuraciones protegidas debe verificarse en el sistema instalado.
- Conserva `EnableLUA=1`, pero configura elevación silenciosa de administradores y desactiva el escritorio seguro para los avisos. El XML configura autologon de `Administrador` con contraseña vacía y `LogonCount=9999999`; no hay retirada explícita de ese autologon en el flujo revisado.
- Hay uso de `ExecutionPolicy Bypass`, desbloqueo de archivos y herramientas opcionales que alteran permisos o eliminan datos. No son equivalentes a acciones de lectura.
- `Hooks/WSActivate/Win-activate.cmd` descarga y ejecuta código remoto mediante PowerShell. Es un hook separado, no una fase invocada por StartExperience; el contenido remoto no queda fijado ni auditado por este árbol.

## Binarios externos y alcance de las fuentes

Los binarios incluidos no deben confundirse con código propio ni con componentes recompilables desde este repositorio.

| Dependencia o recurso | Ubicación dentro de WSCore | Uso verificado |
| --- | --- | --- |
| NSudo y DLL asociadas | `Components/Hooks/NSudo` | Ejecución privilegiada; el motor llama a NSudoLC. |
| Runtimes Microsoft y Java | `Dependencies` | Instalación de dependencias; también hay paquetes presentes sin llamada directa, como WebViewRuntime. |
| Thorium | `Components/Browser` | Instaladores por conjunto de instrucciones. |
| Open-Shell | `Components/StartMenu` | Menú Inicio y perfil XML. |
| Twinkle Tray y Lightshot | `Components/Bright`, `Components/ScreenShot` | Brillo y capturas. |
| VLC | `Components/Media/vlc/VlcInstall.exe` | Instalador; el reproductor final se busca en `Program Files\VideoLAN\VLC`. |
| Paquetes Microsoft Store | `Components/Store` | Provisionamiento y registro AppX, con XML asociados. |
| 3DP Chip y Geek Uninstaller | `Components/Drivers`, `Components/Uninstaller` | Herramientas auxiliares incluidas; identidad obtenida de metadatos de los EXE. |
| Handle, PsExec y EmptyStandbyList | `Components/Hooks/SysInternals` | Utilidades incluidas; Toolbox referencia Handle y EmptyStandbyList. El nombre de carpeta no acredita la autoría de todos sus archivos. |
| Gadgets | `Components/Gadgets` | Paquete de instalación; procedencia/licencia no acreditada aquí de forma completa. |

El ejecutable de [WinSlim Update](WSCore/Components/WinSlimUpdate/) declara la versión de archivo **3.1.5.0**. Las fuentes se mantienen en un [repositorio independiente](https://github.com/Christianlg97/WinSlim-Update).

## Changelog

El historial de Git permite distinguir los cambios del código y los archivos integrados en la imagen. Las fechas indican revisiones del proyecto y no acreditan una publicación OTA.

| Versión | Fecha | Resumen |
| --- | --- | --- |
| Sin publicar | 2026-12-30 | WSCore deshabilita MapsBroker, aplica el ajuste de DiagTrack al administrador de servicios y completa las seis tareas de telemetría. |
| Estructura del proyecto | 2026-12-24 | Se agrupan las fuentes en `Sub_Sources/` y los recursos de personalización en `Custom_Visuals/`. El destino sigue siendo `C:\WSCore`. |
| R1.6 · P-2.4.1 · Rev.91 | 2026-12-24 | Open-Shell, ajustes `EnableLPM` y `EnableDIPM` de `storahci` y actualización de componentes de la imagen. |
| R1.6 · P-2.4.0 · Rev.90 | 2026-12-24 | USBLinker 25.1 y limpieza selectiva de cachés de shaders de Steam. |
| R1.5 · P1.0.5 · Rev.15 | 2026-07-26 | Perfil gráfico dirigido a MPO y configuración de servicios. |
| R1.5 · P1.0.4 · Rev.14 | 2026-07-24 | Revisión de configuración de servicios mediante Baseband. |
| R1.5 · P1.0.3 · Rev.13 | 2026-07-21 | Recursos de Open-Shell y ajustes de servicios. |

Para consultar los cambios de un componente, ejecutar `git log --follow -- ruta/al/archivo` desde la raíz. La opción `--follow` permite rastrear un archivo a través de sus cambios de ruta.

## Desarrollo

El código actual prevalece sobre comentarios y documentación anterior. Para contribuir, identifica la fase afectada, explica el comportamiento anterior y el nuevo, y documenta los efectos sobre compatibilidad. Valida los cambios de sistema en una instalación de prueba, conserva logs y registra build de Windows, hardware y estado previo; los objetivos de rendimiento necesitan mediciones comparables.

Consulta [AI_MAP.md](AI_MAP.md) para compilar y ejecutar las pruebas aisladas de USBLinker y del limpiador de shaders. Los cambios en la estructura, el arranque o el contenido de la imagen deben quedar reflejados en la guía del componente correspondiente.

- Tras editar `StartExperienceV3.1.ahk` hay que recompilar el EXE que se integra en `WSCore/`.
- EXEfinder usa rutas de `C:\Users\Administrador` y varios hooks fijan `C:\WSCore`. La portabilidad a otros perfiles o unidades es limitada.
- El flujo carece de recuperación transaccional y algunos scripts continúan tras un error. Verifica los resultados en una VM.

## License y créditos

El proyecto incluye una [licencia MIT](LICENSE), con copyright **2026 Christianlg97**. Los binarios, paquetes Microsoft y recursos de terceros conservan sus condiciones propias; no se ha acreditado aquí la licencia de redistribución de cada archivo. La licencia del proyecto no debe presentarse como licencia de Windows o de todo el software empaquetado.

La autoría WinSlim de Christianlg97 aparece también en REGops. WSCore integra trabajo de AutoHotkey, NSudo, Open-Shell, Thorium y las demás dependencias identificadas arriba, conservando la distinción entre automatización del proyecto y software externo.
