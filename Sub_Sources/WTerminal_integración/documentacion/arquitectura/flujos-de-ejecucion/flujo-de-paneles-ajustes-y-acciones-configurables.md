# WTerminal · Flujo de paneles, ajustes y acciones configurables

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Flujos de ejecución y diagnóstico](README.md)

## 7. Flujo de paneles, ajustes y acciones configurables

`appState.svelte.ts` es el estado compartido. Los paneles no deben mantener una
versión paralela de pestañas, entorno o cwd: reciben el estado, solicitan una
operación y esperan la confirmación del backend. La carga de preferencias se
serializa con `preferencesReloadRequest`; los guardados se encadenan en
`preferencesSaveQueue`. De este modo cambiar idioma, tema, densidad o varios
interruptores rápidamente no restaura un JSON antiguo por una respuesta tardía.

La UI se construye a partir de capacidades configurables: selector de entorno,
refresco, idioma, barra de pestañas, explorador, paneles de Dependencias,
Proyectos y Biblioteca, acciones rápidas, modo de terminal limpia y controles
de ventana. El botón **Logs** no forma parte de esa superficie: fue retirado.
Los logs siguen existiendo como dato de diagnóstico, pero no como botón fijo
que el usuario tenga que conservar.

Hay veintidós acciones mapeables en `src/lib/shortcuts.ts`: paleta de
comandos, buscar en el historial, pestaña nueva, siguiente/anterior, división,
explorador, terminal limpia, cuatro direcciones, Ajustes, Proyectos,
Biblioteca, Dependencias, cerrar panel, refrescar entornos, seguir ruta, llevar
la terminal a la carpeta, limpiar terminal y abrir el explorador del sistema.
Las diez últimas de utilidad no tienen asignación de fábrica; una cadena vacía
significa “disponible para grabar”, no “fallo”. Los valores se normalizan y
comparan por código físico cuando procede.

Todas las acciones con atajo, salvo las cuatro direcciones y la propia paleta,
acaban en `runAppAction` (`App.svelte`), el mismo manejador que usa la paleta de
comandos: una acción hace lo mismo se pida con el teclado, con un botón o desde
la paleta. `scripts/test-frontend-logic.mjs` lo comprueba en las dos
direcciones (cada entrada de `PALETTE_APP_ACTIONS` tiene su `case` en
`runAppAction` y cada atajo con acción tiene su entrada en la paleta). La paleta
añade lo que ya existía sin atajo —cambiar de entorno, abrir un REPL, tema,
fuente, idioma, los comandos `:` y las acciones fijadas de LTools— llamando a
los mismos manejadores que el selector, `:repl`, `:theme`/Ajustes, el
interceptor de `:` y la Biblioteca.

Los defaults direccionales son `Ctrl+Alt+flechas` (22-11; antes `Ctrl
izquierdo+A/D/W/S`, que se comía esas teclas de las shells) y solo actúan con
la pantalla partida: con una sola terminal la tecla llega a la shell. Un atajo
de Ctrl + letra puesto a mano sigue pidiendo el Ctrl izquierdo, para que el
derecho llegue a la shell. Si
un atajo no funciona, revisar primero el valor normalizado en Ajustes y luego
si el evento fue consumido por un input con `data-shortcut-input`; no añadir un
segundo listener local al componente de terminal.

Los perfiles que aún contengan exactamente el conjunto heredado
`Alt+ArrowLeft/Right/Up/Down` se migran al leerlos. La migración solo actúa si
coinciden las cuatro asignaciones antiguas; una configuración parcial o
personalizada se conserva.

---

[← Flujo de directorio de trabajo y explorador](flujo-de-directorio-de-trabajo-y-explorador.md) · [Flujo de instaladores, inventario y dependencias →](flujo-de-instaladores-inventario-y-dependencias.md)
