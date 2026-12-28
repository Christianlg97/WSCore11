# WTerminal · Instalación

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › Instalación

> Requisitos, compatibilidad, instalar, actualizar y desinstalar.

## Requisitos

## Instalación para usar la aplicación

## Contenido

| Página | De qué trata |
|---|---|
| [Para usar la aplicación](para-usar-la-aplicacion.md) | No hace falta nada adicional en la distribución instalable. |
| [Para compilarla](para-compilarla.md) | comprueba antes de compilar y dice el comando de instalación de apt, dnf y pacman si falta alguna. |
| [Para las pruebas E2E](para-las-pruebas-e2e.md) | Para ejecutar la batería E2E al final del build hace falta además `tauri-driver`, un controlador nativo compatible y una sesión gráfica. |
| [Wine para la validación cruzada](wine-para-la-validacion-cruzada.md) | Para compilar el ejecutable Windows desde Arch/CachyOS e inspeccionarlo bajo Wine, instala las herramientas de la cadena cruzada y del entorno gráfico: |
| [conpty.dll](conpty-dll.md) | En Windows la app **necesita** `conpty.dll`, `OpenConsole.exe` y `WebView2Loader.dll` junto al ejecutable. |
| [Compatibilidad](compatibilidad.md) | Qué funciona dónde, y qué está comprobado de verdad en cada build. |
| [Windows portable](windows-portable.md) | La release publica la aplicación sin instalar en `WTerminal-Unpacked-<versión>.zip`: se extrae entero y se abre `wterminal.exe`, que lleva a su lado… |
| [Windows instalable](windows-instalable.md) | La release completa (`npm run dist:win`) y su alias explícito `npm run dist:win:installer` generan un NSIS y lo publican como… |
| [Instalador modular](instalador-modular.md) | Qué se puede elegir al instalar (integración, ajustes y programas) y qué quitar al desinstalar, con su tamaño. |
| [Linux](linux.md) | Un AppImage: |
| [Carpeta propia: cachés, descargas, modelos, herramientas e historial](carpeta-propia-caches-descargas-modelos-herramientas.md) | Lo que descargan y crean desde WTerminal los gestores de paquetes, las herramientas y los REPL se guarda en `%LOCALAPPDATA%\WTerminal\entornos` (en Linux,… |
| [Gestionar la carpeta propia](gestionar-la-carpeta-propia.md) | Se abre en Ajustes → General → «Gestionar la carpeta propia…» (vista propia `StorePanel.svelte`). |
| [Cómo se actualiza cada forma de distribución](como-se-actualiza-cada-forma-de-distribucion.md) | La aplicación consulta sus actualizaciones en su repositorio propio, que se mantiene separado de los proyectos anclados: |
| [WebView2: si falta el runtime](webview2-si-falta-el-runtime.md) | Antes de crear la ventana, `platform/windows/webview2.rs` (`ensure_runtime`) comprueba si el runtime está instalado. |
| [Licencias de lo que se instala](licencias-de-lo-que-se-instala.md) | El código fuente es AGPL-3.0-only, con licencia comercial aparte (Licencia). |
