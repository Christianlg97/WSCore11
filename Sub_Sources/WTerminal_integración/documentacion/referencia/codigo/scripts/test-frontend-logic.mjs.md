# `scripts/test-frontend-logic.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/test-frontend-logic.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Idioma, identidad y atajos.

*JavaScript (Node) · 3079 líneas · lo ejecuta `npm run test:frontend-logic`*

## Eventos

- `external-open` (escucha, de Rust)
- `winslim:terminal-output-idle` (emite)

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`actionCommandsAtOnce`, `agentChat`, `agentChatAdvisor`, `agentChatAdvisorSend`, `agentChatAllowBypass`, `agentChatCanEdit`, `agentChatForgetNative`, `agentChatHistory`, `agentChatMaxOpen`, `agentChatRestore`, `aiKeyOffer`, `bannerImage`, `checkPackageUpdatesOnStartup`, `checkProjectUpdatesOnStartup`, `checkUpdatesOnStartup`, `showSystemBanner`, `showTerminalOnlyGuide`, `terminalFontSize`, `terminalLinks`, `terminalLinksConfirm`, `terminalScrollback`

## Relaciones

**Usa:** [`src/lib/agent-chat-history.ts`](../src/lib/agent-chat-history.ts.md), [`src/lib/agent-chat.ts`](../src/lib/agent-chat.ts.md), [`src/lib/banner-image.ts`](../src/lib/banner-image.ts.md), [`src/lib/browser-context-menu.ts`](../src/lib/browser-context-menu.ts.md), [`src/lib/busy-tabs.ts`](../src/lib/busy-tabs.ts.md), [`src/lib/command-history.ts`](../src/lib/command-history.ts.md), [`src/lib/command-marks.ts`](../src/lib/command-marks.ts.md), [`src/lib/command-palette.ts`](../src/lib/command-palette.ts.md), [`src/lib/dependency-check.ts`](../src/lib/dependency-check.ts.md), [`src/lib/first-steps.ts`](../src/lib/first-steps.ts.md), [`src/lib/floating-tip.ts`](../src/lib/floating-tip.ts.md), [`src/lib/full-screen-app.ts`](../src/lib/full-screen-app.ts.md), [`src/lib/input-selection.ts`](../src/lib/input-selection.ts.md), [`src/lib/keyed-serial-queue.ts`](../src/lib/keyed-serial-queue.ts.md), [`src/lib/link-cache.ts`](../src/lib/link-cache.ts.md), [`src/lib/localization.ts`](../src/lib/localization.ts.md), [`src/lib/ltools-selection.ts`](../src/lib/ltools-selection.ts.md), [`src/lib/notices.ts`](../src/lib/notices.ts.md), [`src/lib/profile-parts.ts`](../src/lib/profile-parts.ts.md), [`src/lib/profile-update.ts`](../src/lib/profile-update.ts.md), [`src/lib/script-types.ts`](../src/lib/script-types.ts.md), [`src/lib/server-repls.ts`](../src/lib/server-repls.ts.md), [`src/lib/settings-draft.ts`](../src/lib/settings-draft.ts.md), [`src/lib/settings-fill.ts`](../src/lib/settings-fill.ts.md), [`src/lib/settings-reset.ts`](../src/lib/settings-reset.ts.md), [`src/lib/settings-search.ts`](../src/lib/settings-search.ts.md), [`src/lib/settings-tabs.ts`](../src/lib/settings-tabs.ts.md), [`src/lib/shortcuts.ts`](../src/lib/shortcuts.ts.md), [`src/lib/sixel-conpty.ts`](../src/lib/sixel-conpty.ts.md), [`src/lib/skin-labels.ts`](../src/lib/skin-labels.ts.md), [`src/lib/skin-parts.ts`](../src/lib/skin-parts.ts.md), [`src/lib/skin.ts`](../src/lib/skin.ts.md), [`src/lib/terminal-columns.ts`](../src/lib/terminal-columns.ts.md), [`src/lib/terminal-links.ts`](../src/lib/terminal-links.ts.md), [`src/lib/terminal-menu.ts`](../src/lib/terminal-menu.ts.md), [`src/lib/terminal-prompt.ts`](../src/lib/terminal-prompt.ts.md), [`src/lib/terminal-ready.ts`](../src/lib/terminal-ready.ts.md), [`src/lib/terminal-render.ts`](../src/lib/terminal-render.ts.md), [`src/lib/terminal-scroll.ts`](../src/lib/terminal-scroll.ts.md), [`src/lib/terminalRegistry.ts`](../src/lib/terminalRegistry.ts.md), [`src/lib/theme.ts`](../src/lib/theme.ts.md), [`src/lib/windows-integration.ts`](../src/lib/windows-integration.ts.md)

## Textos traducidos

Usa 1 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`agentChat.inputHint`

</details>
