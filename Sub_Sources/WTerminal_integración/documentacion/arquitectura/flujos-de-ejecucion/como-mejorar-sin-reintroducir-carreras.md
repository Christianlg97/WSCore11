# WTerminal · Cómo mejorar sin reintroducir carreras

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Flujos de ejecución y diagnóstico](README.md)

## 12. Cómo mejorar sin reintroducir carreras

Antes de cambiar un flujo, documentar su productor, consumidor, estado, barrera
y evento de finalización. Después:

1. Dibujar la cadena concreta (por ejemplo `tecla → xterm → IPC → PTY → eco`)
   y decidir cuál es la única fuente de verdad.
2. Añadir una guardia de generación, época o número de solicitud si el flujo
   puede ser reemplazado mientras hay trabajo pendiente.
3. Mantener la operación observable: comando visible, evento con campos de
   correlación y métrica de inicio/fin.
4. Probar la transición y la carrera, no solo el caso feliz: abrir/cerrar
   rápidamente, cambiar de entorno mientras sale el banner, escribir antes del
   prompt, navegar A→B, guardar dos preferencias seguidas y fallar un mirror.
5. Ejecutar las comprobaciones de contratos, lógica, flujos, compilación y
   smoke; si la limitación es externa (DNS, WebDriver, mirror), registrarla
   separada del resultado de la aplicación.

Los procedimientos, los contratos de producto y el inventario de archivos y
llamadas ([mapa técnico](../mapa-del-codigo/README.md#mapa-de-archivos-llamadas-y-mantenimiento)) se mantienen en este README: el
código y su descripción deben cambiar en el mismo commit cuando un flujo
descrito se modifique.

---

[← Matriz de síntomas y primera evidencia](matriz-de-sintomas-y-primera-evidencia.md)
