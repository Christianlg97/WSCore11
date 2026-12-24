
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

**Estado del código:** `R1.6 · P-3.0.4_111026 · Rev.04`, según `OEMInformation` en [Reg-ops.reg](WSCore_DEV/WSCore/Components/Hooks/REGops/Reg-ops.reg). Documentación contrastada con el árbol disponible el **13 de septiembre de 2026**; este identificador no acredita una publicación estable.

[Arquitectura](#arquitectura-y-wscore) · [Cambios](#cambios-sobre-windows) · [Despliegue](#despliegue) · [Compatibilidad](#compatibilidad-y-trade-offs) · [Seguridad](#security-considerations) · [Changelog](#changelog) · [Desarrollo](#desarrollo)

## Filosofía

- **Rendimiento real:** valorar respuesta bajo carga y convivencia entre juego, audio, captura y aplicaciones de fondo; contar procesos o RAM libre no basta.
- **Optimización razonada:** distinguir el cambio solicitado, su efecto efectivo en cada build y el resultado medido.
- **Compatibilidad explícita:** conservar funciones útiles y documentar las que la configuración restringe.
- **Transparencia y mantenimiento:** localizar decisiones en el código y revisar sus dependencias. Hay separación de componentes, aunque el orquestador y el registro central siguen siendo archivos grandes.

WinSlim configura el scheduler de Windows; no lo reemplaza. Este árbol no aporta una suite reproducible de benchmarks que permita prometer aumentos de FPS o reducciones cuantificadas de latencia.

## Arquitectura y WSCore

El payload [WSCore_DEV/WSCore](WSCore_DEV/WSCore) se prepara para desplegarse en `C:\WSCore`. El código principal es [StartExperienceV3.1.ahk](StarExperienceV3/StartExperienceV3.1.ahk), escrito para **AutoHotkey v2** y compilación **x64**. El nombre de su carpeta fuente es `StarExperienceV3`.

```mermaid
flowchart TD
    A[Windows Setup: autounattend.xml] --> B[specialize: activar Administrator]
    B --> C[PreOOBE.cmd: preparar registro y RunOnce]
    C --> D[Reinicio solicitado por Windows Setup]
    D --> E[Inicio de sesión: wslauncher2.vbs]
    E --> F[Registrar WSStartExperience y reiniciar]
    F --> G[Siguiente sesión: StartExperienceV3.exe]
    G --> H[Registro, boot, energía, red y servicios]
    H --> I[Dependencias, interfaz y aplicaciones]
    I --> J[Selección manual de variante de Thorium]
    J --> K[Integraciones restantes, limpieza y ResetBase]
    K --> L[Reinicio final]
    L --> M[Escritorio con componentes y hooks de WSCore]
```

| Elemento | Responsabilidad real |
| --- | --- |
| [autounattend.xml](WinSlimLauncher/autounattend.xml) | Selecciona arquitectura `amd64`, idioma `es-ES`, imagen índice 1 y cuenta `Administrator`; ejecuta PreOOBE en `specialize` con `WillReboot=Always`. |
| [PreOOBE.cmd](WinSlimLauncher/PreOOBE.cmd) | Añade exclusiones de Defender, ajusta red/perfil Default y registra `RunOnce\WSLauncher`. El CMD no ejecuta por sí mismo el reinicio. |
| [wslauncher2.vbs](WSCore_DEV/WSCore/Components/Hooks/WSLauncher/wslauncher2.vbs) | Comprueba el EXE, registra `RunOnce\WSStartExperience` y fuerza otro reinicio. Devuelve 10 si falta el EXE y 11 si falla el registro. |
| StartExperienceV3 | Presenta la interfaz, encadena operaciones y registra su ejecución. Hay **44 llamadas a `UpdateStep`**, incluida la finalización, frente a `ProgressMaxSteps := 46`. |
| `RunAdmin` / `RunTI` | Ejecutan comandos con espera y registran códigos de salida. `RunTI` utiliza NSudoLC con `-U:T -P:E -Wait`; si falta NSudo, continúa con el contexto administrador disponible. |
| `Components/Hooks` | Integra registro, paginación, agrupación de servicios, accesos directos, monitor de unidades y herramientas de mantenimiento. |

[PreOOBE.vbs](WinSlimLauncher/PreOOBE.vbs) es una alternativa presente en el árbol; el XML actual llama al **CMD**. El proceso no es completamente desatendido: espera la elección de la variante de Thorium (**AVX2, AVX, SSE3 o AVX-512** para PCs con Ryzen Zen 4 o Intel Skylake-X).

### Registro y diagnóstico

El motor crea `C:\WSCore\Logs\StarExperience_Log.txt`, con fecha, proceso, estado y comando. **Reemplaza el log anterior al arrancar.** Los helpers registran los errores, pero la secuencia generalmente continúa; el mensaje final de éxito no es una validación global de todas las fases.

El REG se importa repetidamente: como máquina, sobre el usuario actual y mediante una copia que transforma HKCU para el perfil Default. Debe analizarse el orden completo de escrituras: la importación final puede sobrescribir valores aplicados antes por AHK. Por ejemplo, el AHK escribe `VisualFXSetting=2`, pero el REG reimportado contiene `3`.

## Estructura del repositorio

```text
.
├── README.md
├── CHANGELOG.md
├── LICENSE
├── WinSlimLauncher/          # Unattend y preparación previa a OOBE
├── StarExperienceV3/         # Fuente AHK, EXE y documentación del motor
├── WSCore_DEV/WSCore/
│   ├── StartExperienceV3.exe
│   ├── Dependencies/        # Runtimes y paquetes de instalación
│   └── Components/
│       ├── Hooks/           # REGops, NSudo, Toolbox y automatizaciones
│       ├── PowerPlan/       # WinSlimBoost.pow
│       ├── Browser/         # Instaladores de Thorium
│       ├── Store/           # Provisionamiento AppX
│       ├── StartMenu/       # Open-Shell y configuración
│       ├── Media/           # Instalador de VLC y sonido de inicio
│       ├── Visuals/         # Tema, cursores, iconos y logotipo
│       ├── WinSlimUpdate/   # Aplicación compilada y dependencias
│       └── WinSlimCenter/   # Aplicación compilada
├── Installer_Customize/     # Recursos y notas de personalización de WinPE
└── Wallpaper/               # Fondos de pantalla
```

El workspace también contiene `Base/`, `Builds/`, `Updates/` y `DOCUMENTACIÓN/`, **excluidos por [.gitignore](.gitignore)**. Hay imágenes ISO y paquetes OTA locales; no deben confundirse con el conjunto de fuentes destinado a GitHub. [.gitattributes](.gitattributes) configura Git LFS para determinados binarios, incluidos instaladores de Thorium y `dotnetfx35.exe`.

## Cambios sobre Windows

Las referencias principales son el [orquestador AHK](StarExperienceV3/StartExperienceV3.1.ahk) y [REGops](WSCore_DEV/WSCore/Components/Hooks/REGops/Reg-ops.reg). La tabla describe lo que solicitan; la aceptación y el efecto de cada ajuste dependen de Windows, las directivas y el hardware.

| Área | Implementación actual |
| --- | --- |
| **Servicios** | Cuatro listas AHK: 43 automáticos, 6 diferidos, 166 manuales y 41 deshabilitados. Normaliza `DelayedAutostart`, aplica `sc.exe config` y detiene WSearch. El REG vuelve a escribir configuraciones de servicios. |
| **Scheduler / MMCSS** | `Win32PrioritySeparation=0x26`; perfil multimedia `Games` con prioridad 7 y categoría `Medium`; `SystemResponsiveness=10`, `NetworkThrottlingIndex=0xFFFFFFFF` y `NoLazyMode=1`. |
| **Red** | Auto-Tuning normal, heurísticas desactivadas, Fast Open/fallback y RSS/RSC/checksum offload. Intenta desactivar EEE si el controlador expone `*EEE`; deshabilita únicamente `ms_implat` en adaptadores físicos no deshabilitados. |
| **Energía y memoria** | Importa y activa `WinSlimBoost.pow`; desactiva hibernación, Fast Startup y Power Throttling. AutoPageFile fija un archivo de paginación según RAM, entre 8 y 32 GiB, y se registra en Run. SvcHostSplit calcula el umbral según RAM. |
| **Boot y temporizadores** | Elimina overrides de reloj/TSC y termina estableciendo `hypervisorlaunchtype off` y `disabledynamictick yes`. La solicitud de 1 ms es una herramienta opcional de Toolbox, no una fase permanente de instalación. |
| **Gráficos** | Solicita HAGS (`HwSchMode=2`), ajustes de presentación/VRR y Auto HDR desactivado. El REG actual incluye `DisableMultiplaneOverlay=1` y `OverlayTestMode=5`, dirigidos a desactivar MPO. |
| **Interfaz y aplicaciones** | Tema SlimBlack, Open-Shell, preferencias de Explorer, ajustes de Game Bar/captura, políticas de privacidad y menús de WinSlim Toolbox. Incluye una excepción de segundo plano para Xbox Accessories. |
| **Actualizaciones** | Desactiva actualización automática y tareas de escaneo, mantiene `wuauserv` manual y ofrece WinSlim Update como aplicación separada. No equivale al funcionamiento predeterminado de Windows Update. |

MMCSS prioriza **threads de aplicaciones que participan en sus tareas multimedia**; no reserva automáticamente el 90 % de CPU para todos los juegos ni elimina esperas de disco, GPU o sincronización. Los valores presentes tampoco demuestran que todos los parámetros tengan efecto en Windows actual. Véase el [contrato de MMCSS de Microsoft](https://learn.microsoft.com/en-us/windows/win32/procthread/multimedia-class-scheduler-service).

En red, el comentario AHK indica que no fuerza ECN, pero el REG escribe `EcnCapability=0`. No hay comandos actuales en ese bloque que impongan CUBIC, HyStart o PRR, ni que desactiven los bindings SMB. No se documentan como ajustes aplicados.

### Componentes e integraciones

StartExperience instala .NET Framework 4.8.1/3.5, Visual C++ 2005–2022, .NET Desktop Runtime 8/9/10, DirectX y Java, además de Thorium, Twinkle Tray, Lightshot, Open-Shell, VLC y gadgets. Store se provisiona mediante [Add-Store.cmd](WSCore_DEV/WSCore/Components/Store/Add-Store.cmd) y paquetes AppX locales.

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

El contrato de integración verificable es:

1. Preparar una imagen Windows x64 y sus paquetes compatibles. El XML utiliza `es-ES` e índice 1; no fija una build base de Windows que permita reproducir por sí sola la imagen original.
2. Compilar `StarExperienceV3/StartExperienceV3.1.ahk` con AutoHotkey v2 x64 y colocar el resultado como `WSCore_DEV/WSCore/StartExperienceV3.exe`.
3. Integrar el contenido de `WSCore_DEV/WSCore` en `C:\WSCore` de la imagen destino, `PreOOBE.cmd` en `C:\Windows\Setup\Scripts` y el archivo de respuesta en el medio de instalación.
4. Arrancar Windows Setup y dejar continuar la cadena de OOBE, inicios de sesión y reinicios. Elegir una variante de Thorium compatible con la CPU cuando se solicite.
5. Revisar el log de WSCore y el estado efectivo tras el reinicio final.

Las [notas de personalización](Installer_Customize/Documentación.txt) describen trabajo manual con NTLite y Resource Hacker. No acreditan que sustituir archivos del instalador permita ejecutar cualquier versión de Windows en cualquier CPU.

La ejecución consume parte del payload: elimina instaladores, vacía `Dependencies`, borra `Store`, limpia temporales y ejecuta DISM. No debe tratarse como una operación de configuración reversible o idempotente sobre una instalación de trabajo.

## Compatibilidad y trade-offs

| Configuración verificada | Objetivo | Consecuencia o límite |
| --- | --- | --- |
| Hipervisor desactivado; VBS desactivado por registro | Cambiar el entorno de virtualización y ejecución | Afecta Hyper-V, WSL2, Sandbox y Docker cuando depende de esos motores. El interruptor AUTO solo cambia BCD: no instala componentes ni revierte todas las políticas. [Referencia WSL](https://learn.microsoft.com/en-us/windows/wsl/troubleshooting). |
| SysMain, WSearch y Prefetch desactivados | Reducir actividad de fondo | Se pierde indexación y precarga; algunas cargas pueden empeorar. |
| Plan Boost y ahorro energético restringido | Priorizar respuesta | El `.pow` contiene CPU mínima AC de 100 % y boost AC=2/DC=4; no es un perfil uniforme AC/DC. Puede aumentar consumo y temperatura. |
| `WpnService` deshabilitado, `WpnUserService` automático | Restringir notificaciones del sistema | No demuestra eliminación del componente ni conservación de todas las notificaciones push. |
| Restricción de aplicaciones en segundo plano | Limitar actividad | Excepción expresa para `Microsoft.XboxDevices_8wekyb3d8bbwe`; otras aplicaciones pueden necesitar revisión. |
| Windows Update manual; `WaaSMedicSvc` deshabilitado | Controlar mantenimiento | Requiere gestionar y verificar las actualizaciones; se restringe la reparación automática del servicio. |
| DISM `/StartComponentCleanup /ResetBase` | Recuperar espacio del almacén de componentes | Tras completarse no pueden desinstalarse los paquetes de actualización existentes; no impide por sí mismo desinstalar actualizaciones futuras. [Referencia Microsoft](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/clean-up-the-winsxs-folder). |
| Limpieza de logs y volcados | Recuperar espacio | El motor intenta borrar `Windows\Logs` y `Windows\Panther`; Toolbox también limpia diagnósticos. Reduce la evidencia disponible para investigar fallos. |

Se ocultan estas páginas de Configuración: `notifications`, `windowsupdate`, `home`, `delivery-optimization`, `crossdevice`, `remotedesktop`, `aicomponents` y `troubleshoot`.

**Recuperación:** el motor no ejecuta una desactivación de WinRE y el REG solicita mantener System Restore habilitado. Eso no verifica que WinRE esté registrado ni crea un punto de restauración. No se encontró una implementación de WinSlim Rollback con snapshots previos a updates, retención o restauración WIM/FFU; no se presenta como función disponible.

## Security Considerations

WSCore necesita elevación para modificar HKLM, servicios, BCD, energía, red y componentes protegidos. NSudo permite ejecutar parte de ese trabajo como TrustedInstaller; disponer de esos permisos no garantiza que cada operación termine correctamente.

La configuración **se aparta de la seguridad predeterminada de Windows**:

- PreOOBE añade la exclusión de Defender para `C:\WSCore`; no se encontró retirada posterior en los scripts. StartExperience desactiva las tareas de escaneo programado y verificación de Defender.
- El REG solicita desactivar Tamper Protection y Smart App Control, y evita el cifrado automático del dispositivo. La aplicación efectiva de configuraciones protegidas debe verificarse en el sistema instalado.
- Conserva `EnableLUA=1`, pero configura elevación silenciosa de administradores y desactiva el escritorio seguro para los avisos. El XML configura autologon de `Administrator` con contraseña vacía y `LogonCount=9999999`; no hay retirada explícita de ese autologon en el flujo revisado.
- Hay uso de `ExecutionPolicy Bypass`, desbloqueo de archivos y herramientas opcionales que alteran permisos o eliminan datos. No son equivalentes a acciones de lectura.
- `Hooks/WSActivate/Win-activate.cmd` descarga y ejecuta código remoto mediante PowerShell. Es un hook separado, no una fase invocada por StartExperience; el contenido remoto no queda fijado ni auditado por este árbol.

El actualizador local `Updates/WinSlim Updates Source/WinSlimUpdate.vbs` reemplaza `Components/WinSlimUpdate` desde un ZIP remoto `Latest`: vacía el destino **antes** de descargar y no verifica un hash esperado ni implementa rollback. Ese script está excluido del conjunto publicable por `.gitignore`.

## Binarios externos y alcance de las fuentes

Los binarios incluidos no deben confundirse con código propio ni con componentes recompilables desde este repositorio.

| Dependencia o recurso | Ubicación dentro de WSCore | Uso verificado |
| --- | --- | --- |
| NSudo y DLL asociadas | `Components/Hooks/NSudo` | Ejecución privilegiada; el motor llama a NSudoLC. |
| Runtimes Microsoft y Java | `Dependencies` | Instalación de dependencias; también hay paquetes presentes sin llamada directa, como WebViewRuntime. |
| Thorium | `Components/Browser` | Instaladores por conjunto de instrucciones. |
| Open-Shell | `Components/StartMenu` | Menú Inicio y perfil XML. |
| Twinkle Tray y Lightshot | `Components/Bright`, `ScreenShot` | Brillo y capturas. |
| VLC | `Components/Media/vlc/VlcInstall.exe` | Instalador; el reproductor final se busca en `Program Files\VideoLAN\VLC`. |
| Paquetes Microsoft Store | `Components/Store` | Provisionamiento y registro AppX, con XML asociados. |
| 3DP Chip y Geek Uninstaller | `Components/Drivers`, `Uninstaller` | Herramientas auxiliares incluidas; identidad obtenida de metadatos de los EXE. |
| Handle, PsExec y EmptyStandbyList | `Components/Hooks/SysInternals` | Utilidades incluidas; Toolbox referencia Handle y EmptyStandbyList. El nombre de carpeta no acredita la autoría de todos sus archivos. |
| Gadgets | `Gadgets` | Paquete de instalación; procedencia/licencia no acreditada aquí de forma completa. |

WinSlim Update está incluido como versión de archivo **3.0.3.0**, con metadatos que reconocen WuMgr y DLL de interoperabilidad de Windows Update. La documentación local remite a su [repositorio independiente](https://github.com/Christianlg97/WinSlim-Update); esta revisión no equipara el binario a las fuentes de una revisión concreta de ese proyecto ni presupone que incluya UniGetUI.

## Changelog

WinSlim evoluciona mediante cambios de configuración, compatibilidad y organización de WSCore. Se conserva la nomenclatura existente **R1.5 / P… / Rev.…**, independiente de las versiones de sus aplicaciones.

### Latest releases

Las siguientes son **OTA históricas documentadas en los archivos locales**, no las últimas publicaciones comprobadas en GitHub:

| Versión | Fecha | Resumen |
| --- | --- | --- |
| R1.5 · P1.0.5 · Rev.15 | 2026-07-26 | Perfil gráfico dirigido a MPO y configuración de servicios. |
| R1.5 · P1.0.4 · Rev.14 | 2026-07-24 | Revisión de configuración de servicios mediante Baseband. |
| R1.5 · P1.0.3 · Rev.13 | 2026-07-21 | Recursos de Open-Shell y ajustes de servicios. |

Consulta [CHANGELOG.md](CHANGELOG.md) para el historial, su procedencia y el estado de la compilación DEV identificada actualmente.

## Desarrollo

El código actual prevalece sobre comentarios y documentación anterior. Para contribuir, identifica la fase afectada, explica el comportamiento anterior y el nuevo, y documenta los efectos sobre compatibilidad. Valida los cambios de sistema en una instalación de prueba, conserva logs y registra build de Windows, hardware y estado previo; los objetivos de rendimiento necesitan mediciones comparables.

**Limitaciones comprobadas de este árbol:**

- `StartExperienceV3.exe` (en `WSCore`) está compilado desde el `StartExperienceV3.1.ahk` actual; si se edita el AHK hay que recompilarlo (configuración en `AI_MAP.md`).
- Se referencia `Components/Media/JPEGView/JPEGView.exe`, pero el archivo no está presente; las asociaciones se omiten si falta.
- EXEfinder usa rutas de `C:\Users\Administrador`; varios hooks fijan `C:\WSCore`. La portabilidad a otros perfiles/unidades es limitada.
- No existe rollback general ni recuperación transaccional ante una fase fallida; algunos scripts omiten errores o imprimen éxito sin comprobar todo el resultado.
- No se aporta una receta completa de reconstrucción de la imagen base, fuentes de todos los EXE ni una matriz de compatibilidad validada.

No se fija un roadmap de producto no respaldado por código. Las notas de `Installer_Customize` plantean automatizar recursos y la bienvenida de WinPE, pero no aportan ese pipeline terminado. Las discrepancias anteriores son asuntos de mantenimiento, no funcionalidades ya implementadas.

Los cambios nuevos se anotan primero en `Unreleased` del changelog. Al publicar, se trasladan a una sección con versión y fecha verificadas y se deja `Unreleased` disponible para el siguiente ciclo. No se asignan versiones por número de commits.

## License y créditos

El proyecto incluye una [licencia MIT](LICENSE), con copyright **2026 Christianlg97**. Los binarios, paquetes Microsoft y recursos de terceros conservan sus condiciones propias; no se ha acreditado aquí la licencia de redistribución de cada archivo. La licencia del proyecto no debe presentarse como licencia de Windows o de todo el software empaquetado.

La autoría WinSlim de Christianlg97 aparece también en REGops. WSCore integra trabajo de AutoHotkey, NSudo, Open-Shell, Thorium y las demás dependencias identificadas arriba, conservando la distinción entre automatización del proyecto y software externo.
