# WTerminal · Requisitos que faltan

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entornos y shells](../README.md) › [Permisos de administrador y NSudo](README.md)

## 9.6.1 Requisitos que faltan

Si una instalación necesita algo que no está y el catálogo tiene la acción que
lo instala, esa acción va primero, en la misma orden (`resolve_requirements`,
29-11). Ejemplos: Composer para los frameworks de PHP, Ruby para sus gemas, el
DevKit de Ruby para Rails, Jekyll, Puma y Sidekiq, el SDK de .NET para sus
herramientas o GHCup para cabal.

- **El requisito** es el `requires_cmd` de la acción. Si es un comando suelto,
  se busca en el PATH. Si es una sonda `powershell:` (el DevKit:
  `RUBY_DEVKIT_DETECT`, que en Windows es el requisito de las cuatro gemas que
  compilan extensiones nativas), se ejecuta. Una sonda que no responde no
  cuenta como ausente: no se instala nada «por si acaso».
- **Un módulo de un intérprete** (`module:python:pip`, el requisito de los
  frameworks de Python) mira primero el intérprete: `python --version` tiene
  que decir «Python 3.», así que el acceso de la Microsoft Store no cuenta.
  Si falta, lo que se instala antes es el intérprete (`winget-python`); si
  está, se comprueba el módulo con `python -c "import pip"`. Hasta el 20-12
  este tipo de requisito se daba por cumplido sin mirar, y sin Python cada
  framework fallaba con «no se encontró Python» (Romen: «cuando falte Python
  y trates de instalar una herramienta que lo requiere, que te ofrezca
  instalarlo»).
- **Quién lo instala** (`requirement_provider`) es la instalación que lo
  detecta: `composer`, `winget:Paquete|ruby`… O un alias: `gem` llega con
  Ruby, `npm` con Node.js, `luarocks` con el Lua de WinGet, `cabal` con GHCup y
  `dotnet` con el SDK. Se resuelven hasta dos niveles: a Rails le falta el
  DevKit y, si falta también Ruby, se instala Ruby, que ya trae el DevKit.
- **La orden combinada** (`with_requirement`) es un script de PowerShell:
  instala el requisito, relee el PATH, comprueba que ya está (sin contar los
  accesos de `…\Microsoft\WindowsApps`) y sigue con la acción. Las acciones de cmd van por un `.cmd` temporal, porque pasarle a cmd
  una orden con comillas desde PowerShell 5.1 las rompe. Si el requisito no
  queda instalado, se para y lo dice. Si alguno necesita administrador, se
  eleva todo.

Una prueba (`cada_requisito_de_windows_tiene_quien_lo_instale`) exige que cada
requisito de un comando suelto del catálogo de Windows tenga quien lo instale.

---

[← Acciones del catálogo que necesitan administrador](acciones-del-catalogo-que-necesitan-administrador.md) · [Cómo se ve que es administrador →](como-se-ve-que-es-administrador.md)
