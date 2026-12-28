# WTerminal · Pruebas

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Integración con Windows](README.md)

## 7. Pruebas

| Qué | Dónde |
|---|---|
| Línea de órdenes, URL, JSON de la tubería, citado, plantillas y alias de entorno | Rust, `app/open_contract.rs` |
| Una tubería de control de verdad: varias peticiones a la vez, una línea enorme y sin nadie escuchando | Rust, `platform/windows/control_pipe.rs` |
| Una pseudoconsola de verdad (cmd) traspasada a una sesión: respuesta a `ESC[c`, prompt, tecleo, señal de tamaño, código de salida y fin | Rust, `terminal/handoff.rs` (`una_consola_de_verdad_se_traspasa_a_una_sesion_de_pestana`) |
| Menús, extensiones, «Abrir con», doble clic y terminal predeterminada en el registro | Rust, `platform/explorer_menus.rs`, `script_associations.rs`, `windows_shell_extras.rs`, `default_terminal.rs` y lo que se deshace de versiones anteriores |
| Lo mismo en el Explorador de verdad, extensión a extensión | `npm run test:windows-shell` ([La integración con Windows](../../desarrollo/pruebas/la-integracion-con-windows.md)) |
| Perfil `.ps1`, preferencias nuevas y lo que va a cada pestaña | Rust, `config/programs.rs`, `config/preferences.rs`, `app/external_open.rs` |
| Lógica de Ajustes y contratos del frontend | `scripts/test-frontend-logic.mjs` |
| Contratos de seguridad, elevación y documentación | `scripts/verify-test-surface.mjs` |
| Extremo a extremo con la app de verdad: `ping`, `open` en la ventana abierta (carpeta, shell, nombre y orden), una URL que no ejecuta, `handoff-launch`, Ajustes y WTerminal como terminal predeterminada: consolas nuevas de cmd y PowerShell con su banner, un programa oculto y una consola sin el ejecutable registrado | E2E `external-open` (suite `focused`, `tests/e2e/smoke.mjs`), con su propia `WTERMINAL_PIPE` |

---

[← Explorador, buscador y asociaciones](explorador-buscador-y-asociaciones.md)
