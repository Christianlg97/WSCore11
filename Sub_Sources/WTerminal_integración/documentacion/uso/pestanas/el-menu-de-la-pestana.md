# WTerminal · El menú de la pestaña

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Pestañas y vista dividida](README.md)

## 3. El menú de la pestaña

El **menú de la pestaña** (clic derecho, tecla de menú o `Mayús+F10` con la
pestaña enfocada) reúne renombrar, un **color** que marca su borde izquierdo
(ocho colores o ninguno), **sacarla de la vista dividida** sin cerrarla ni tocar
las demás, o **verla junto a la pestaña activa** si no se ve, y cerrarla. Las
flechas recorren el menú y `Esc` lo cierra sin cambiar nada. Como el nombre, el
color dura mientras la pestaña está abierta.

Cada opción lee qué pestaña es **antes** de cerrar el menú: «Renombrar» y
«Cerrar pestaña» lo hacían después, cuando la pestaña del menú ya no existía, y
no hacían nada (14-11, Romen: «la función de renombrar pestañas no funciona»).
La prueba `tab-tools` renombra también desde el menú.

### 3.1 Pestañas ocupadas: nombre, color y aviso al terminar (26-11)

**Qué es.** Cuando lanzas algo que tarda (`journalctl -f`, `npm run dev`,
`ping -t`, `cargo build`…), lo normal es irse a otra pestaña. Para no perder
la de la orden, WTerminal le pone sola **el nombre de la orden** y **un
color** mientras corre, y **avisa al terminar** diciendo de qué pestaña viene.

**Cómo funciona.**

- **Cuándo:** si la orden lleva más de 5 segundos (10 con el modo de bajo
  consumo, que va más lento). Los dos tiempos se cambian en Ajustes > Terminal.
  Necesita las marcas de órdenes (cmd, PowerShell, bash, zsh y fish).
- **El nombre:** el programa y, si solo no dice nada, lo que hace:
  «journalctl», «npm dev», «docker logs», «cargo build». Sin rutas ni `.exe`;
  `sudo`, `time` o `VAR=x` delante no cuentan. Al terminar vuelve el nombre de
  siempre y queda unos segundos una marca: ✓ si salió bien, ✕ si falló.
- **El color:** primero tus reglas («principio de la orden=color», por ejemplo
  `kubectl logs=pink; ping=yellow`), luego el color de su tipo y, si no se
  reconoce, uno por turno (nunca el rojo, que es el de los fallos). Los tipos
  de fábrica: registros que no paran en azul, servidores y modo desarrollo en
  verde, compilaciones y pruebas en naranja, instalaciones en morado y red en
  cian. Cada tipo tiene su desplegable en Ajustes.
- **Lo puesto a mano manda:** un nombre o un color elegidos en el menú de la
  pestaña nunca se tocan.
- **Excepciones:** editores, paginadores, monitores, otras shells, sesiones
  remotas e IA (`vim`, `less`, `htop`, `ssh`, `claude`…) duran pero se están
  usando: solo cambian el nombre, sin color, sin aviso y sin vigilancia. La
  lista se edita en Ajustes.
- **El aviso al terminar:** si la orden tardó al menos 10 segundos (20 en bajo
  consumo). Si la pestaña se ve, sale dentro de ella, como siempre. Si no, sale
  abajo en la ventana: «journalctl terminó en 3 min · pestaña 2 (cmd)», con
  **Ir a la pestaña**, **Cerrar** y **No volver a mostrar** (se recupera en
  Ajustes > Avisos). Si WTerminal no está delante, además parpadea en la barra
  de tareas.
- **Vigilar las que siguen en marcha:** con dos o más, la barra de pestañas
  enseña el botón **En marcha · N**, y la paleta tiene «Ver juntas las órdenes
  en marcha»: las junta en la vista dividida, hasta cuatro, la más reciente
  primero. Con «Al entrar en una pestaña ocupada, verla junto a las demás»
  (apagado de fábrica, porque cambia lo que ves) basta con pulsar una.
- **Separarse al terminar:** la que termina sale de esa vista a los 5
  segundos, salvo la que estás mirando, para no quitarte el resultado de
  delante. Una vista dividida hecha a mano no se toca.

**Dónde vive.** La parte pura (nombre, tipo, color, casillas) está en
`src/lib/busy-tabs.ts`, con sus pruebas en `scripts/test-frontend-logic.mjs`.
El estado vive en `appState` (`busyTabs`, `startBusyTab`, `finishBusyTab`,
`watchRunningTabs`). `TerminalPane` arranca la cuenta al pulsar Intro sobre un
prompt marcado, o cuando un botón escribe una orden, y la cierra con la marca
`D` de fin de orden. Todo tiene su ajuste en el grupo «Pestañas ocupadas y
avisos al terminar» de Ajustes > Terminal.

**Límites.** Dentro de WSL o SSH solo se sabe el nombre si esa shell tiene la
integración de WTerminal. El aviso de la ventana no es una notificación de
Windows: para eso haría falta registrar la app en el sistema.

---

[← Renombrar una pestaña](renombrar-una-pestana.md) · [Órdenes escritas (buscar en lo tecleado) →](ordenes-escritas-buscar-en-lo-tecleado.md)
