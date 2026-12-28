# `src-tauri/src/environments/android.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/environments/android.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Dispositivos y transporte ADB.

**Lo que dice el propio archivo:**

> Integración con ADB (Android Platform Tools):
>   - localiza `adb` aunque el PATH del proceso esté desactualizado (recién
>     instalado con la app abierta) y lo añade al PATH que heredan las
>     pestañas nuevas,
>   - detecta los dispositivos conectados y los ofrece como entornos del
>     selector, igual que se hace con los contenedores/imágenes de Docker:
>     elegir uno abre una shell REAL dentro del dispositivo (`adb shell`).
>
> Port de `electron/main/androidEnv.js`.
>
> La llamada a `adb` lleva plazo: arrancar el servidor de adb puede tardar un
> par de segundos y esta detección corre durante el arranque de la app.

*Rust · 366 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `MAX_ADB_ENVS` | constante | Cuántos dispositivos como máximo se convierten en entornos. Un banco de pruebas con muchos emuladores no debe llenar el desplegable. |
| `find_adb_path` | función | El ejecutable de adb instalado en el sistema, buscando primero en el PATH y cayendo a las rutas conocidas. |
| `ensure_adb_on_path` | función | Si adb existe pero no es visible en el PATH del proceso (caso típico: acaba de instalarse desde la propia terminal y la app arrancó antes), se añade su carpeta. A partir de ahí, cualquier pestaña NUEVA puede usar `adb` desde cualquier ruta sin reiniciar la app. |
| `Device` | estructura | — |
| `parse_devices` | función | Parsea la salida de `adb devices -l`: |
| `device_label` | función | — |
| `AndroidInventory` | estructura | — |
| `detect_android_environments` | función | Entornos ADB disponibles ahora mismo. Si adb no está instalado, o no hay ningún dispositivo conectado, la lista queda vacía y el resto de entornos funciona con normalidad. |

## Relaciones

**Usa:** [`src-tauri/src/environments/mod.rs`](mod.rs.md), [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md)

**Lo usan:** [`src-tauri/src/environments/mod.rs`](mod.rs.md)

## Lo que garantizan sus pruebas

10 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Se ignoran la cabecera y los mensajes del servidor
- El modelo se lee y se deja legible
- Una salida sin dispositivos no da nada
- Solo los estados que aceptan shell quedan disponibles
- Un estado conocido explica que hacer
- Un estado desconocido tambien deja un aviso
- Un dispositivo listo no lleva aviso
- La etiqueta incluye modelo serie y estado
- El dispositivo no recibe los alias de las shells del host
- El comando apunta al dispositivo concreto
