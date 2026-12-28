# WTerminal · Catálogo WinGet

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Problemas conocidos](README.md)

## 5. Catálogo WinGet

En Windows `npm run check:winget` consulta todos los
identificadores del catálogo con `winget show --exact` antes de compilar. Esto
detecta IDs retirados o mal escritos; la descarga real sigue dependiendo de que
el manifiesto del editor esté vigente, por lo que un error HTTP del proveedor
queda registrado por WinGet y no se confunde con un fallo de la aplicación. Las
consultas se hacen en serie para evitar locks de la caché de WinGet y, si alguna
falla, se actualiza la fuente una vez y se reintenta antes de detener la build.
Si también falla esa actualización, la comprobación no inventa un diagnóstico:
en Windows hay que revisar `winget source list` y, si la fuente está dañada,
ejecutar `winget source reset --force` seguido de `winget source update`. El
reset devuelve las fuentes a las predeterminadas y puede quitar fuentes
personalizadas.
Maven, Gradle, Ant, Dart, Kotlin, Elixir, Nim y Scala no se anuncian con IDs
fiables de WinGet para este catálogo; sus acciones de Windows usan Chocolatey
como vía alternativa y preparan el gestor si todavía no está instalado. Elixir
documenta oficialmente ese procedimiento y su paquete incorpora Erlang como
dependencia. PostgreSQL usa el ID versionado `PostgreSQL.PostgreSQL.18`
que publica la fuente actual y, si WinGet no puede instalarlo, prueba el paquete
`postgresql` de Chocolatey. El panel indica expresamente cuándo interviene
Chocolatey porque es una fuente comunitaria, no un manifiesto de WinGet.

Racket tiene otro plan B: el manifiesto de WinGet lleva desde el 24-10-2026 un
hash que no coincide con el instalador que publica Racket, y el paquete de
Chocolatey se quedó en la 9.0. Si WinGet falla, `RACKET_OFFICIAL_INSTALL`:

1. Lee la versión estable de `download.racket-lang.org/version.txt`.
2. Busca en la página de esa versión el SHA-256 del instalador de 64 bits.
3. Lo descarga y lo ejecuta en silencio (`/S /D=`) solo si coincide.
4. Lo deja en `<carpeta propia>\Racket.Racket` y lo pone en el PATH del usuario.

Si no encuentra la suma, no descarga nada.
VMware Workstation Pro tampoco se intenta buscar con WinGet: se abre su descarga
oficial en el portal de Broadcom, que requiere iniciar sesión y completar la
descarga manualmente.

Para ampliar el catálogo de lenguajes de Windows sin fingir que existe un
instalador nativo para cada ecosistema, también se ofrecen Haxe, Octave, Racket,
Maxima, SBCL, SWI-Prolog, Erlang y SQLite mediante WinGet. OCaml se ofrece como paquete UCRT64
independiente de MSYS2. GCC, GFortran y GDB se instalan como
toolchain UCRT64 de MSYS2 y se añade su `ucrt64\\bin` al PATH del usuario; la
acción busca la raíz real de MSYS2 en vez de asumir una única carpeta. Las
órdenes que no van por PowerShell se escriben tal cual en cmd, donde la
comilla simple no agrupa: `golang-migrate` lleva sus etiquetas con comas
(`-tags postgres,mysql,sqlite3`) y un test lo vigila en todo el catálogo; y
Diesel se instala en Windows con SQLite dentro (`diesel_cli_install`), porque
de serie pide las bibliotecas cliente de MySQL y PostgreSQL (28-11). El SDK
de .NET es el 10 (`Microsoft.DotNet.SDK.10`, `dotnet-sdk-10.0` en Linux), la LTS
vigente: el 8 dejó de tener soporte el 10-11-2026. Se da por instalado solo si
`dotnet --list-sdks` devuelve uno 10 o posterior (`DOTNET_SDK_DETECT`), no por
existir `dotnet.exe` (otros programas instalan los runtimes) ni con solo el 8:
entonces la acción ofrece instalar el 10 a su lado. Con él, las herramientas de
dotnet (dotnet-ef, ASP.NET Code Generator, CSharpier, NSwag y Paket) van sin
versión fijada. Sus ramas actuales (dotnet-ef 11, Code Generator 10, CSharpier
1.4, Paket 12) solo se publican para net10.0, y con el SDK 8 fallaban con
«DotnetToolSettings.xml no se encontró en el paquete» o había que fijar ramas
viejas una a una (29-11). Las de
Elixir (`mix archive.install` / `escript.install`) llevan `--force`: sin él,
Mix preguntaba «Do you trust and want to install…? [Yn]» y la acción se
quedaba esperando. Las de Cabal hacen antes `cabal update`: un Cabal recién
instalado no tiene el índice de Hackage y respondía «Unknown package». Instalan
con `--overwrite-policy=always`, porque «Actualizar» repite la orden y, con el
ejecutable ya puesto, cabal se negaba a pisarlo. En Windows, además, añaden al
PATH del usuario su carpeta de programas (`cabal path --installdir`, o
`CABAL_DIR\bin`; `CABAL_INSTALLDIR_ON_PATH`). Sin eso, GHCup fija
`CABAL_DIR=C:\cabal` y hlint, ormolu y fourmolu quedaban en `C:\cabal\bin`: se
instalaban, pero escribirlos en una terminal daba «no se reconoce» (29-11). Haskell
Language Server, en cambio, se instala en Windows con `ghcup install hls`, ya
compilado para las versiones de GHC de GHCup, y se detecta por
`haskell-language-server-wrapper` (`GHCUP_HLS_DETECT`). Compilarlo con Cabal
tardaba más de una hora y fallaba al desempaquetar: sus datos de prueba pasan
de 260 caracteres de ruta (Cabal-7125, 29-11). Para
detectar lo instalado (29-11, VM nueva): `go install` deja el ejecutable con el
último elemento de la ruta sin el sufijo de versión mayor (`go_binary_name`:
`goreleaser/v2` → `goreleaser`, no `v2`); los archivos de Mix se miran también
en su carpeta (`mix_archive_on_disk`), porque `mix archive` de Elixir 1.20 no
listaba Phoenix ni Nerves; y lo de Cabal se busca por su ejecutable, en el PATH
o en `CABAL_DIR\bin` (`cabal_executable_installed`), porque `cabal list
--installed` solo ve la base de paquetes de GHC. Swift fija para el usuario
`MIMALLOC_DISABLE_REDIRECT=1` (`SWIFT_MIMALLOC_SETUP`): su `mimalloc-redirect`
no arranca en Windows 11 24H2 al día y `swift`/`clang` salían con 0xC0000142.

