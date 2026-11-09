# Changelog

Historial de cambios relevantes de WinSlim 11 y WSCore. Formato inspirado en Keep a Changelog, con categorías `Added`, `Changed`, `Improved`, `Fixed`, `Removed`, `Compatibility` e `Internal` cuando corresponda.

Se conserva la nomenclatura existente `R1.5 / P… / Rev.…`. Las versiones de StartExperience, WinSlim Update y otras aplicaciones son independientes de la compilación de WinSlim.

## [Unreleased]

### Added

### Changed

### Fixed

### Removed

- StartExperience deja de instalar QuickLook: se elimina su fase (y su acceso directo en Inicio) y `ProgressMaxSteps` pasa de 40 a 39.
- Se elimina `WSCore/Components/QuickLook/` (`QuickLook.msi` y `QuickLook.lnk`).

## [R1.5-P-2.1.3-Rev.53] - 2026-09-12

### Internal

- Identificador de la compilación DEV presente en `OEMInformation\Model` de [Reg-ops.reg](WSCore_DEV/WSCore/Components/Hooks/REGops/Reg-ops.reg): `P-2.1.3_120926_Rev.53`.

Esta entrada registra una **identidad de compilación**, no una release estable ni una lista reconstruida de cambios. La fecha procede del identificador, también presente en el nombre de una ISO local. No hay notas de versión ni un diff de fuentes que permitan atribuir a esta revisión las funciones actuales de WSCore. No se infieren novedades a partir de la mera presencia de archivos.

## [R1.5-P1.0.5-Rev.15] - 2026-07-26

### Changed

- El parche Baseband incluye `DisableOverlays=1` y elimina `OverlayTestMode`, con intención de modificar el comportamiento de MPO. No constituye una prueba de mejora de FPS o stuttering, y **no es la misma configuración gráfica que la del REG actual**.
- Incluye configuración de inicio de servicios y actualiza la identificación OEM a `P1.0.5_260726_Rev.15`.

### Compatibility

- El comportamiento gráfico de este parche requiere validación con la GPU, el controlador y la carga utilizados; las notas históricas no contienen resultados comparables de rendimiento.

## [R1.5-P1.0.4-Rev.14] - 2026-07-24

### Changed

- Revisa la configuración de servicios mediante `basebandUPD.reg` y actualiza la identificación OEM a `P1.0.4_240726_Rev.14`.

### Removed

- Elimina `DelayedAutostart` de nueve servicios: `sppsvc`, `W32Time`, `StorSvc`, `SgrmBroker`, `edgeupdate`, `edgeupdatem`, `BITS`, `MapsBroker` y `WSearch`, como parte de la normalización de su configuración de inicio.

## [R1.5-P1.0.3-Rev.13] - 2026-07-21

### Fixed

- Actualiza `StartButton.bmp` y `Settings.xml` de Open-Shell para corregir, según las notas del parche, líneas de píxeles del botón Inicio en determinados escalados y resoluciones. El paquete incluye los recursos y el script que los despliega; la corrección visual no se ha validado aquí ejecutando el parche.

### Changed

- Ajusta servicios mediante Baseband y actualiza la identificación OEM a `P1.0.3_210726_Rev.13`.

### Removed

- El REG del parche elimina la clave de servicio `P9RdrService`. Es una operación histórica: el orquestador actual vuelve a enumerarlo entre los servicios manuales.

## Procedencia y límites del historial

Las entradas OTA se reconstruyeron leyendo los archivos originales dentro de:

- `Updates/Histórico OTAs/WinSlim11-OTA_P1.0.5_260726.zip`
- `Updates/Histórico OTAs/WinSlim11-OTA_P1.0.4_240726.zip`
- `Updates/Histórico OTAs/WinSlim11-OTA_P1.0.3_210726.zip`

Se contrastaron `Resources/OTA_Changelog.vbs`, `Resources/basebandUPD.reg` y los scripts/recursos disponibles. Las fechas se interpretan a partir de los identificadores `DDMMYY`, coincidentes entre paquetes y notas. Los logs archivados no se consideran pruebas de éxito de todas las operaciones.

`Updates/` y `Builds/` están excluidos por `.gitignore`: estos nombres documentan la procedencia local y no se presentan como enlaces de descarga. No se ha reconstruido la evolución intermedia entre julio y septiembre a partir de nombres de ISO, ni se han trasladado tweaks actuales al historial como si fueran novedades de una versión concreta.

## Mantenimiento

1. Añadir los cambios nuevos a `Unreleased`, describiendo comportamiento, compatibilidad o mantenimiento y su evidencia.
2. Utilizar solo las categorías que correspondan; evitar entradas basadas únicamente en nombres de archivos o número de commits.
3. Al publicar, mover las entradas a una sección con versión y fecha verificadas y actualizar el resumen del README.
4. Conservar `Unreleased` al principio con `Added`, `Changed` y `Fixed` vacíos para el siguiente ciclo. Eliminar categorías vacías de las versiones publicadas.
