# `src-tauri/src/terminal/links.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/terminal/links.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Enlaces de la salida (Ctrl+clic). IPC `terminal_open_link`: comprueba que `terminalLinks` sigue activo y vuelve a validar el texto con `validate_link` (`ALLOWED_SCHEMES` = `http`, `https`, `file`; hasta `MAX_LINK_LENGTH` = 2048 caracteres; rechaza controles, espacios y marcas invisibles como los controles bidireccionales, credenciales `usuario:contraseña@`, `file://` de otro equipo, rutas UNC y rutas que no existen). Las URL salen normalizadas por `tauri::Url` (dominios internacionales en punycode) y se abren con el opener de Tauri; una carpeta `file:` se abre con `platform::open_directory` y un archivo solo se muestra seleccionado en su carpeta (`reveal_item_in_dir`), nunca se ejecuta. El log guarda la acción y el host, nunca la URL entera. Con `LTERMINAL_E2E_TESTING=1` no abre nada y añade `{url, action}` a `LTERMINAL_E2E_OPENED_LINKS`.

**Lo que dice el propio archivo:**

> Enlaces de la salida de la terminal (Ctrl+clic en xterm).
>
> El frontend detecta las URL con `@xterm/addon-web-links` y los
> hipervínculos OSC 8 de xterm, pero no abre nada por su cuenta: entrega el
> texto del enlace a `terminal_open_link` y aquí se vuelve a validar. Solo
> pasan los esquemas de `ALLOWED_SCHEMES`; todo lo demás (`javascript:`,
> `ms-settings:`, protocolos de aplicaciones…) se rechaza aunque el texto
> venga de un OSC 8 escrito por un programa.
>
> - `http`/`https` se abren en el navegador predeterminado con el opener de
>   Tauri, con la URL ya normalizada (dominios internacionales en punycode).
> - `file:` nunca ejecuta: una carpeta se abre en el gestor de archivos y un
>   archivo se muestra seleccionado en la suya. Solo rutas locales que
>   existen; un `file://servidor/…` se rechaza para no convertirlo en una
>   ruta UNC que obligaría a Windows a conectarse a ese servidor.
>
> En E2E (`LTERMINAL_E2E_TESTING=1`) no se abre nada: la petición validada se
> añade a `LTERMINAL_E2E_OPENED_LINKS` para que la prueba la compruebe sin
> lanzar el navegador. El log guarda la acción y el host, nunca la URL entera
> (puede llevar tokens de un enlace de acceso).

*Rust · 598 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `terminal_open_link` | `url: String` | `openTerminalLink` | [`src/components/TerminalPane.svelte`](../../../src/components/TerminalPane.svelte.md) | `terminal:openLink` |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `ALLOWED_SCHEMES` | constante | Esquemas que un enlace de la terminal puede abrir. |
| `MAX_LINK_LENGTH` | constante | Longitud máxima del texto de un enlace. `addon-web-links` deja de unir líneas envueltas a partir de 2048 caracteres; nada más largo es un enlace que alguien quiera abrir a mano. |
| `LinkTarget` | enumeración | Qué se hará con un enlace válido. |
| `LinkTarget::action` | función | Nombre estable de la acción para la interfaz, el log y el E2E. |
| `LinkTarget::display` | función | Lo que se abre: la URL normalizada o la ruta local. |
| `LinkRejection` | enumeración | Por qué no se abre un enlace. `code` es lo que recibe el frontend. |
| `LinkRejection::code` | función | — |
| `validate_link` | función | Valida el texto de un enlace de la terminal y decide qué abrir. |
| `LinkOpenResult` | estructura | Respuesta de `terminal_open_link` para la interfaz. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`terminalLinks`

## Relaciones

**Usa:** [`src-tauri/src/config/preferences.rs`](../config/preferences.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md)

## Lo que garantizan sus pruebas

11 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Solo se admiten http https y file
- El esquema no distingue mayusculas y la url sale normalizada
- El texto que se ve es el que se abre
- Rechaza textos vacios largos o mal formados
- Las credenciales no viajan al navegador
- File abre carpetas y muestra archivos sin ejecutarlos
- File de otro equipo nunca se convierte en ruta unc
- En windows una ruta unix de file no es local
- El log no guarda la ruta ni la consulta
- La respuesta lleva solo codigos estables
- El registro del e2e exige modo de pruebas y ruta absoluta
