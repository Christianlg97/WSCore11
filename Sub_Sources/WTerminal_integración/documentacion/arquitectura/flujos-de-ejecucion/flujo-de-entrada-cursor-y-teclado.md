# WTerminal · Flujo de entrada, cursor y teclado

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Flujos de ejecución y diagnóstico](README.md)

## 3. Flujo de entrada, cursor y teclado

```text
tecla física
  ├─ captura global de App.svelte, fase capture
  │   ├─ si coincide con un atajo: preventDefault + stopPropagation + acción
  │   └─ si no coincide: continúa hacia el textarea oculto de xterm
  └─ xterm.onData
      → TerminalPane (mirror, comandos internos y preparación)
      → api.sendInput(tabId, data)
      → inputQueues[tabId]
      → pty_input
      → note_user_input + escritura en portable-pty
      → eco de la shell / salida normal
```

El textarea oculto de xterm es el dueño de la edición de línea. La aplicación
no debe reconstruir el cursor a partir de cada tecla ni capturar flechas,
espacios, Backspace o Enter como si fueran atajos normales. `shortcutFromEvent`
exige al menos un modificador, compara también `KeyboardEvent.code` y permite
que la distribución del teclado no cambie el significado de Backslash. Así
`ArrowLeft`, `ArrowRight`, `ArrowUp`, `ArrowDown` y el espacio siguen llegando
a la shell salvo que el usuario les asigne explícitamente una combinación con
modificadores.

La cola de entrada es por pestaña y conserva el orden de las pulsaciones. Cada
envío captura una época; al cerrar o reemplazar una sesión,
`api.invalidateInput(tabId)` incrementa esa época y elimina la cola pendiente.
Una promesa de la sesión anterior no puede escribir en la nueva PTY. El estado
visual de la línea (`mirroredLine`) solo sirve para selección contextual y
acciones de cortar/borrar; no es una segunda terminal ni una fuente de verdad
para el cursor. Los espacios son ASCII ordinario (`0x20`) y se preservan en
`sendInput`.

Las pulsaciones se agrupan en lotes de 12 ms (`TERMINAL_INPUT_BATCH_MS`) y cada
lote espera sus barreras antes de llegar a la shell: la reserva de columnas, que
la salida anterior haya quedado en reposo (`outputInputReady`) y asentada
(`outputGeometryReady`), la geometría de una casilla recién activada y la cola
de resizes. **Mientras un lote espera, lo que se teclea se junta en el
siguiente** (`terminalInputInFlight`, `scheduleTerminalInputFlush`) y sale de una
vez cuando aquel se entrega.

- **Por qué (13-11):** cada lote espera un ciclo de salida entero (eco y
  asentado). PowerShell repinta la línea completa a cada tecla, y con una línea
  larga ese ciclo es de 50-700 ms.
  - Antes, lo tecleado rápido (WebDriver, un pegado de letras sueltas o
    alguien que escribe deprisa) hacía cola de 12 en 12 ms y salía a unos
    5 lotes por segundo. Al pulsar Intro aún quedaban 34-56 lotes de la línea
    y el Intro iba detrás.
  - `tab-tools` agotaba así sus 15 s en las builds 56 y 58. En la captura de la
    56 el cursor está a mitad de la línea: aún se estaba escribiendo.
  - Lo midió el escenario `hidden-enter` con `__wtInputState`:
    - **antes:** la línea larga se ejecutó a los 5,0 s o no se ejecutó en 6 s;
    - **con el arreglo** (5 pasadas): 1,1-4,9 s, con 0-1 lotes pendientes al
      pulsar Intro.
- **Lo que no cambia:**
  - el orden de las teclas y las barreras de geometría;
  - cambiar de shell descarta lo pendiente (`terminalInputEpoch`);
  - un comando interno (`:…`) vacía también lo que se estuviera juntando
    (`flushTerminalInputBeforeInternal`).
- **Lo que queda:** el Intro sigue esperando a que termine el eco del lote
  anterior. Con una línea muy larga, ese último ciclo puede llevar unos
  segundos.

Durante el arranque o un cambio de shell, `queuedInput` retiene temporalmente
las pulsaciones hasta que el banner y el prompt están completos. Toda salida de
ese estado pasa por una única función: marca la terminal disponible y vacía la
cola en el mismo orden. El camino normal espera solo un frame breve después de
`term.write`; el límite de seguridad cubre prompts no reconocibles y también
vacía la cola, por lo que nunca puede dejar espacios o texto retenidos.

Los comandos internos se interceptan únicamente cuando hay una línea completa
con el prefijo `:`. Todo lo demás se entrega a la shell, incluido un comando
que tenga espacios. El comportamiento correcto se comprueba en tres niveles:
que el evento no sea consumido por un atajo, que `pty_input` reciba la misma
secuencia y que la shell la refleje con el cursor en la posición esperada.

---

[← Flujo de salida PTY](flujo-de-salida-pty.md) · [Flujo de una pestaña y las carreras de cierre →](flujo-de-una-pestana-y-las-carreras-de-cierre.md)
