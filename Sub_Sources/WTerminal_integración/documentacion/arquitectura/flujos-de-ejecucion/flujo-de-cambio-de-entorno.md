# WTerminal · Flujo de cambio de entorno

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Flujos de ejecución y diagnóstico](README.md)

## 5. Flujo de cambio de entorno

```text
selector / acción de entorno
  → winslim:environment-switch-started(tabId)
  → frontend invalida input/output y reinicia mirror/readiness
  → env_switch IPC valida entorno y pestaña
  → conserva cwd cuando es compatible
  → incrementa generation y detiene la PTY anterior
  → pty-clear ordenado
  → crea la nueva PTY y sus archivos temporales
  → responde consultas VT de arranque si ConPTY las hace
  → inicializador + marcador de limpieza + banner/prompt
  → environment-changed + terminal-cwd-changed
  → interfaz, explorador y sugerencias reciben el nuevo entorno
```

La limpieza se ejecuta dentro de `spawn_pty`, después de invalidar la generación
anterior y antes de que la shell nueva pueda imprimir. No se debe añadir otra
limpieza en la capa de UI: dos clears en sitios distintos producen parpadeo,
pueden borrar el prompt nuevo o reabrir una carrera de orden. La cola de
`pending_commands` retiene acciones de panel que llegaron durante la
inicialización y las libera tras el marcador de limpieza.

`TabManager::write_command` escribe la orden de una acción (instalar,
actualizar, Proyectos, LTools…) entera y de una vez en la PTY. Aun así, se
ve escribirse letra a letra: Clink, PSReadLine y ble.sh procesan cada tecla
y repintan la línea, y cada repintado llega como una lectura aparte.

- **Opción `actionCommandsAtOnce`** (encendida de fábrica desde el 15-11): pide a la sesión
  `PtySession::hold_echo`. Si la shell empieza a repintar en menos de 5 s, el
  hilo lector junta todo lo que llegue hasta ver tantos saltos de línea como
  Intro se escribieron (el de una pausa anterior y el de la orden), mientras
  siga llegando eco (huecos de menos de 1,5 s, como mucho 8 s), y lo entrega
  en una sola escritura. La orden aparece entera. El plazo cuenta desde el
  primer repintado: eran 2 s desde que se pedía, y con el equipo cargado
  Clink tardaba más en empezar y se veía letra a letra (15-11). Ese primer
  repintado tiene que haberse leído después de pedir la retención. Cada
  lectura viaja con su hora (`ReadControl::take_echo_hold`), y lo leído antes
  se entrega como siempre sin llevarse la retención. Antes, un repintado del
  prompt anterior que aún estaba en la cola se la llevaba. La retención
  esperaba entonces solo 1,5 s al siguiente trozo y, con el equipo cargado, la
  orden llegaba en 10-11 entregas (build 91, 3 de 6 con Clink; prueba
  `lo_leido_antes_de_pedir_la_retencion_no_se_la_lleva`).
- **Pestaña recién abierta** (un `.ps1` de la Biblioteca lanzado desde cmd
  abre una de PowerShell): la orden espera en `pending_commands` al marcador
  del inicializador y, con la opción encendida, no se escribe justo ahí, sino
  desde otro hilo cuando la shell lleva 250 ms callada (como mucho 3 s,
  `PtySession::wait_output_quiet`). Justo tras el marcador la shell aún pinta
  su prompt: ese salto de línea soltaba la retención antes de tiempo y
  PSReadLine, que aún no leía, repintaba la orden tecla a tecla. Lo que escriba
  un panel mientras tanto se pone detrás (`flushing_commands`). Al salir de la
  cola, la orden avisa a la pestaña (`pty-command-written`) como las demás.
- **La línea tiene que ser corta:** en PowerShell la acción va en un archivo
  (ver [Cómo se escribe cada acción en la terminal](../../uso/entorno-y-dependencias/como-se-escribe-cada-accion-en-la-terminal.md#8-cómo-se-escribe-cada-acción-en-la-terminal));
  encadenada, PSReadLine repintaba mil caracteres a cada tecla y la retención
  se rendía. La suite `components` lo comprueba con un `.bat` y un `.ps1` de
  la Biblioteca (`components-library-at-once`).
- **Seguridad:** no se pierde nada. Si la shell tarda más del plazo, se ve
  como siempre.
- **Qué no cambia:** la pestaña, el foco y el scroll del usuario son los de
  siempre.

Orden del inicializador de cada pestaña: primero las sugerencias de la línea
de órdenes (Clink, PSReadLine, ble.sh o los plugins de zsh), después el
borrado y el banner, los alias y, al final, el marcador. xterm no ve nada de
esa salida: tras el marcador recibe el banner sustituto, así que lo que se
imprima entre el banner y el marcador deja a ConPTY más abajo que xterm y el
eco de la primera orden sale despegado del prompt. Por eso las sugerencias se
cargan antes del borrado: ble.sh, por ejemplo, avisa «updating tput cache» la
primera vez que se carga con un `TERM` nuevo (tras instalarlo o actualizarlo),
y no se le puede redirigir la salida porque guarda esos descriptores para
pintar. Si aun así ConPTY acaba en otra fila (un `.bashrc` o un alias que
imprima algo), el backend añade al banner los saltos de línea o el `CUU` que
igualan las dos filas (`startup_alignment` en `terminal/tabs.rs`) y deja el
aviso «Desalineación entre ConPTY y xterm tras el arranque» en el registro.

El redimensionado solo cambia filas/columnas, mantiene el anclaje inferior y
refresca la textura de xterm. Nunca ejecuta `term.clear()` ni reescribe un prompt
local con secuencias CSI: lo primero destruiría el scrollback y lo segundo
separaría el cursor visual del cursor que realmente posee la shell.

Síntomas de una ruptura en este flujo: `fastfetch` antiguo después del cambio,
prompt doble, cursor que reaparece en una posición vieja, el comando del panel
que se pierde o la etiqueta que cambia antes de que exista una shell utilizable.
La evidencia decisiva es comparar `tabId` y `generation` en el log con el orden
`switch-started → clear → primer output nuevo → environment-changed`.

---

[← Flujo de una pestaña y las carreras de cierre](flujo-de-una-pestana-y-las-carreras-de-cierre.md) · [Flujo de directorio de trabajo y explorador →](flujo-de-directorio-de-trabajo-y-explorador.md)
