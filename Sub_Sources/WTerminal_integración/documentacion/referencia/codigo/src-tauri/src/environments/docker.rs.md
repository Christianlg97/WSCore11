# `src-tauri/src/environments/docker.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/environments/docker.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Contenedores y disponibilidad de Docker.

**Lo que dice el propio archivo:**

> Integración con Docker: arranque automático del daemon si está parado, y
> detección de los entornos Docker REALES de la máquina (imágenes locales y
> contenedores en ejecución) para ofrecerlos en el selector de entorno, en vez
> de una imagen fija predefinida.
>
> Port de `electron/main/dockerEnv.js`.
>
> Todas las llamadas a `docker` llevan plazo: si el daemon está caído, el CLI
> puede quedarse esperando, y esta detección corre durante el arranque de la
> app (no debe bloquearla).

*Rust · 366 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `DEFAULT_TIMEOUT` | constante | Plazo por defecto de cada llamada al CLI de Docker. |
| `MAX_DOCKER_ENVS` | constante | Cuántos entornos Docker como máximo se añaden al selector. Una máquina de desarrollo puede tener decenas de imágenes; volcarlas todas convertiría el desplegable en algo inusable. |
| `is_daemon_ready` | función | El daemon está listo cuando `docker version` puede responder la versión del SERVIDOR (el cliente responde aunque el daemon esté caído, por eso se pide explícitamente `.Server.Version`). |
| `StartResult` | enumeración | — |
| `start_docker_daemon` | función | Arranca Docker en segundo plano. En Windows/macOS es una app de usuario que no requiere elevación, así que se puede lanzar directamente. En Linux el daemon es un servicio del sistema y arrancarlo pide sudo: ahí no se hace nada por detrás (el panel "Entorno y dependencias" ofrece el comando para que el usuario lo ejecute y lo vea). |
| `wait_for_daemon` | función | Espera a que el daemon responda, sondeando cada `interval`. Devuelve `true` si llegó a estar listo dentro del plazo. Docker Desktop tarda típicamente entre 15 y 60 segundos en arrancar del todo. |
| `parse_images` | función | — |
| `RunningContainer` | estructura | — |
| `parse_running_containers` | función | — |
| `DockerInventory` | estructura | — |
| `detect_docker_environments` | función | Construye la lista de entornos Docker disponibles ahora mismo: - un entorno por cada contenedor EN EJECUCIÓN (`docker exec`: entra en el contenedor vivo, conservando su estado), - un entorno por cada imagen local (`docker run --rm`: contenedor nuevo y efímero a partir de esa imagen). |

## Relaciones

**Usa:** [`src-tauri/src/environments/mod.rs`](mod.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md)

**Lo usan:** [`src-tauri/src/app/state.rs`](../app/state.rs.md), [`src-tauri/src/environments/mod.rs`](mod.rs.md)

## Lo que garantizan sus pruebas

8 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Se descartan las imagenes huerfanas
- Una salida vacia no da imagenes
- Se leen nombre e imagen de cada contenedor
- Un contenedor sin imagen sigue siendo valido
- Una linea en blanco se descarta
- Una columna de sobra no se pega al nombre de la imagen
- En linux no se intenta arrancar el daemon por detras
- Sin daemon el inventario queda vacio y no listo
