# WTerminal · Flujo de una pestaña y las carreras de cierre

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Flujos de ejecución y diagnóstico](README.md)

## 4. Flujo de una pestaña y las carreras de cierre

```text
crear
  → TabManager asigna tab-<contador>, entorno y cwd heredado
  → generación nueva + solicitud de spawn de PTY (sin bloquear tabs:create)
  → TerminalPane keyed por tab.id
  → xterm abre, hace fit y llama tabs_ready
  → inicializador/banner/prompt
  → pestaña lista

cerrar
  → tabLifecycleQueue serializa la intención
  → backend toma outbound_lock, mata/libera la sesión
  → emite tab-closed con el siguiente tab activo
  → frontend invalida entrada y salida
  → actualiza estado; la última pestaña cierra la ventana
```

El `id` de la pestaña no se reutiliza durante la vida del proceso. El `{#each}`
del frontend está keyed por ese id y cada `TerminalPane` permanece montado,
aunque se oculte al cambiar de panel o de distribución. Esto conserva scrollback,
selección, foco y callbacks de xterm; reciclar el nodo DOM para otra pestaña
mezclaría estado visual aunque el backend estuviera correcto.

El cierre, la creación y el ciclo de paneles pasan por colas/guardas porque el
usuario puede abrir, dividir y cerrar casi en el mismo instante. Un evento
tardío de `pty-exit`, `pty-data` o `tab-closed` se ignora si su pestaña ya no
existe. Una sesión sustituida se identifica además por `generation`, por lo
que un callback de la shell antigua no puede cerrar ni contaminar la nueva.

---

[← Flujo de entrada, cursor y teclado](flujo-de-entrada-cursor-y-teclado.md) · [Flujo de cambio de entorno →](flujo-de-cambio-de-entorno.md)
