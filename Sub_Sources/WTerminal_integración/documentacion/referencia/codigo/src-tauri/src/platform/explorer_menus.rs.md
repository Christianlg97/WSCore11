# `src-tauri/src/platform/explorer_menus.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/explorer_menus.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): «Abrir WTerminal aquí» (también como administrador) en carpetas y discos, «Abrir con WTerminal» en cualquier archivo, `wterminal://` y los nombres de Win+R.

**Lo que dice el propio archivo:**

> Lo que WTerminal registra en Windows y no depende de la extensión:
> «Abrir WTerminal aquí» en las carpetas y los discos (también como administrador),
> «Abrir con WTerminal» en cualquier archivo (apagado de fábrica), el protocolo `wterminal://` y
> sus nombres en Win+R (App Paths: `wterminal` y `terminal`).
>
> Todo en el registro del usuario y con el contrato público de la línea de
> órdenes.

*Rust · 417 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `VERB_ADMIN` | constante | — |
| `Part` | enumeración | Lo que se enciende y se apaga junto. |
| `admin_keys` | función | Las claves de los verbos de administrador (carpeta, su fondo y disco). |
| `Labels` | estructura | Los textos de los menús, en el idioma de la interfaz. |
| `Labels::current` | función | — |
| `Menus` | estructura | Los menús de un ejecutable en un registro. |
| `Menus::of_this_copy` | función | Los de este ejecutable. |
| `Menus::registered` | función | Si una parte está puesta, entera. |
| `Menus::verbs_registered` | función | — |
| `Menus::protocol_registered` | función | — |
| `Menus::app_path_registered` | función | — |
| `Menus::registered_by_this_copy` | función | Si una parte la puso este ejecutable. |
| `Menus::set` | función | Pone o quita una parte. Devuelve si cambió algo. |
| `Menus::refresh` | función | Pone al día lo que escribió esta copia (el idioma) y se queda con lo de las que ya no existen. Devuelve cuántas partes cambiaron. |
| `Menus::present` | función | Si una parte está puesta, aunque sea a medias (otra versión puso menos). |
| `Menus::any_registered` | función | — |
| `Menus::remove` | función | Desinstalación: fuera lo de esta copia y lo de las que ya no existen. Lo de otra que sigue existiendo se queda. |
| `Menus::remove_part` | función | — |

## Relaciones

**Usa:** [`src-tauri/src/app/open_contract.rs`](../app/open_contract.rs.md), [`src-tauri/src/config/i18n.rs`](../config/i18n.rs.md), [`src-tauri/src/platform/registry_hive.rs`](registry_hive.rs.md), [`src-tauri/src/platform/shell_probe/explorer.rs`](shell_probe/explorer.rs.md)

**Lo usan:** [`src-tauri/src/platform/shell_probe/tests.rs`](shell_probe/tests.rs.md), [`src-tauri/src/platform/windows_shell_extras.rs`](windows_shell_extras.rs.md)

## Lo que garantizan sus pruebas

6 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Cada parte se enciende y se apaga sin dejar nada
- Cada orden la entiende el contrato y abre en su carpeta
- Lo de una copia borrada pasa a esta y lo de otra viva se queda
- Lo que el usuario quito a mano no vuelve
- El menu de cualquier archivo va por su cuenta
- Al desinstalar se va lo de esta copia y lo de las que no existen

## Textos traducidos

Usa 3 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`integration.verbAdmin` · `integration.verbHere` · `integration.verbOpen`

</details>
