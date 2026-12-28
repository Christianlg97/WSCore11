# WTerminal · Defender marca WTerminal como troyano

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Problemas conocidos](README.md)

## 11. Defender marca WTerminal como troyano

**Qué lo provocaba.** El portable de un solo archivo. Con Windows 11 y las
definiciones 1.469.11.0, Microsoft Defender bloquea `WTerminal-<versión>-Portable.exe`
al abrirlo recién descargado, como `Trojan:Win32/Wacatac.B!ml`. Los mismos
binarios sueltos (`wterminal.exe`), el ZIP extraído y el instalador se abren sin
aviso, con la misma marca de Internet, el mismo equipo y la misma protección.
Ese `.exe` lleva otros ejecutables pegados al final, y así se reparte también
mucho malware: el final `!ml` indica que lo decide un modelo de aprendizaje
automático por el aspecto del archivo, no la firma de un virus concreto. Lo
bloquea antes de que se ejecute nada.

**Qué se cambió.** Las releases traen el instalador y el ZIP. El `.exe` único
solo se crea si se pide (`windows\build.ps1 -SingleFile`) y no se publica. Además,
cada build de release abre sus paquetes como si se acabaran de descargar de
Internet, con la protección activa (`windows/test-downloaded-packages.ps1`): si
Defender para o borra uno, la build no se da por buena. Analizar el archivo con
`MpCmdRun` no sirve para esto: daba cero amenazas en el mismo `.exe` que después
bloqueaba al abrirlo.

**Qué no garantiza.** Los modelos cambian con cada definición y WTerminal no lleva
firma de código de Windows (Authenticode), así que otra versión u otro antivirus
pueden marcarlo. Con las definiciones 1.467.152.0 ya marcaron como
`Bearfoos.B!ml` una compilación de prueba que escribía la elección del usuario por
extensión (`UserChoice`) y los archivos de arranque de las shells; ahora solo usa
[lo que Windows documenta para registrar una aplicación](../../sistema/integracion-con-windows/explorador-buscador-y-asociaciones.md).

**Qué deja a medias.** Defender se lleva el ejecutable, los accesos directos, la
entrada de «Aplicaciones instaladas» y el registro COM de la terminal
predeterminada. Los menús del Explorador, App Paths y `wterminal://` se quedan
apuntando a un programa que ya no está; las consolas y los archivos de otras
aplicaciones se siguen abriendo. Al volver a instalar y abrir WTerminal se
registra otra vez y se quita lo que dejaron las versiones anteriores.

**Qué hacer:**

1. Comprueba que el archivo es el publicado: su SHA-256
   (`Get-FileHash <archivo>`) tiene que coincidir con el de `SHA256SUMS.txt`, que
   va [firmado dos veces](../../arquitectura/tecnologias/doble-firma-ed25519-y-openssh.md).
   Si no coincide, bórralo.
2. Si coincide, envíalo a Microsoft como falso positivo en
   <https://www.microsoft.com/wdsi/filesubmission>. Cuando lo revisan, lo
   corrigen para todos los equipos con las siguientes definiciones.
3. Actualiza las definiciones y vuelve a instalar.

No hace falta apagar Defender ni excluir carpetas, y WTerminal nunca lo hace por
su cuenta.

---

[← Un agente del chat no contesta, tarda o contesta vacío](un-agente-del-chat-no-contesta-tarda-o-contesta-vacio.md)
