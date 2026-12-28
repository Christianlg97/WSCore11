# WTerminal · El REPL de Python con `pyreadline3` en Windows, y por qué va con el ancho visible

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Problemas conocidos](README.md)

## 2. El REPL de Python con `pyreadline3` en Windows, y por qué va con el ancho visible

`pyreadline3` llega como dependencia de muchos paquetes en Windows
(humanfriendly, coloredlogs…) y, si está, el REPL de Python lo carga solo. Edita
la línea con la API de consola y a cada tecla borra el resto de la ventana; el
OpenConsole 1.24 que va junto a la app lo convierte en un repintado de todas las
filas de abajo por las columnas de la PTY. Medido en la VM con la `conpty.dll`
de la release (arnés propio con `CreatePseudoConsole`), por cada letra:

| ConPTY | 1024 columnas | 120 columnas |
|---|---|---|
| OpenConsole 1.24 de la app | 84 KB | 16 KB |
| El del sistema | 279 bytes | 279 bytes |

Sin `pyreadline3` (Python 3.9 o 3.10 de la misma VM), cmd sin Clink, Lua o
sqlite3 son 17-19 bytes. Con la reserva de 1024 columnas el eco iba a 2-3 letras
por segundo (build 51: la sonda de `lang:python` no acababa de escribirse en 15 s
y lo pendiente se coló en el REPL siguiente). Lo medido el 10-11, uno a uno:

1. **El ancho visible (se queda).** En Windows, el REPL de Python, en su
   pestaña o tecleado en una shell, usa el ancho visible
   ([`full-screen-app.ts`](../../arquitectura/mapa-del-codigo/README.md#mapa-de-archivos-llamadas-y-mantenimiento)): menos
   bytes por tecla. La sonda bajó de 15-21 s a 10-14 s. El E2E comprueba ese
   modo antes de escribir (`lang:python` y `python-width`). Si se apaga
   `pythonReplVisibleWidth`, vuelve la reserva.
2. **Lo que sigue pesando.** No son los bytes, sino el número de trozos: con
   pyreadline3 cada tecla llega en 63-127 lecturas de ConPTY en 13-26 ms
   (huecos de 0,2 ms de media), frente a 1-3 de Node y 1 de Python sin
   pyreadline3. Cada lectura es un evento para el frontend, con su escritura
   en xterm y su repintado. En el E2E eso son unos 250 ms por letra: la sonda
   de `lang:python` de Windows tiene 45 s de plazo, y lo tecleado no se pierde.
3. **Probado y retirado:**
   - que las teclas no esperasen a la ráfaga anterior a pantalla completa no
     cambió nada (13,3/9,5/9,4 s frente a 14,1/11,4/9,6 s);
   - agrupar la salida para todas las pestañas rompió la suite `horizontal`.
4. **La agrupación solo a pantalla completa (11-11).** La salida se agrupa
   solo con el ancho exacto, donde no hay reserva horizontal
   ([Flujo de salida PTY](../../arquitectura/flujos-de-ejecucion/flujo-de-salida-pty.md#2-flujo-de-salida-pty)): un bloque por tecla en vez
   de 63-127. Los 250 ms por letra del punto 2 son de antes de este cambio y
   no se han vuelto a medir.
5. **Instalarlo a propósito (12-11).** «Entorno y dependencias › Lenguajes ›
   Python» ofrece `pyreadline3 (Python 3.12 o anterior)` (`tool-pyreadline3`,
   solo en Windows; en Linux y macOS Python ya usa GNU readline). Da Tab,
   historial con Ctrl+R y edición de línea en el REPL. La orden es
   `python -m pip install --user "pyreadline3; python_version < '3.13'"`:
   - el marcador hace que pip no lo instale en Python 3.13 o posterior, que ya
     trae su propio REPL con todo eso (pip avisa de que no aplica);
   - con `--user` va a la carpeta de paquetes de esa versión de Python
     (`%APPDATA%\Python\Python312\site-packages`, por ejemplo), así que las
     demás versiones ni lo ven;
   - su texto lo recomienda solo hasta 3.12 y avisa del coste: el repintado a
     cada tecla, peor con `pythonReplVisibleWidth` apagado;
   - comprobar si está instalado, actualizarlo y desinstalarlo salen de la orden
     simple, como cualquier librería de Python (`ecosystem_lifecycle_actions`).

---

[← Las pestañas se quedan en blanco en Windows](las-pestanas-se-quedan-en-blanco-en-windows.md) · [El inventario de WSL sale incompleto →](el-inventario-de-wsl-sale-incompleto.md)
