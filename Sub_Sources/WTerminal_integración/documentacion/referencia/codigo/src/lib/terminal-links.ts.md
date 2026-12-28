# `src/lib/terminal-links.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/terminal-links.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Enlaces de la salida: `TERMINAL_LINK_REGEX` (la expresión estricta de `@xterm/addon-web-links` ampliada a `file://`; las rutas sueltas no se detectan para no subrayar cada prompt), `isLinkActivation` (solo Ctrl + botón principal), `checkTerminalLink` (espejo de `validate_link` sin la parte del disco: esquemas `TERMINAL_LINK_SCHEMES`, longitud, caracteres ocultos, credenciales; devuelve la URL normalizada y el host que enseña la confirmación) y `linkRejectionMessageKey` (aviso por código de rechazo).

**Lo que dice el propio archivo:**

> Enlaces de la salida de la terminal: qué se subraya, con qué gesto se abre y
> qué se enseña antes de abrir. Abrir lo decide siempre el backend
> (`terminal_open_link` en `src-tauri/src/terminal/links.rs`), que vuelve a
> validar el texto: esta comprobación solo evita pedir confirmación para algo
> que de todos modos se rechazaría y prepara lo que muestra el diálogo.

*TypeScript · 86 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `TERMINAL_LINK_SCHEMES` | constante | Esquemas que puede abrir un enlace; los mismos que `ALLOWED_SCHEMES` en Rust. |
| `TerminalLinkScheme` | tipo | — |
| `MAX_TERMINAL_LINK_LENGTH` | constante | Igual que `MAX_LINK_LENGTH` en Rust. |
| `TERMINAL_LINK_REGEX` | constante | URL explícitas `http://`, `https://` y `file://`. Es la expresión estricta de `@xterm/addon-web-links` (hasta el primer espacio o comilla, sin la puntuación ni los paréntesis finales) ampliada a `file:`. Las rutas sueltas (`C:\…`, `/home/…`) no se detectan: el prompt de cmd o PowerShell es una ruta y quedaría subrayado en cada línea. |
| `isLinkActivation` | función | Solo Ctrl + botón principal abre un enlace; un clic normal sigue siendo un clic de la terminal (foco, selección). |
| `TerminalLinkRejection` | tipo | — |
| `TerminalLinkCheck` | tipo | — |
| `checkTerminalLink` | función | Comprobación previa, espejo de `validate_link` sin la parte del disco. |
| `linkRejectionMessageKey` | función | Clave de traducción del aviso para un rechazo (del frontend o del backend). |

## Relaciones

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md)
