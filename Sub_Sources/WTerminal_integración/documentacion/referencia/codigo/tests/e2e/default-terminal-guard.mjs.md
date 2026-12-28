# `tests/e2e/default-terminal-guard.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `tests/e2e/default-terminal-guard.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Copia y restauración exacta de lo que registra la terminal predeterminada (HKCU). La copia queda en disco mientras dura la prueba: si se corta, la siguiente la repone.

**Lo que dice el propio archivo:**

> La terminal predeterminada de Windows vive en el registro del usuario (HKCU),
> que el perfil aislado del E2E no cubre. La prueba que la enciende de verdad
> guarda antes una copia de esas claves y la repone al terminar. La copia queda
> en disco mientras tanto: si la prueba se corta a mitad, la siguiente la repone
> antes de empezar.

*JavaScript (Node) · 90 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SERVER_CLSID` | constante | — |
| `STARTUP_KEY` | constante | — |
| `SERVER_KEY` | constante | — |
| `DEFAULT_TERMINAL_KEYS` | constante | — |
| `readRegistryValue` | función | Un valor del registro (`''` es el predeterminado), o `null`. |
| `writeRegistryDefault` | constante | Escribe el valor predeterminado de una clave. |
| `restoreDefaultTerminal` | función | Repone la copia que haya en disco y comprueba que todo quedó igual. |
| `snapshotDefaultTerminal` | función | Guarda la copia (y repone antes la de una prueba que se cortó). |

## Relaciones

**Lo usan:** [`scripts/test-installer.mjs`](../../scripts/test-installer.mjs.md), [`tests/e2e/smoke.mjs`](smoke.mjs.md)
