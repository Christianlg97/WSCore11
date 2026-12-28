# WTerminal · Flujo: «Actualizar todo con winget»

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Actualizar todo con winget

> El botón de Entorno y dependencias › «Aplicación y paquetes ya instalados»
> que actualiza todo lo que WinGet sabe actualizar, y dice al final qué quedó y
> por qué.

WinGet es uno de los orígenes; los demás (Microsoft Store, Chocolatey, GitHub y webs oficiales, lenguajes) y el botón que los encadena están en [Actualizar por origen](actualizar-por-origen.md).

## Lo que ve el usuario

1. Pulsa «Actualizar todo con winget».
2. En una pestaña, a la vista, WinGet va actualizando paquete a paquete.
3. Si alguno necesita administrador y WTerminal no lo es, sale «Necesitan
   permisos de administrador: …. Se vuelven a intentar elevados» y Windows pide
   el UAC **una vez**, solo para esos.
4. Al final, un veredicto: «✔ Actualizado», o «Se aplican al volver a abrirlas:
   …» (programas en uso), o «✘ Siguen sin actualizar: …» con el motivo y el
   registro de cada uno.

## La cadena, paso a paso

Hasta escribir la orden es el flujo de [instalar una herramienta](instalar-una-herramienta.md); la acción es `winget-upgrade` y su orden es el script `WINGET_UPGRADE_ALL` de [`packages/actions.rs`](../referencia/codigo/src-tauri/src/packages/actions.rs.md). Lo que hace ese script, en PowerShell, dentro de la pestaña:

| # | Qué hace | Por qué |
|---|---|---|
| 0 | Lee lo pendiente (`winget upgrade`) y prepara cada programa (`winget_prepare!`). **La carpeta:** lo que está en `…\entornos\programas\<Id>` se actualiza primero, uno a uno y con `--location` a esa misma carpeta. **El desinstalador:** al que no registró cómo quitarse en silencio (`QuietUninstallString`) se le escribe esa orden, con permiso de administrador si su entrada es de todo el equipo | WinGet no recuerda la carpeta: los programas pasaban a `C:\` y su configuración (`php.ini`) se quedaba en la vieja. Y si la versión nueva pide quitar antes la vieja, abría la ventana del desinstalador de Racket, SWI-Prolog, QEMU…, la daba por quitada y se quedaba esperando (27-12) |
| 1 | `winget upgrade --all --include-unknown --source winget …`, con la salida a la vista **y** copiada para leerla | El usuario ve el progreso; el script necesita saber qué pasó con cada paquete |
| 2 | Lee la salida línea a línea: la tabla de lo que había que actualizar, cada cabecera `[Id]`, los códigos de error, los «reinicie la aplicación» y las rutas de los registros de los instaladores | WinGet no devuelve una lista estructurada de fallos |
| 3 | Marca como «necesita administrador» los paquetes con `0x80073d28` (MSIX), `1925`, o cuyo registro MSI tenga `1303`, `1304`, `1310`, `1925`, `1926` o `1730` | Son instaladores que no pueden escribir sin permisos (por ejemplo, una carpeta creada antes como administrador) |
| 4 | Si hay alguno y WTerminal no es administrador: los **reintenta elevados, solo esos**, con gsudo, con el sudo de Windows «en línea» o, si no hay ninguno, con una ventana de administrador cuya salida se copia aquí | Un único UAC para lo que de verdad lo necesita |
| 5 | Veredicto, si el código no fue 0: lo reintentado con éxito cuenta como hecho; lo que espera a reabrirse también. Para el resto, pregunta **paquete a paquete** `winget list --id <id> -e --upgrade-available` y solo da por pendiente lo que **nombra** | `winget list` sale con código 0 y «No se encontró ningún paquete» cuando no hay nada que actualizar |
| 6 | Imprime «Actualizado», «Se aplican al volver a abrirlas» o «Siguen sin actualizar: …» con el motivo (la línea de error de WinGet) y el registro de cada uno, y una pista si el programa estaba abierto | Que el usuario sepa qué hacer sin leer cien líneas |

## Diagrama

[Diagrama: «Actualizar todo con winget»](../arquitectura/diagramas/actualizar-todo-con-winget.md).

## Si algo falla

| Mensaje | Qué hacer |
|---|---|
| «Siguen sin actualizar: X» con «el programa está en uso» | Cierra X y vuelve a pulsar. |
| «No se concedieron los permisos de administrador.» | Se canceló el UAC; vuelve a pulsar y acepta. |
| «La ventana de su desinstalador puede abrirse: respóndela…» | No se dieron los permisos para dejarlo en silencio; contesta la ventana y la actualización sigue. |
| «Se aplican al volver a abrirlas: …» | Están instaladas; el cambio se ve al reabrir esos programas. |

## Qué lo prueba

- Rust: `actualizar_todo_reintenta_elevado_solo_lo_que_pide_administrador`, con un `winget.cmd` simulado en ocho modos (todo bien, otro error, reinicio, administrador, diferido, mezcla, MSI con 1304 y lista vacía).
- Rust: `antes_de_actualizar_el_desinstalador_queda_en_silencio`, con cuatro programas inventados en «Aplicaciones instaladas»: se le escribe la orden solo al que está pendiente, es NSIS y no la tenía.
- De verdad, desde el botón, en la VM de pruebas (11-12): bat y MongoDB Shell en una carpeta de Administradores → «✔» con el reintento elevado. Ninguna suite lo lanza sola, porque actualizaría todo el equipo.