**Composer** (`windows-composer`). No está en WinGet: allí solo hay «Bot
Framework Composer», que no tiene nada que ver. Sin él fallaban los 14
frameworks de PHP del catálogo (29-11).
- La acción descarga el instalador de getcomposer.org y lo ejecuta solo si
  coincide con la firma SHA-384 que publican aparte (`installer.sig`).
- Deja `composer.phar` y un `composer.bat` en `<carpeta propia>\Composer`, o en
  `%LOCALAPPDATA%\Programs\Composer`.
- Pone en el PATH del usuario esa carpeta y la `vendor\bin` global (Laravel,
  PHPUnit, PHPStan…).
- Va antes que los frameworks, en el apartado de lenguajes.
- En Linux y macOS es el paquete `composer` del gestor (`php-composer2` en
  zypper).
- Los frameworks comparten el proyecto global de Composer y se instalan con
  `--with-all-dependencies`, para que Composer ajuste lo ya instalado (Pest
  chocaba con PHPUnit).
- Pest trae un plugin de Composer. Antes de instalarlo, la acción le da permiso
  (`composer global config --no-plugins allow-plugins.pestphp/pest-plugin true`);
  si no, Composer preguntaba «Do you trust…» y la instalación se quedaba
  esperando (29-11). La lista está en `composer_allowed_plugins`.

**El DevKit de Ruby.** Rails, Jekyll, Puma y Sidekiq fallaban con «make failed:
No such file or directory - make». La acción de Ruby instalaba GnuWin32.Make,
que no llegaba a la compilación, y aun así faltaban gcc y el resto. Ahora:
- Ruby deja listo el DevKit con `ridk install 1 2 3`: MSYS2, el que ya haya o uno
  nuevo; su actualización; y la toolchain UCRT64 con `make`.
- Quien ya tiene Ruby tiene una acción propia, `windows-ruby-devkit`
  (`RUBY_DEVKIT_SETUP`).
- Se da por instalado si alguna raíz de MSYS2 tiene `usr\bin\make.exe` y
  `ucrt64\bin\gcc.exe` (`RUBY_DEVKIT_DETECT`).

Haskell
usa GHCup y su bootstrap oficial de PowerShell, que puede instalar GHC, Cabal,
Stack y HLS. AutoHotkey v2 también tiene instalador WinGet y una detección que
contempla instalaciones fuera del PATH. Las fuentes alternativas solo se
ofrecen cuando tienen una sonda posterior verificable, y no se convierten en
instaladores Linux ni en acciones de WSL por accidente.

El bloque de herramientas de desarrollo incluye GitHub CLI, Git LFS, ripgrep,
fd, fzf, bat, eza y just; Windows añade Terraform, OpenTofu, AWS CLI y Azure CLI.
Contenedores y Kubernetes incluye Docker, Podman, kubectl, Helm y k9s, y en
Windows también minikube, kind y Kustomize. Linux solo presenta una entrada
cuando el gestor detectado tiene un nombre de paquete conocido; no se fuerza un
paquete de otra distribución para igualar contadores.

---

[← Virtualización en Windows](virtualizacion-en-windows.md) · [El panel de dependencias abre con el catálogo estructural sin esperar a las sondas →](el-panel-de-dependencias-abre-con-el-catalogo.md)
