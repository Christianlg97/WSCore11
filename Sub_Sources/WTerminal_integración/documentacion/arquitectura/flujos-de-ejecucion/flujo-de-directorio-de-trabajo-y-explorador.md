# WTerminal · Flujo de directorio de trabajo y explorador

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Flujos de ejecución y diagnóstico](README.md)

## 6. Flujo de directorio de trabajo y explorador

```text
prompt / salida de la shell
  → inspector prioriza OSC 7 y usa el prompt como respaldo
  → TabManager actualiza cwd de la pestaña
  → terminal-cwd-changed(tabId, cwd, envId)
  → ExplorerSidebar decide si sigue a la terminal
  → agrupa ráfagas de foco y conserva la última solicitud pendiente
  → explorer_follow / lectura del backend
  → solo la respuesta cuyo request y tabId siguen vigentes se pinta
```

El explorador sigue al tab activo cuando está en modo automático. Una carpeta
que el usuario haya elegido manualmente no se pisa hasta que se solicite seguir
la terminal, se cambie el foco o se use el botón correspondiente. Cada lectura
tiene un número de solicitud: si el usuario navega de `A` a `B` y la respuesta
de `A` llega tarde, se descarta en vez de sobrescribir `B`.

Fish y otras shells modernas publican el directorio mediante OSC 7
(`file://host/ruta`); se decodifican también rutas con espacios escapados. Esa
señal no depende del aspecto del prompt y es la fuente preferida. Los patrones
de cmd, PowerShell, MSYS, Bash, zsh, fish/Pure y Starship siguen siendo el
respaldo para sesiones que no emiten OSC 7. Las llamadas repetidas por mostrar
el panel, cambiar de pestaña y enfocar xterm se coalescen: se hace una lectura
y, si durante ella llega otra solicitud, una sola lectura final. Así se evita
que una ráfaga invalide todas las respuestas antes de pintar siquiera la ruta
inicial.

Llevar el explorador a una ruta (`cd` desde el explorador) debe pasar por la
ruta validada y el comando de cambio de directorio del backend; la UI no debe
componer una orden con texto sin validar. El flujo inverso, seguir la terminal,
usa el `cwd` detectado, no una segunda copia del estado mantenida por el panel.

---

[← Flujo de cambio de entorno](flujo-de-cambio-de-entorno.md) · [Flujo de paneles, ajustes y acciones configurables →](flujo-de-paneles-ajustes-y-acciones-configurables.md)
