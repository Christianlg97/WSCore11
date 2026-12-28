# WTerminal · La batería ampliada, y los fallos que no paran la release

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 9. La batería ampliada, y los fallos que no paran la release

En Windows, la batería ampliada se ejecuta automáticamente tanto en modo
interactivo como no interactivo; solo `-NoExtendedTests` la omite. Las sondas de shells y herramientas se
acumulan aunque alguna falle, de modo que el E2E no se pierde por un único
runtime averiado. Un fallo de sonda, WebDriver, E2E o WSL cruzado ya no impide
comprimir ni publicar la release: se muestra junto al resumen final y el
proceso termina con código 1 para que CI lo detecte. `-StrictTests` sigue
convirtiendo también las ausencias opcionales en ese diagnóstico final. El
informe E2E se conserva en `%TEMP%\wterminal-e2e-<id>.json` cuando falla.

### 9.1 Las sondas ven las variables nuevas del usuario (21-12)

`Refresh-EnvironmentPath` (`windows/build.ps1`) y `scripts/probe-windows-tools.ps1`
recogen, además del PATH, las variables **nuevas** del usuario y de la máquina:
las que existen en el registro pero no en el proceso. Nunca cambian una que el
proceso ya tenga, igual que la app al acabar una instalación (`NEW_VARIABLES_PS`).

**Por qué.** En la build completa del 21-12, las sondas de Swift y Clang
fallaron con `-1073741502` (0xC0000142) y `-1073740791` (0xC0000409), y
Windows enseñó «clang.exe - Error de la aplicación … La memoria no se pudo
written». El fallo estaba en `mimalloc.dll` de la toolchain de Swift. El
instalador de Swift crea `MIMALLOC_DISABLE_REDIRECT=1` en el usuario, pero la
build heredó un entorno anterior a esa instalación. Con la variable puesta,
`clang --version` (21.1.6) y `swift --version` (6.4.4) responden bien.

### 9.2 Kotlin necesita JDK 17 o superior

Kotlin 2.5 ya no arranca con Java 8 («running Kotlin compiler using JDK 8 will
not be supported»). La sonda de Kotlin falla si el único Java es un JRE 8.

El catálogo daba «Java (JDK)» por instalado en cuanto respondía `java -version`,
aunque fuera un JRE suelto: el Java 8 de Oracle que dejan otros instaladores en
`Common Files\Oracle\Java\java8path`. Desde el 21-12 se comprueba con
`javac -version`, que solo tiene un JDK. Así la tarjeta ofrece instalar el JDK 21
(Temurin) cuando falta.

### 9.3 Los programas de la carpeta propia (21-12)

En la build completa del 21-12, la batería dio por no instalados MariaDB,
PostgreSQL, R, OpenVPN y QEMU, aunque estaban instalados con la carpeta propia
(`winget --location` en `<carpeta>\programas\<id>`) y la interfaz los
encontraba. `scripts/probe-windows-tools.ps1` ya miraba desde el 06-12 la
carpeta que registró cada instalador, pero la build no usa ese script: tiene su
propio `Resolve-ProbeExecutable` en `windows/build.ps1`, que solo buscaba en el
PATH y en Program Files.

Ahora las dos sondas buscan igual: la carpeta registrada en «Aplicaciones
instaladas» (`InstallLocation` o la del icono) y, si no hay ninguna (OpenVPN),
las carpetas de programas de WTerminal (`Get-WTerminalProgramRoots`):
`WTERMINAL_PROGRAMS` dentro de una pestaña y, fuera, la que diga
`toolchainStoreCategoryDirs` (`programs=…`) o `toolchainStoreDir` en
`%APPDATA%\WTerminal\settings.json`, y la de fábrica. Con eso la batería pasa
de 49 a 54 de 54 en la VM. OpenVPN y VirtualBox no registran su carpeta en
«Aplicaciones instaladas»: la batería la lee de su propia clave
(`HKLM\SOFTWARE\OpenVPN` y `HKLM\SOFTWARE\Oracle\VirtualBox`), igual que la
aplicación.

---

[← Argumentos y combinaciones](argumentos-y-combinaciones.md) · [Niveles de validación (Windows) →](niveles-de-validacion-windows.md)
