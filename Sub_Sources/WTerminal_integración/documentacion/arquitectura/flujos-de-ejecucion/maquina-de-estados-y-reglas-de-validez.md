# WTerminal · Máquina de estados y reglas de validez

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Flujos de ejecución y diagnóstico](README.md)

## 10. Máquina de estados y reglas de validez

| Estado | Entrada | Permitido | Invalida |
|---|---|---|---|
| `created` | tab summary | montar xterm, preparar PTY | nada aún |
| `spawning` | spawn solicitado | esperar sesión y resize | callbacks de otra generación |
| `initializing` | PTY viva | acumular salida/comandos, responder VT | entrada prematura no encolada |
| `ready` | `tabs_ready` + prompt | entrada, resize, paneles | salida sin `tabId` |
| `switching` | cambio de entorno | clear, invalidar épocas, nueva PTY | output/click de la sesión vieja |
| `closing` | cierre o exit | liberar PTY y notificar | nuevas escrituras |
| `closed` | `tab-closed` | retirar estado y DOM | cualquier evento tardío |

Las invariantes que deben mantenerse al modificar el código son:

- Una pestaña tiene un único dueño de estado y una única PTY activa.
- Un flujo reemplazable tiene una generación backend y una época frontend.
- La salida se ordena antes de emitirse y antes de escribirse en xterm.
- La entrada se ordena por pestaña y se invalida al reemplazar o cerrar.
- El shell posee el cursor; el mirror nunca lo sustituye.
- Una respuesta asíncrona solo puede aplicar si conserva su tab, solicitud y
  contexto.
- La UI no valida por sí sola rutas, gestores, fuentes ni permisos.

---

[← Errores, rendimiento y correlación](errores-rendimiento-y-correlacion.md) · [Matriz de síntomas y primera evidencia →](matriz-de-sintomas-y-primera-evidencia.md)
