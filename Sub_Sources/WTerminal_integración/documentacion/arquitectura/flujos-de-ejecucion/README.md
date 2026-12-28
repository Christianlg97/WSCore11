# WTerminal · Flujos de ejecución y diagnóstico

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › Flujos de ejecución y diagnóstico

> De la ventana al prompt, la salida, la entrada, las carreras y cómo diagnosticarlas.

## Flujos de ejecución y diagnóstico


La terminal no es una única llamada ni una única pantalla: es una cadena de
flujos concurrentes que comparten estado. Una regresión visible (un cursor
extraño, un espacio que parece desaparecer, parte del `fastfetch` de otra
pestaña o un explorador atrasado) puede nacer en cualquiera de estas fronteras.
La regla para depurarla es seguir el dato desde su origen hasta el píxel, y
correlacionarlo siempre por `tabId`, generación de PTY y época de entrada o
salida.

## Contenido

| Página | De qué trata |
|---|---|
| [Flujo global: de la ventana al prompt](flujo-global-de-la-ventana-al-prompt.md) | Hay paralelismo intencional entre cargar ajustes, información de aplicación y la detección de entornos. |
| [Flujo de salida PTY](flujo-de-salida-pty.md) | La salida de una pestaña sigue este recorrido, en este orden: |
| [Flujo de entrada, cursor y teclado](flujo-de-entrada-cursor-y-teclado.md) | El textarea oculto de xterm es el dueño de la edición de línea. |
| [Flujo de una pestaña y las carreras de cierre](flujo-de-una-pestana-y-las-carreras-de-cierre.md) | El `id` de la pestaña no se reutiliza durante la vida del proceso. |
| [Flujo de cambio de entorno](flujo-de-cambio-de-entorno.md) | La limpieza se ejecuta dentro de `spawn_pty`, después de invalidar la generación anterior y antes de que la shell nueva pueda imprimir. |
| [Flujo de directorio de trabajo y explorador](flujo-de-directorio-de-trabajo-y-explorador.md) | El explorador sigue al tab activo cuando está en modo automático. |
| [Flujo de paneles, ajustes y acciones configurables](flujo-de-paneles-ajustes-y-acciones-configurables.md) | `appState.svelte.ts` es el estado compartido. |
| [Flujo de instaladores, inventario y dependencias](flujo-de-instaladores-inventario-y-dependencias.md) | Una acción de instalación no es solo una etiqueta: |
| [Errores, rendimiento y correlación](errores-rendimiento-y-correlacion.md) | Los errores de JavaScript y las promesas rechazadas se envían mediante `log_frontend_error` al mismo `main.log` que el backend. |
| [Máquina de estados y reglas de validez](maquina-de-estados-y-reglas-de-validez.md) | Las invariantes que deben mantenerse al modificar el código son: |
| [Matriz de síntomas y primera evidencia](matriz-de-sintomas-y-primera-evidencia.md) |  |
| [Cómo mejorar sin reintroducir carreras](como-mejorar-sin-reintroducir-carreras.md) | Antes de cambiar un flujo, documentar su productor, consumidor, estado, barrera y evento de finalización. |
