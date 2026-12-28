# WTerminal · Flujo global: de la ventana al prompt

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Flujos de ejecución y diagnóstico](README.md)

## 1. Flujo global: de la ventana al prompt

```text
proceso Tauri
  ├─ take_turn: si otra WTerminal está abriendo su ventana, espera a que se vea
  ├─ configuración, rutas y estado compartido del backend
  ├─ App.svelte:onMount
  │   ├─ registra una sola vez los listeners Tauri
  │   └─ app.load()
  │       ├─ tabs_list + settings_get + app_info en paralelo
  │       ├─ aplica preferencias, tema y modo de ventana
  │       └─ inicia la detección de entornos sin bloquear la primera terminal
  ├─ un TerminalPane por pestaña
  │   ├─ crea xterm.js + FitAddon y lo monta
  │   ├─ registra el terminal en terminalRegistry
  │   ├─ mide columnas/filas reales
  │   ├─ tabs_ready: libera la salida retenida por el backend
  │   ├─ frontend_reveal: muestra la interfaz mientras arranca la PTY
  │   └─ frontend_ready: libera la entrada cuando existe sesión; el smoke reintenta
  ├─ TabManager solicita la PTY en segundo plano y devuelve la pestaña
  │   └─ hilo de conexión: adjunta la sesión cuando portable-pty responde
  │   ├─ lector: bytes de la shell → salida incremental
  │   └─ waiter: final de proceso → pty-exit
  └─ inicializador, banner y prompt visible
```

Hay paralelismo intencional entre cargar ajustes, información de aplicación y
la detección de entornos. No lo hay entre “xterm existe” y “vaciar la salida
pendiente”: `tabs_ready` es la barrera que evita enviar bytes a un terminal que
aún no tiene consumidor. La detección completa se retrasa hasta que la primera
sesión puede responder para que un escaneo de PATH o de WSL no congele la
interfaz ni retrase innecesariamente el prompt.

Cada etapa tiene una condición observable. Si falla antes de `app.load()`, hay
que mirar configuración y backend; si falla entre `tabs_ready` y el primer
`pty-data`, hay que separar creación de PTY, inicializador y shell; si el evento
llega pero no se ve, el problema está en la cola del frontend, xterm, el tamaño
del viewport o el repintado.

---

[Flujo de salida PTY →](flujo-de-salida-pty.md)
