# WTerminal · Dónde empezar al investigar un síntoma

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Mapa del código](README.md)

## Dónde empezar al investigar un síntoma

| Síntoma | Leer en este orden |
|---|---|
| Texto tecleado fuera del prompt | `TerminalPane.svelte` (`onData`, `releaseInput`, reserva) → `api.ts` (`sendInput`) → `commands.rs` (`pty_input`) → `tabs.rs` (`write`) → frames de vídeo. |
| Scroll horizontal que aparece/desaparece | `TerminalPane.svelte` (`fitAndReport`, `updateHorizontalScrollState`, `onHorizontalViewportScroll`) → `terminal-columns.ts` → `app.css` → `tabs.rs::resize` → captura de extremo derecho. |
| Cursor sin parpadeo | `TerminalPane.svelte::startCursorBlinkTimer` → `theme.ts` → CSS de cursor → foco del tab y serie temporal de frames. |
| Catálogo cambia entre pasadas | `DependenciesPanel.refresh/repeatDetection` → `packages/commands.rs::install_refresh/build_list` → `environments/mod.rs::detect_environments` → snapshot y log. |
| Un panel pierde datos | `App.svelte::loadPanel` → estado de petición del panel → IPC específico → backend del dominio. |
| Un ajuste vuelve al valor anterior | `SettingsPanel.svelte::scheduleAutoSave/saveDraft` → revisión del borrador y `loadSerial` → `AppStore::savePreferences` → `settings_save`; comprobar clic real, estado `data-state` y persistencia tras reabrir. |
| Build portable no arranca | `windows/build.ps1` → `create-single-file-portable.mjs --verify` → `config/single_file.rs` (log «ConPTY del portable de un solo archivo listo» o el error de la caché de runtime) → `platform/windows/webview2.rs` → log de arranque y E2E del EXE concreto. |

---

[← Mapa de scripts y pruebas](mapa-de-scripts-y-pruebas.md) · [Mantener este mapa al cambiar código →](mantener-este-mapa-al-cambiar-codigo.md)
