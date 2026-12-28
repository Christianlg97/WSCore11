# `src/lib/notices.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/notices.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Los avisos que la app saca por su cuenta (`NOTICE_SETTINGS`, 17-11): cada uno con el ajuste que apaga su «No volver a mostrar» y dónde está su única casilla en Ajustes (`section`, `target`), para que Ajustes › Aplicación lleve a ella, y `restoreAllNotices`, que los vuelve a encender todos y olvida lo dejado «para luego» (`DISMISSED_UPDATE_KEY`, `DISMISSED_PACKAGE_UPDATE_KEY`).

**Lo que dice el propio archivo:**

> Los avisos que la app saca por su cuenta (17-11, Romen: «todo aviso
> emergente con su botón de no volver a mostrar, y todos esos botones que
> podrían perderse se pueden recuperar desde Ajustes»).
>
> Cada aviso tiene su ajuste de sí o no, con UNA sola casilla en Ajustes, en
> su sitio (`target`): «No volver a mostrar» la apaga. El apartado «Avisos»
> no repite esas casillas (Romen, 17-11: «ajustes duplicados»): solo lista
> los que están apagados, cada uno con un enlace a su casilla, y los vuelve a
> encender todos a la vez. Lo que un aviso recuerda aparte (la versión o las
> actualizaciones de WinGet que se dejaron para luego) se borra también al
> volver a mostrarlos todos.
>
> No está aquí la petición de permiso de una IA (`agent-control-request`):
> no es un aviso sino una pregunta que la IA espera, y apagarla sería
> conceder o negar sin preguntar.

*TypeScript · 187 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `NoticeKey` | tipo | — |
| `NoticeSetting` | interfaz | — |
| `NOTICE_SETTINGS` | constante | — |
| `DISMISSED_UPDATE_KEY` | constante | Lo que algunos avisos recuerdan en el navegador al pulsar «Ahora no». |
| `DISMISSED_PACKAGE_UPDATE_KEY` | constante | — |
| `DISMISSED_PROJECT_UPDATE_KEY` | constante | — |
| `restoreAllNotices` | función | Todos los avisos encendidos otra vez, y lo que se dejó «para luego» olvidado. Devuelve el cambio de ajustes que hay que guardar. |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`agentChatAdvisor`, `aiKeyOffer`, `checkPackageUpdatesOnStartup`, `checkProjectUpdatesOnStartup`, `checkUpdatesOnStartup`, `checkWslVirtualization`, `commandDoneOtherTab`, `lowPowerSuggest`, `offerGsudo`, `offerPortableProfile`, `offerProfileUpdate`, `offerShellAssist`, `shellAssist`, `showFirstSteps`, `showTerminalOnlyGuide`, `suggestMissingTools`, `suggestRepositoryImport`

## Relaciones

**Usa:** [`src/lib/settings-tabs.ts`](settings-tabs.ts.md)

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/App.svelte`](../App.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md)
