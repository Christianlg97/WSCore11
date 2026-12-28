# WTerminal · Para usarlos a mano o desde el sistema

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Línea de órdenes](README.md)

## 1. Para usarlos a mano o desde el sistema

| Argumento | Qué hace | Quién lo usa | Código |
|---|---|---|---|
| *(ninguno)* | Abre la ventana con la pestaña y el entorno de fábrica | El usuario | `lib.rs` |
| `--open-path <ruta>` | Lo mismo que `wterminal open --cwd <ruta>`: pestaña en esa carpeta (en la del archivo, si es un archivo), en la ventana abierta si la hay. El archivo nunca se ejecuta | Los menús «Abrir con WTerminal» del Explorador (`%V` en carpetas y fondo, `%1` en archivos) | `app/open_contract.rs` (`parse_cli`) |
| `open`, `run`, `edit`, `ping`, `adopt`, `handoff-launch`, `integration`, `help` | El contrato público para el sistema y otros programas: pestañas con carpeta, shell, orden, nombre y administrador (UAC), en la ventana abierta o en otra; consolas traspasadas; y la integración con el Explorador. Todo en [«Integración con Windows: contrato para el sistema»](../integracion-con-windows/README.md#integración-con-windows-contrato-para-el-sistema) | El Explorador, el sistema (WinSlim), scripts y el perfil `.ps1` de WTerminal | `app/open_contract.rs`, `app/external_open.rs` |
| `--import-profile <archivo>` | Importa un perfil portable al arrancar (saneado, como desde Ajustes) | Los scripts `.ps1`/`.sh` que genera «Exportar perfil» | `app/commands.rs` (`profile_import_argument`) |
| `--install-webview2 [instalador]` | Instala WebView2 sin abrir ventana y sale. Sin ruta, busca un instalador junto al `.exe` o lo descarga | Equipos sin el runtime (ver «WebView2: si falta el runtime») | `platform/webview2.rs` |
| `wterminal://open?cwd=…&shell=…&title=…&window=…` | Abre una pestaña (en la ventana abierta si la hay). Una URL puede venir de una página web: nunca ejecuta nada ni eleva (`command`, `run`, `edit` y `admin` se ignoran) | El protocolo registrado en HKCU (`"wterminal.exe" "%1"`) | `app/open_contract.rs` (`parse_url`) |

---

[Para las IA que lanza WTerminal →](para-las-ia-que-lanza-wterminal.md)
