# `src-tauri/src/platform/desktop_entry.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/platform/desktop_entry.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Linux (17-11): «Abrir con LTerminal» en el gestor de archivos, una entrada de escritorio del usuario con `MimeType=inode/directory` en `~/.local/share/applications` que lanza la AppImage (`APPIMAGE`). IPC `desktop_integration_status/set`. Compila en todas las plataformas para que las pruebas de Windows revisen el texto de la entrada.

**Lo que dice el propio archivo:**

> «Abrir con LTerminal» en el gestor de archivos de Linux (17-11, Romen:
> «poner al día en Linux las funciones de Windows, o sus equivalentes»).
>
> En Windows, Ajustes registra «Abrir con WTerminal» en el menú del
> Explorador (`windows_integration`). En Linux el equivalente es una entrada
> de escritorio del usuario con `MimeType=inode/directory`: Nautilus, Dolphin,
> Thunar o Nemo la ofrecen en «Abrir con» de cada carpeta. Se escribe en
> `~/.local/share/applications`, nunca en el sistema, y se borra al apagarla.
>
> Se compila en todas las plataformas (las pruebas de Windows revisan el
> texto de la entrada), pero solo se ofrece en Linux.

*Rust · 177 líneas*

## Comandos IPC

Lo que la ventana puede pedirle a este archivo con `invoke`, y desde dónde se pide.

| Comando | Parámetros | Lo llama `api.ts` | Desde | Qué hace |
|---|---|---|---|---|
| `desktop_integration_set` | `enabled: bool` | `setDesktopIntegration` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) |  |
| `desktop_integration_status` | `—` | `getDesktopIntegration` | [`src/components/SettingsPanel.svelte`](../../../src/components/SettingsPanel.svelte.md) |  |

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `DesktopIntegrationStatus` | estructura | — |
| `entry_text` | función | El texto de la entrada. La ruta va entre comillas, como pide la especificación de las entradas de escritorio; una ruta con comillas, `$`, `` ` `` o `\` se rechaza en vez de escaparla a medias. |
| `status` | función | — |
| `set_enabled` | función | — |

## Relaciones

**Usa:** [`src-tauri/src/config/identity.rs`](../config/identity.rs.md), [`src-tauri/src/config/paths.rs`](../config/paths.rs.md)

## Lo que garantizan sus pruebas

3 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La entrada abre la carpeta con la appimage
- Un porcentaje de la ruta va doble para no parecer un codigo
- Una ruta que no cabe entre comillas se rechaza
