# `tests/e2e/fake-ai-tui.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `tests/e2e/fake-ai-tui.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Simulador de una IA de terminal (como `gh.cmd` para GitHub): caja del ancho que anuncia la PTY, spinner redibujado unas 20 veces por segundo con salida sincronizada, modo en línea o `--alt`, eco de lo escrito y respuesta; anota en `FAKE_AI_REPORT` las columnas y filas que vio. Lo usa el escenario `E2E_AI_TUI_ONLY`.

**Lo que dice el propio archivo:**

> Simulador de una IA de terminal para los E2E (Claude Code, Amp, Gemini,
> Codex…), igual que `gh.cmd` simula GitHub: no necesita cuenta ni red.
>
> Dibuja como ellas: una caja que ocupa el ancho que anuncia la terminal
> (Ink, el motor de Claude Code y Gemini, usa `stdout.columns`), un spinner
> que se redibuja unas 20 veces por segundo dentro de una actualización
> sincronizada (`ESC[?2026h … ESC[?2026l`) y el cursor oculto. Con `--alt`
> usa la pantalla alternativa, como Amp u OpenCode; sin él redibuja en línea
> subiendo el cursor, como Ink.
>
> Lo que escribe la persona aparece en la caja; Intro lo «envía» y la
> respuesta llega carácter a carácter. `/exit` o Ctrl+C restauran la pantalla;
> `/pause` deja de redibujar.
>
> Con `FAKE_AI_REPORT=<archivo>` anota una línea JSON por evento (arranque,
> cada cambio de tamaño, cada mensaje y la salida) con las columnas y filas
> que vio: así el E2E comprueba que la IA recibió el ancho VISIBLE de la
> casilla y no la reserva interna de la terminal.

*JavaScript (Node) · 166 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `size` | función | — |
| `log` | función | — |
| `fit` | función | Recorta o rellena a `width` columnas (el simulador solo usa texto de una columna por carácter, salvo el spinner, que también ocupa una). |
| `render` | función | — |
| `finish` | función | — |
| `send` | función | — |
