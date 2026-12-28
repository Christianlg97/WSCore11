# WTerminal · Integración con Windows

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › Integración con Windows

> El contrato para el sistema: pestañas desde fuera, tubería de control, traspaso de consolas y Explorador.

## Integración con Windows: contrato para el sistema


WTerminal tiene que poder ser la terminal del sistema: que lo que pida una
consola se abra en ella, que los scripts se ejecuten en ella y que el
Explorador, el buscador y cualquier programa le pidan pestañas (11-12, diseño
de Romen). Esta sección es el contrato entre **la terminal** (este
repositorio, ya hecho) y **la parte de Windows** (WinSlim, la build propia de
Romen y Christian, que lo conecta después). Todo lo de la terminal es por
usuario (HKCU y el menú Inicio del usuario) y se enciende o se apaga en Ajustes
› Sistema › Integración de Windows o con `wterminal integration set`.

## Contenido

| Página | De qué trata |
|---|---|
| [Qué ofrece la terminal y qué le queda al sistema](que-ofrece-la-terminal-y-que-le-queda-al-sistema.md) |  |
| [La línea de órdenes](la-linea-de-ordenes.md) | `wterminal.exe` atiende estas órdenes **antes** de abrir ninguna ventana (`app/open_contract.rs`, `app/external_open.rs`). |
| [La tubería de control](la-tuberia-de-control.md) | Cada ventana de WTerminal escucha en una tubería con nombre (`platform/windows/control_pipe.rs`). |
| [Elevación: siempre con el UAC](elevacion-siempre-con-el-uac.md) | Ninguna petición eleva sin que el usuario lo acepte en el aviso de Windows: |
| [Terminal predeterminada: el traspaso de consolas](terminal-predeterminada-el-traspaso-de-consolas.md) | › Para programadores › Terminal, que solo ofrece «Permitir que Windows decida» y «Host de consola de Windows»): |
| [Explorador, buscador y asociaciones](explorador-buscador-y-asociaciones.md) | Los menús, las extensiones que abre WTerminal, quién abre cada archivo con doble clic, y qué pasa al actualizar y al desinstalar. |
| [Pruebas](pruebas.md) |  |
