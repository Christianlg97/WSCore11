# Recursos visuales de WinSlim 11

[Volver al proyecto](../README.md#estructura-del-repositorio) · [Integración de la ISO](../README.md#preparación-de-la-imagen) · [Comprobación de PreOOBE](../AI_MAP.md#preoobe)

`Custom_Visuals/` reúne los recursos para personalizar el instalador, la imagen de Windows y los fondos. Las rutas de esta guía son relativas a esta carpeta. Trabaja sobre una copia de la imagen y comprueba el resultado en una máquina virtual.

## Recursos del instalador

| Elemento | Archivo de origen | Destino durante la preparación |
| --- | --- | --- |
| Fondo inicial de WinPE | [background.bmp](background.bmp) · 1024 × 768 | `\sources\background.bmp` del medio. |
| Fondo de inicio de Setup | [setup.bmp](setup.bmp) · 1024 × 768 | `\Windows\System32\setup.bmp` en la subimagen de Windows Setup. |
| Fondo del asistente | [Bitmap517.bmp](Bitmap517.bmp) · 1024 × 768 y [versión PNG](Bitmap517.png) | Recurso Bitmap `517 : 1033` de `\sources\spwizimg.dll`. Usar el BMP para el reemplazo. |
| Logo de selección de idioma | [logo.bmp](logo.bmp) · 267 × 84 | Recurso Bitmap `409 : 1033` de la misma DLL. |
| Referencia de WinPE | [winpe.jpg](winpe.jpg) | Referencia visual para revisar el resultado. |

Para actualizar `spwizimg.dll`, extrae una copia de la imagen de trabajo, ábrela con Resource Hacker y localiza los recursos Bitmap por identificador e idioma. Sustituye el recurso correspondiente, guarda la DLL en la copia del medio y comprueba ambas pantallas de Setup. [Documentación.txt](Documentación.txt) conserva las notas de integración con NTLite y Resource Hacker.

## Insignia de Winver y del menú de apagado

La carpeta [Insignia_Winver](Insignia_Winver/) incluye [IMAGE123.png](Insignia_Winver/IMAGE123.png) y el [procedimiento de integración](Insignia_Winver/LEEME.txt).

1. En la imagen de Windows montada, localiza `\Windows\Branding\Basebrd\basebrd.dll` y conserva una copia del original.
2. En la rama `IMG` del editor de recursos, sustituye `123 : 1033` por `IMAGE123.png`.
3. Comprueba en una VM que la insignia se muestra tanto en `winver` como en el menú de apagado.

## Fondos y tema de Windows

| Qué quieres cambiar | Dónde buscar |
| --- | --- |
| Fondos de escritorio y bloqueo para la imagen | [Web](Web/) contiene `Wallpaper/Windows/`, `4K/Wallpaper/Windows/` y `Screen/`. |
| Variantes por resolución | [Wallpaper/Web](Wallpaper/Web/) contiene la colección de resoluciones en [4K/Wallpaper/Windows](Wallpaper/Web/4K/Wallpaper/Windows/), el fondo de escritorio y la pantalla de bloqueo. |
| Imagen de referencia | [Wallpaper/img0.jpg](Wallpaper/img0.jpg) coincide con [img0.jpg de la raíz](../img0.jpg) en esta revisión. |
| Tema aplicado por StartExperience | [WSCore/Components/Visuals/Theme](../WSCore/Components/Visuals/Theme/) contiene `SlimBlack.deskthemepack` y su propio `img0.jpg`. |
| Logotipo del orquestador, botón Inicio y cursores | [WSCore/Components/Visuals](../WSCore/Components/Visuals/) contiene `Logo/`, `StartButton/` y `Cursor/`. |

Los dos árboles `Web/` y `Wallpaper/Web/` tienen archivos homónimos con contenido diferente. Antes de copiarlos, revisa la resolución y el destino. Para cambiar el tema que carga el AHK, comprueba el paquete `SlimBlack.deskthemepack`.

## Preparación de la ISO y primer inicio

El [PreOOBE.cmd de esta carpeta]($OEM$/$$/Setup/Scripts/PreOOBE.cmd) y el [PreOOBE.cmd de postinstalación](../Sub_Sources/Custom_ISO_Post-Install/$OEM$/$$/Setup/Scripts/PreOOBE.cmd) ocupan el mismo destino en el medio. [Compara sus hashes](../AI_MAP.md#preoobe) e integra una sola copia. El [archivo de respuesta](../Sub_Sources/Custom_ISO_Post-Install/autounattend.xml) ejecuta `C:\Windows\Setup\Scripts\PreOOBE.cmd` en `specialize`.

### Bienvenida opcional en WinPE

Las notas de diseño proponen una ventana de bienvenida antes de la selección de discos. El ejecutable de bienvenida y la automatización del reemplazo de bitmaps siguen pendientes. El orquestador [StartExperience](../Sub_Sources/Custom_ISO_Post-Install/StarExperienceV3/StartExperienceV3_Documentation.md) interviene después de OOBE.

Para probar la propuesta, compila una aplicación de bienvenida con un botón de aceptación y revisa `\Windows\System32\winpeshl.ini` en la subimagen de Windows Setup montada. Las notas recogen este fragmento para iniciar la aplicación.

```ini
[LaunchApp]
AppPath = %SYSTEMDRIVE%\NombreDelExe.exe
```

> [!WARNING]
> El fragmento solo muestra la llamada a la bienvenida. Conserva el flujo que inicia `setup.exe` y comprueba en una VM que al aceptar se llega al asistente de discos. Un ejecutable ausente o una secuencia incompleta puede impedir el arranque del instalador.

### Compatibilidad de la imagen base

Las notas históricas mencionan binarios de la compilación `19044` y la comprobación de POPCNT. Este directorio contiene recursos gráficos e instrucciones. La compatibilidad de cada combinación de instalador, imagen y CPU requiere pruebas de arranque e instalación.
