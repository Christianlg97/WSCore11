# `src-tauri/src/updater/package_updates.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/updater/package_updates.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Aviso de actualizaciones de programas (21-12): pregunta en paralelo, con una consulta de solo lectura y 45 s de tope por origen, a todos los orígenes presentes (WinGet y Microsoft Store en la misma consulta, Chocolatey, Scoop, npm, pip, rustup, cargo-update; el gestor de la distro, AUR con paru o yay, Flatpak y Snap; Homebrew y mas). Cada origen pendiente lleva la acción de «Actualizaciones» que lo actualiza (`check_all`, `summarize`).

**Lo que dice el propio archivo:**

> Detección pasiva de actualizaciones de los programas del equipo, en TODOS
> los orígenes que haya (21-12, Romen: «un popup indicando al usuario cuándo
> instalar, como se hace con winget, para todos los repo o stores, pues solo
> lo tiene winget por ahora» y «Chocolatey, pacman, apt, paru, yay, todo»).
>
> Cada origen es una consulta de solo lectura con su timeout, y todas van en
> paralelo: un origen lento o roto no retrasa a los demás ni a la ventana.
> Nunca instala nada ni pide refrescar índices; algunos gestores (Scoop,
> Chocolatey) consultan su repositorio como parte de la propia consulta.
> Cada origen con algo pendiente lleva la acción del catálogo que lo
> actualiza («Actualizaciones» en Entorno y dependencias): el aviso no
> inventa comandos, ejecuta los mismos que se ven en el panel.

*Rust · 1032 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `SourceUpdates` | estructura | Lo pendiente en un origen. |
| `PackageUpdateStatus` | estructura | — |
| `SourceInfo` | estructura | Un origen de este equipo, para elegir en Ajustes de cuáles avisar. |
| `present_sources` | función | Los orígenes que hay en este equipo (su ejecutable está), con la Microsoft Store detrás de WinGet, que sale de la misma consulta (23-12, Romen: «elegir qué herramientas te ofrecen actualizar y cuáles no, en vez de no mostrar nunca más el popup»). |
| `muted_ids` | función | `packageUpdateMutedSources` y `packageUpdateAllSkip` (listas separadas por comas) como ids. |
| `has_sources` | función | ¿Hay al menos un origen que preguntar? Lo usa el comando para no lanzar hilos en un sistema sin gestores. |
| `check_all` | función | Pregunta a todos los orígenes presentes, en paralelo, menos los que el usuario no quiere que avisen (`muted`): a esos ni se les pregunta. |

## Relaciones

**Usa:** [`src-tauri/src/infrastructure/path_env.rs`](../infrastructure/path_env.rs.md), [`src-tauri/src/infrastructure/process.rs`](../infrastructure/process.rs.md), [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md), [`src-tauri/src/platform/traits.rs`](../platform/traits.rs.md)

**Lo usan:** [`src-tauri/src/packages/actions/updates.rs`](../packages/actions/updates.rs.md)

## Lo que garantizan sus pruebas

10 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- Los origenes silenciados ni se preguntan
- Apt cuenta solo lineas de instalacion simulada
- Winget separa la store y no confunde el pie de tabla
- Pacman paru y yay cuentan las flechas
- Apk zypper y dnf leen su formato
- Chocolatey cuenta las filas y acepta su codigo 2
- Scoop lee su tabla y al dia no hay filas
- Npm pip rustup cargo snap y brew cuentan lo suyo
- El resumen firma los origenes y ofrece actualizar todo
- Cada consulta es de solo lectura
