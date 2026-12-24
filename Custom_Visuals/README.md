# Personalización de la Experiencia del Instalador (WinPE) de WinSlim

## 1. Introducción
El módulo `Installer_Customize` es la sección encargada de la personalización funcional y estética del entorno de preinstalación de Windows (WinPE - Windows Preinstallation Environment). La finalidad de estas modificaciones es adaptar la interfaz visual del instalador para reflejar la identidad del proyecto **WinSlim Reborn 2026** desde el primer instante de arranque, así como asegurar la compatibilidad con plataformas de hardware antiguo eludiendo las restricciones de CPU de las versiones modernas de Windows.

Esta carpeta no contiene los archivos que se despliegan directamente en la imagen instalada del sistema operativo, sino los recursos gráficos de origen e instrucciones técnicas empleados por el equipo durante las fases de diseño y montaje de la imagen ISO.

---

## 2. Archivos Incluidos en la Carpeta
La carpeta contiene los recursos gráficos base y notas de desarrollo necesarias para personalizar el instalador:

* `background.bmp`: Fondo de pantalla genérico del entorno WinPE (BMP, 1024x768).

* `setup.bmp`: Fondo de pantalla de la fase de inicio de la instalación (BMP, 1024x768).

* `logo.bmp`: Logotipo utilizado en el instalador (BMP).

* `winpe.jpg`: Captura de pantalla de referencia del entorno WinPE.

* `Bitmap517.bmp`: Recurso gráfico de fondo para el asistente de instalación.

* `DevNote_ISO_Experience.md`: Notas de desarrollo con próximos pasos y posibilidades de automatización de la interfaz.

* `Documentación.txt`: Instrucciones técnicas crudas para la personalización de recursos DLL e inicialización del instalador.

---

## 3. Tabla Resumen de Personalizaciones y Recursos

