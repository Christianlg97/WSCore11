# `src-tauri/src/platform/windows/webview2.rs`

[Documentación](../../../../../../README.md) › [Referencia del código](../../../../README.md) › `src-tauri/src/platform/windows/webview2.rs`

**Qué es** (del [mapa del código](../../../../../../arquitectura/mapa-del-codigo/README.md)): Preflight de WebView2 antes de la ventana: instalador local, embebido (variante Offline) o descargado de Microsoft, siempre tras comprobar con `WinVerifyTrust` que lo firma Microsoft; diálogo nativo (`TaskDialogIndirect`) si nada funciona; `--install-webview2 [ruta]`. Ver [WebView2: si falta el runtime](../../../../../../uso/instalacion/webview2-si-falta-el-runtime.md#8-webview2-si-falta-el-runtime).

**Lo que dice el propio archivo:**

> Preflight del runtime WebView2 en Windows.
>
> `WebView2Loader.dll` es únicamente el puente nativo; el motor Evergreen se
> instala aparte en Windows. Windows 11 lo trae siempre y Windows 10 lo recibe
> con sus actualizaciones; falta en LTSC, Server o imágenes recortadas. Los
> paquetes ya no llevan el instalador offline de Microsoft (215 MB de los 223
> que pesaba cada uno): si falta, se busca por este orden, antes de que Tauri
> cree la primera ventana:
>
> 1. un instalador junto al ejecutable (equipos sin Internet: lo deja ahí el
>    administrador), o el que lleva dentro una build `-WebView2 Offline`;
> 2. el instalador ligero de Microsoft, descargado, si Ajustes lo permite
>    (`webview2Missing`: preguntar, descargar o nada);
> 3. un aviso nativo (sin WebView2 no hay interfaz web) para descargarlo,
>    elegir un instalador, abrir la página de Microsoft o salir.
>
> Nada se ejecuta sin comprobar antes que su firma Authenticode es válida y de
> Microsoft Corporation.

*Rust · 773 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `DOWNLOAD_URL` | constante | El instalador «Evergreen» ligero de Microsoft (unos 2 MB), que descarga el runtime. Es el mismo enlace que usa el instalador NSIS de Tauri. |
| `DOWNLOAD_PAGE` | constante | — |
| `INSTALL_ARG` | constante | `wterminal --install-webview2 [ruta]`: instala sin ventana y sale. |
| `MissingPolicy` | enumeración | Qué hacer si falta el runtime (`webview2Missing` en Ajustes). |
| `MissingPolicy::from_preference` | función | — |
| `Readiness` | enumeración | Cómo quedó WebView2 tras el preflight. |
| `ensure_runtime` | función | Comprueba WebView2 antes de que Tauri cree la primera ventana y, si falta, lo consigue según `webview2Missing`. |
| `install_command` | función | `wterminal --install-webview2 [ruta]`: sin ventana. Con ruta, ese instalador; sin ella, el de junto al ejecutable o el de Microsoft. Devuelve el código de salida: 0 instalado (o ya estaba), 1 falló, 2 firma rechazada. |
| `install_argument` | función | `None` si no se pidió `--install-webview2`; si se pidió, la ruta que lo sigue, si la hay. |
| `is_microsoft` | función | La regla, aparte de Windows para poder probarla: el firmante es Microsoft Corporation y su certificado lo emitió una CA de Microsoft. |
| `require_microsoft` | función | — |
| `verified_signer` | función | `WinVerifyTrust` sin revocación: el instalador junto al ejecutable es justo para equipos sin red, donde consultar la revocación fallaría. La cadena sí tiene que llegar a una raíz de confianza del equipo. |
| `buttons` | función | Los botones de cada caso. Con «nada» en Ajustes no se ofrece descargar. |
| `ask` | función | — |
| `choose_installer` | función | — |
| `open_page` | función | — |

## Ajustes que lee

Cada uno está explicado, con su valor de fábrica, en [todos los ajustes](../../../../../../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

`webview2Missing`

## Relaciones

**Usa:** [`src-tauri/src/config/i18n.rs`](../../config/i18n.rs.md), [`src-tauri/src/config/preferences.rs`](../../config/preferences.rs.md), [`src-tauri/src/config/single_file.rs`](../../config/single_file.rs.md)

## Lo que garantizan sus pruebas

8 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Los nombres del instalador son portables y explicitos
- Las claves cubren hklm hkcu y las dos vistas
- La preferencia elige que hacer y por defecto pregunta
- Con nada en ajustes el aviso no ofrece descargar
- Solo vale un firmante de microsoft con ca de microsoft
- La firma de un ejecutable de microsoft se acepta
- Un ejecutable sin firmar se rechaza
- La orden lee la ruta que sigue al argumento

## Textos traducidos

Usa 6 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`webview2.choose` · `webview2.content` · `webview2.failed` · `webview2.filter` · `webview2.instruction` · `webview2.title`

</details>
