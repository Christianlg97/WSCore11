# WTerminal · Problemas conocidos

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › Problemas conocidos

> Lo que puede fallar, por qué y cómo se arregla.

## Problemas conocidos

## Contenido

| Página | De qué trata |
|---|---|
| [Las pestañas se quedan en blanco en Windows](las-pestanas-se-quedan-en-blanco-en-windows.md) | Falta `conpty.dll` o `WebView2Loader.dll` junto al ejecutable. |
| [El REPL de Python con `pyreadline3` en Windows, y por qué va con el ancho visible](el-repl-de-python-con-pyreadline3-en-windows.md) | `pyreadline3` llega como dependencia de muchos paquetes en Windows (humanfriendly, coloredlogs…) y, si está, el REPL de Python lo carga solo. |
| [El inventario de WSL sale incompleto](el-inventario-de-wsl-sale-incompleto.md) | La sonda rápida solo identifica la distro; al abrir Dependencias se enumeran también `/usr/local/bin`, las rutas de usuario, `~/.cargo/bin`, `~/.local/bin`,… |
| [Virtualización en Windows](virtualizacion-en-windows.md) | KVM, libvirt y virt-manager son componentes de Linux y, cuando procede, se ofrecen dentro de WSL. |
| [Catálogo WinGet](catalogo-winget.md) | En Windows `npm run check:winget` consulta todos los identificadores del catálogo con `winget show --exact` antes de compilar. |
| [El panel de dependencias abre con el catálogo estructural sin esperar a las sondas](el-panel-de-dependencias-abre-con-el-catalogo.md) | Tras preparar la primera terminal, la detección completa se calienta en segundo plano; al desplegar una herramienta se reutiliza el estado confirmado o se… |
| [El primer arranque tras compilar puede tardar](el-primer-arranque-tras-compilar-puede-tardar.md) | El antivirus inspecciona un ejecutable recién creado. |
| [Wine puede ejecutar el frontend y aun así mostrar una ventana negra](wine-puede-ejecutar-el-frontend-y-aun-asi-mostrar-una.md) | En la auditoría, WebView2 llegó a `frontend.mounted` y `app.ready-for-input`, creó `cmd.exe` y respondió al handshake, pero la superficie visible siguió… |
| [El REPL de Elm no contesta y se queda al 100 % de CPU](el-repl-de-elm-no-contesta-y-se-queda-al-100-de-cpu.md) | Escribes una expresión en el REPL de Elm (`lang:elm`), pulsas Intro y no sale nada: |
| [Un agente del chat no contesta, tarda o contesta vacío](un-agente-del-chat-no-contesta-tarda-o-contesta-vacio.md) | El chat lateral solo lanza la CLI del agente y enseña lo que escribe: |
| [Defender marca WTerminal como troyano](defender-marca-wterminal-como-troyano.md) | `Trojan:Win32/Bearfoos.B!ml`: el modelo de aprendizaje automático de Defender desconfía de un ejecutable recién compilado y sin firma de código. |