| Fase / Elemento | Archivo / Recurso a Modificar | Ruta de Destino en la Imagen Montada | Herramienta / Método |
| :--- | :--- | :--- | :--- |
| **Bienvenida Interactiva** | `winpeshl.ini` | `\Windows\System32\` (Subimagen de Windows Setup) | Edición de texto e integración de ejecutable `.exe` |
| **Fondo Inicial (WinPE)** | `background.bmp` (1024x768) | `\sources\` | Reemplazo directo de archivo |
| **Fondo de Inicio Setup** | `setup.bmp` (1024x768) | `\Windows\System32\` | Reemplazo directo de archivo |
| **Fondo Principal Setup** | `spwizimg.dll` (Bitmap `517 : 1033`) | `\sources\` | Resource Hacker (reemplazo de bitmap) |
| **Logo de Selección Idioma**| `spwizimg.dll` (Bitmap `409 : 1033`) | `\sources\` | Resource Hacker (reemplazo de bitmap) |
| **Validación de CPU (POPCNT)** | Reemplazo de ejecutables nativos | `\sources\` y otros (Imagen de instalación) | Sustitución por binarios limpios de la versión `19044` |

---

## 4. Procedimientos Técnicos Detallados

### 4.1 Mensaje de Bienvenida Interactivo
Para establecer una interfaz interactiva de bienvenida antes de que se inicie el asistente de discos del instalador:

1. **Creación del Ejecutable:** Se debe desarrollar y compilar una aplicación portable (por ejemplo, mediante AutoHotkey v2 compilada a `.exe`) que muestre una ventana de bienvenida informativa y un botón de aceptación.

2. **Configuración de WinPE:** Para que WinPE invoque este ejecutable antes de arrancar el instalador estándar, se debe modificar el archivo `winpeshl.ini` en la ruta `\Windows\System32\` de la subimagen de Windows Setup montada.

3. **Sintaxis del Archivo:** Se añade la ruta de la aplicación personalizada en la sección `[LaunchApp]`, asegurándose de declararla antes de la llamada a `setup.exe`:
   ```ini
   [LaunchApp]
   AppPath = %SYSTEMDRIVE%\NombreDelExe.exe
   ```
   *(Nota: Al pulsar el botón "Aceptar" en la aplicación, el proceso debe cerrarse de forma limpia para que el instalador de Windows continúe con el flujo estándar de `setup.exe`)*.

> [!CAUTION]
> **Riesgo crítico de arranque:**
> La configuración de `winpeshl.ini` es de carácter crítico. Si el ejecutable definido en `AppPath` no se encuentra en la ruta especificada, tiene un error interno o está corrupto, el proceso de arranque del instalador se detendrá por completo, dejando la imagen ISO inservible. Realice siempre validaciones en máquina virtual (VM) para cada modificación de este archivo.

### 4.2 Reemplazo de Fondos de Pantalla (Wallpapers)
El entorno WinPE utiliza archivos en formato Bitmap estándar (`.bmp`) para su interfaz visual:

* **Fondo de Pantalla Base (WinPE):** Se modifica sustituyendo el archivo `background.bmp` en la carpeta `\sources` de la ISO.

* **Fondo de Inicio de Setup:** Se modifica sustituyendo el archivo `setup.bmp` en la carpeta `\Windows\System32\` de la subimagen montada.

* **Resolución Recomendada:** 1024x768 píxeles en formato de color de mapa de bits estándar (`.bmp`).

### 4.3 Modificación Interna de Recursos de spwizimg.dll
Para sustituir el fondo de la ventana principal de instalación y el logotipo de Windows en la pantalla de idioma, se deben alterar los recursos internos de la biblioteca dinámica `spwizimg.dll` ubicada en la carpeta `\sources`:

1. Copiar el archivo `spwizimg.dll` de la carpeta `\sources` de la imagen a un directorio de trabajo local.

2. Abrir la librería con **Resource Hacker**.

3. Realizar las modificaciones de los mapas de bits:
   * **Fondo del Asistente:** Sustituir el Bitmap identificado con la clave `517 : 1033` (usando una imagen personalizada de WinSlim).
   * **Logo en Selección de Idioma:** Sustituir el Bitmap identificado con la clave `409 : 1033` (usando el logotipo de WinSlim adaptado).

4. Guardar los cambios y compilar. Reemplazar la DLL modificada de vuelta en la carpeta `\sources`.

---

## 5. Compatibilidad y Soporte de Hardware Legacy (Anti-Lockout)
Una de las directivas principales del proyecto WinSlim es garantizar la estabilidad general y evitar el bloqueo injustificado de hardware antiguo (legacy).

* **El Desafío de POPCNT:** En las compilaciones de Windows más recientes (a partir de la versión 24H2), Microsoft incluye un validador llamado `checkpopcnt.exe` y optimizaciones de núcleo que bloquean de forma estricta el arranque y la instalación en CPUs que carecen de la instrucción de hardware POPCNT (como procesadores de generaciones anteriores Intel Core 2 Duo, AMD Athlon, etc.).

* **La Solución WinSlim:** Para omitir esta restricción y prevenir cuelgues o pantallas azules (BSOD) durante el arranque del instalador, se conservan y empaquetan los binarios de la **versión 19044** (Windows 10 LTSC 21H2). Al no exigir de forma agresiva instrucciones modernas de CPU, se mantiene la compatibilidad universal en equipos legacy, logrando que el instalador de WinSlim sea completamente estable en un espectro de hardware mucho más amplio.

---

## 6. Próximos Pasos y Automatización de la Suite

Según las notas de desarrollo (`DevNote_ISO_Experience.md`), se prevén las siguientes mejoras de desarrollo:

1. **Generador de Bienvenida Automatizado:** Desarrollar en AutoHotkey v2 un script estándar de bienvenida y un compilador que genere de forma consistente el ejecutable de bienvenida con la estética e identidad visual de WinSlim.

2. **Scripting para Resource Hacker:** Diseñar un script `.cmd` que ejecute de forma silenciosa la consola de comandos de Resource Hacker, automatizando la inyección de los mapas de bits personalizados en `spwizimg.dll` para acelerar el proceso de build.

3. **Repositorio de Binarios Seguros:** Mantener un control de versiones de los binarios legacy de la compilación `19044` en el repositorio para evitar pérdidas accidentales de compatibilidad de hardware durante actualizaciones de las imágenes base.

---
*WinSlim Dev Team 2026 - Custom Pre-Install Experience & System Compatibility*
