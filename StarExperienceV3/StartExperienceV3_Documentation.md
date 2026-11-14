# 🚀 WinSlim _Reborn_ 2026 — StartExperienceV3

## 📝 Descripción General
`StartExperienceV3.ahk` es el núcleo de la fase de post-instalación de **WinSlim _Reborn_ 2026**. Se trata de un script automatizado desarrollado en **AutoHotkey v2.0.21 x64** diseñado para configurar, optimizar y personalizar el sistema operativo de forma desatendida.

El script integra optimizaciones de registro, instalación de software esencial, configuración de planes de energía y ajustes visuales premium, garantizando una experiencia de usuario fluida desde el primer inicio.

---

## 🛠️ Arquitectura y Tecnologías
- **Motor**: AutoHotkey v2 (x64) con interfaz gráfica nativa.
- **Elevación de Privilegios**: Integra **NSudo** (`NSudoLG.exe`) para ejecutar comandos críticos con privilegios de **TrustedInstaller (TI)**.
- **Resolución de Rutas**: Utiliza detección dinámica de `SysNative` para evitar la redirección `SysWOW64` en sistemas de 64 bits, asegurando el acceso directo a herramientas de `System32`.
- **Logging en tiempo real**: Genera un archivo detallado `C:\WSCore\StarExperienceV3_LOG.txt` con la trazabilidad de cada comando ejecutado.

---

## ⚙️ Funciones del Motor de Ejecución
El script utiliza dos motores diferenciados para la gestión de permisos:

### 1. `RunTI(cmd)` — Privilegios de TrustedInstaller
- **Uso**: Comandos `BCD`, `PowerCfg`, `Dism`, `SchTasks`, `RegDelete` y cualquier modificación en `HKLM`.
- **Evolución**: Implementa una sintaxis blindada con comillas simples que garantiza la compatibilidad con NSudo y CMD.
- **Blindaje**: Detecta automáticamente si el comando ya incluye la extensión `.exe` para evitar duplicidad de nombres en la shell.

### 2. `RunAdmin(cmd)` — Privilegios de Administrador
- **Uso**: Comandos de usuario, copias de archivos (`XCopy`), instalaciones de aplicaciones (`Thorium`) y registros en `HKCU`.
- **Evolución**: Diseñado para devolver `Status: 0` en el 100% de las operaciones de usuario mediante una sintaxis simplificada de CMD.

---

## 📦 Módulos Principales de Configuración

### 🔘 OpenShell — Menú de Inicio Clásico
Tras múltiples fases de depuración, la instalación de OpenShell se ha delegado a un script especializado para garantizar el éxito en el 100% de los escenarios:
- **OpenShellInstall.cmd**: Un script helper que gestiona la detención de procesos (`Explorer.exe`, `StartMenuExperienceHost.exe`), la instalación del MSI y la limpieza.
- **Instalación Silenciosa**: Se instala únicamente el componente de Menú de Inicio.
- **Carga de Perfil**: Importación instantánea del archivo `MenuSettings.xml` para aplicar el diseño WinSlim sin intervención del usuario.
- **Blindaje de Shell**: El script asegura que el menú de inicio esté operativo antes de devolver el control a StartExperience, evitando el error 1603.

### 🛠️ Configuración y Optimización de Servicios (WSSE Certified V11)
- **Sincronización con Reg-ops.reg**: Aplica la configuración completa de los 227 servicios del sistema categorizados en Inicio Automático (43), Automático Retrasado (6), Manual (137) y Desactivado (41).
- **Ejecución Atómica y Privilegios**: Despliega un lote atómico bajo privilegios de TrustedInstaller (`RunTI`) configurando tanto el Administrador de Control de Servicios (`sc.exe config` / `sc stop`) como el registro del sistema (`HKLM\SYSTEM\CurrentControlSet\Services`).

### 💾 Optimización del Sistema (BCD & Power)
- **Temporizadores TSC/Boot**: Desativa `disabledynamictick` y `useplatformclock` para minimizar la latencia del sistema.
- **WinSlim Boost**: Importación y activación forzada de un plan de energía optimizado para alto rendimiento.
- **SmartPageFile (G1+)**: Fase "Optimizando archivo de paginación", tras desactivar la hibernación. Ejecuta `Hooks\AutoPageFile\WinSlim_SmartPageFile.vbs` (sin argumentos) para fijar `C:\pagefile.sys` a un tamaño fijo calculado e instalar la tarea Adaptive Boot. Se aplica con el reinicio final; diagnóstico en `%ProgramData%\WinSlim\SmartPageFile\`.

### 🧩 Dependencias y Software
- **AIO Runtimes**: Instalación silenciosa de .NET Framework 4.8.1, Visual C++ Redistributables (2005-2022), DirectX y Java.
- **Navegador**: Instalación y limpieza automática de **Thorium Browser**.
- **Visuales**: Aplicación de temas `.deskthemepack` y limpieza del historial de wallpapers.

---

## 📊 Sistema de Logs y Depuración
El archivo de log utiliza el siguiente código de estados para facilitar el mantenimiento:
- **`Status: 0`**: Operación completada con éxito.
- **`Status: 1`**: Aviso de sistema (el recurso ya existe o el comando fue denegado/bloqueado por procesos activos).
- **`Status: -1`**: Error de sintaxis crítico o ejecutable no encontrado (corregido en V3 mediante `m["exe"]`).

---

## ⚠️ NOTAS PARA DESARROLLO (DevNotes)
> [!IMPORTANT]
> **COMPILACIÓN**: El script **DEBE** compilarse obligatoriamente para arquitectura **x64**. Si se compila en x86, la resolución de rutas a `System32` fallará debido a la redirección de Windows.

> [!TIP]
> **SINTAXIS AHK v2**: Al realizar modificaciones en los motores de búsqueda `RegExMatch`, el acceso a grupos de captura nombrados debe realizarse mediante la sintaxis de corchetes `m["grupo"]`. El uso de propiedades directas `m.grupo` es inválido y causará que el script devuelva `Status: -1`.

---
**WinSlim _Reborn_ 2026** — *Keep it Slim, Keep it Fast.*
