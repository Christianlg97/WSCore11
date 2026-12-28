# `src-tauri/src/platform/windows_shell_extras.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/windows_shell_extras.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): El acceso «WTerminal» del buscador, qué terminal predeterminada tiene puesta Windows y lo que se enciende de fábrica, una vez por usuario y por versión (`ExtrasDefaults`).

**Lo que dice el propio archivo:**

> Lo que completa la integración con Windows: el acceso «WTerminal» del
> buscador, qué terminal predeterminada tiene puesta Windows, y lo que se
> enciende de fábrica, una vez por usuario y por versión.
>
> Los menús de las carpetas están en `explorer_menus`; las extensiones, en
> `script_associations`; lo que escribían las versiones anteriores, en
> `windows_shell_legacy`. Todo es por usuario, y el estado es lo que hay en el
> registro: lo que se ve en Ajustes es lo que Windows usa.

*Rust · 704 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SEARCH_SHORTCUT` | constante | El acceso directo que encuentra el buscador: solo el nombre del programa. |
| `LEGACY_SEARCH_SHORTCUTS` | constante | Los nombres que tuvo antes: se borran al ponerlo con el de ahora. |
| `DEFAULTS_VERSION` | constante | La versión de lo de fábrica. Cada fila de la tabla (`scripts/runners.rs`) dice en cuál llegaron su menú y su doble clic: al subirla, a quien tenía la anterior solo se le enciende lo nuevo. La 7 trae todas las extensiones que sabe ejecutar WTerminal y deja los tipos de archivo de las demás aplicaciones como estaban. La 8 quita «Abrir con WTerminal» de cualquier archivo (ahora tiene su casilla, apagada) y enciende la terminal predeterminada. |
| `DELEGATION_LET_WINDOWS_DECIDE` | constante | Los CLSID que se conocen de `HKCU\Console\%%Startup`, comprobados en el código de Windows Terminal (`src/propslib/DelegationConfig.hpp` y su `Package.appxmanifest`). Cualquier otro sale como `other`. |
| `DELEGATION_CONHOST` | constante | — |
| `DELEGATION_WT_CONSOLE` | constante | — |
| `DELEGATION_WT_TERMINAL` | constante | — |
| `DELEGATION_WT_DEV_CONSOLE` | constante | Los de la build de desarrollo de Windows Terminal (`DelegationConfig.hpp`). |
| `DELEGATION_WT_DEV_TERMINAL` | constante | — |
| `HANDOFF_KEY` | constante | Donde queda el CLSID del servidor de `ITerminalHandoff` que recibe las consolas en WTerminal (`default_terminal`, o la parte del sistema en WinSlim). Solo si está y está registrado cuenta como terminal predeterminada propia. |
| `HANDOFF_CLSID_VALUE` | constante | — |
| `normalize_clsid` | función | Un CLSID con llaves (`{8-4-4-4-12}` hexadecimal), en mayúsculas; si no lo es, `None`. Lo que escribe otro programa nunca se usa sin pasar por aquí. |
| `classify_delegation_with_own` | función | Como `classify_delegation`, y `wterminal` si `DelegationTerminal` es el CLSID del servidor propio. |
| `classify_delegation` | función | Lo que hay en `%%Startup`, con nombre. |
| `DefaultTerminalStatus` | estructura | La terminal predeterminada de Windows, tal como está. |
| `ShellExtrasStatus` | estructura | — |
| `status` | función | — |
| `create_shortcut` | función | — |
| `search_registered` | función | — |
| `set_search` | función | «WTerminal» en el menú Inicio del usuario y «terminal» en Win+R. |
| `status` | función | — |
| `ensure_defaults` | función | Al arrancar. La primera vez, y al llegar una versión nueva de lo de fábrica, enciende lo que toca; las demás, pone al día lo registrado, se queda con lo de las copias que ya no existen y ofrece las extensiones cuyo programa acaba de aparecer. |
| `update` | función | Las extensiones y los menús, de la versión `applied` (0, ninguna) a esta. Con los menús apagados no se enciende nada nuevo. |
| `remove` | función | Desinstalación: fuera lo de esta copia y lo de las que ya no existen; lo de otra que sigue existiendo se queda. Si no queda nada, se olvida también lo recordado, y una reinstalación empieza de nuevo. |
| `remove_shortcut` | función | El acceso del menú Inicio del usuario, al desinstalar. |

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/platform/default_terminal.rs`](default_terminal.rs.md), [`src-tauri/src/platform/explorer_menus.rs`](explorer_menus.rs.md), [`src-tauri/src/platform/first_run.rs`](first_run.rs.md), [`src-tauri/src/platform/mod.rs`](mod.rs.md), [`src-tauri/src/platform/registry_hive.rs`](registry_hive.rs.md), [`src-tauri/src/platform/script_associations.rs`](script_associations.rs.md), [`src-tauri/src/platform/windows_shell_legacy.rs`](windows_shell_legacy.rs.md), [`src-tauri/src/scripts/runners.rs`](../scripts/runners.rs.md)

**Lo usan:** [`src-tauri/src/platform/default_terminal.rs`](default_terminal.rs.md), [`src-tauri/src/platform/shell_probe/tests.rs`](shell_probe/tests.rs.md)

## Lo que garantizan sus pruebas

11 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Un acceso directo se crea y dice a donde lleva
- La primera vez se enciende todo y al desinstalar no queda nada
- Con los menus apagados no se enciende nada
- Una version nueva no vuelve a encender lo que se apago
- Los menus de una version anterior reciben lo que les falta
- Abrir con wterminal en cualquier archivo solo si se enciende
- Al quitar una copia se recuerda lo que necesita la otra
- La terminal predeterminada propia cuenta si esta registrada
- Lo de fabrica llega hasta la ultima fila de la tabla
- La terminal predeterminada se reconoce por sus clsid
- La terminal propia solo cuenta con un clsid valido

## Textos traducidos

Usa 1 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`integration.searchDescription`

</details>
