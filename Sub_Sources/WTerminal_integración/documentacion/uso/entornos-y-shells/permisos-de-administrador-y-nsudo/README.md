# WTerminal · Permisos de administrador y NSudo

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entornos y shells](../README.md) › Permisos de administrador y NSudo

## 9. Permisos de administrador y NSudo


WTerminal no necesita ser administrador. Las shells **TrustedInstaller de
NSudo** («CMD · TrustedInstaller (NSudo)» y «PowerShell · TrustedInstaller
(NSudo)») sí: NSudo pasa de administrador a TrustedInstaller con todos los
privilegios, pero no sabe pasar de usuario normal a administrador, y sin un
proceso padre elevado termina con `-1`. Para el primer paso hay tres opciones,
y la app usa sola la que haya:

| Opción | Qué hace | Se queda en la pestaña | Qué necesita |
|---|---|---|---|
| Reiniciar como administrador / Iniciar siempre como administrador | Toda la app pasa a administrador y NSudo se abre directo | Sí | Nada; se acepta el UAC |
| gsudo + NSudo | Solo esa pestaña pide el UAC (`gsudo NSudoLC.exe -U:T …`) | Sí | gsudo (Entorno y dependencias → Shells → gsudo, `winget install gerardog.gsudo`) |
| sudo de Windows + NSudo | Lo mismo que gsudo, con el sudo de Windows 11 24H2 | Solo en modo «En línea» | Activarlo o desactivarlo en Ajustes › Integración › Integración de Windows («Activar sudo en línea» / «Desactivar sudo de Windows», con el UAC) o en Configuración → Sistema → Para programadores |

## Contenido

| Página | De qué trata |
|---|---|
| [Orden de elección](orden-de-eleccion.md) | Orden de elección (`environments::nsudo_launcher`): |
| [En Ajustes](en-ajustes.md) | En **Ajustes → Sistema → Permisos de administrador** se ve el estado (si WTerminal es administrador, por dónde se abre NSudo y qué hay de NSudo,… |
| [Al abrir WTerminal](al-abrir-wterminal.md) | sí (elegir una quita la otra): |
| [La carpeta al entrar y salir de NSudo](la-carpeta-al-entrar-y-salir-de-nsudo.md) | NSudo no hereda la carpeta del proceso que lo lanza: |
| [Shells de administrador con gsudo](shells-de-administrador-con-gsudo.md) | Con gsudo instalado y WTerminal sin ser administrador, el selector ofrece además **«CMD · administrador (gsudo)»** y **«PowerShell · administrador… |
| [Acciones del catálogo que necesitan administrador](acciones-del-catalogo-que-necesitan-administrador.md) | Algunas acciones solo funcionan como administrador: |
| [Requisitos que faltan](requisitos-que-faltan.md) | Si una instalación necesita algo que no está y el catálogo tiene la acción que lo instala, esa acción va primero, en la misma orden (`resolve_requirements`,… |
| [Cómo se ve que es administrador](como-se-ve-que-es-administrador.md) | Cuando WTerminal se ejecuta como administrador, la barra superior muestra un escudo pequeño junto al botón de volver a detectar entornos (fuera de los… |
| [Pruebas](pruebas.md) | Pruebas: |
