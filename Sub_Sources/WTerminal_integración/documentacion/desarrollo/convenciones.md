# WTerminal · Convenciones del código

[WTerminal](../../README.md) › [Documentación](../README.md) › [Desarrollo](README.md) › Convenciones del código

> Las reglas con las que está escrito WTerminal y por qué. Casi todas las
> comprueba algún script de `npm run check`: se dice cuál.

## Convenciones del código

### 1. Idioma, comentarios y nombres

- **Comentarios y nombres de test en español**, y explican el *porqué*, no el
  qué. Un comentario que repite lo que hace la línea siguiente sobra.
- **Las decisiones llevan fecha y, si vienen de una petición, sus palabras**:
  `// 13-12, Romen: «que salga WTerminal, no Terminal, no paréntesis»`. Así
  quien lea el código sabe por qué está así y no lo «arregla» sin querer.
- **Los nombres de las pruebas son la regla que comprueban**, como frase:
  `guardar_sin_tocar_nada_no_cambia_ninguna_preferencia`. La
  [referencia del código](../referencia/codigo/README.md) los enseña como la
  lista de «lo que garantizan sus pruebas» de cada archivo.
- **Cada módulo de Rust abre diciendo qué es** (`//!`). Los `//! Port de
  electron/main/<archivo>.js` se refieren al árbol de Electron que se retiró al
  cerrar la migración; sigue en el historial de git.
- **Nombres:** comandos IPC en `snake_case` con su dominio delante
  (`tabs_create`, `explorer_list`, `windows_sudo_status`); en `api.ts`, la misma
  función en `camelCase` (`createTab`). Los ajustes en `camelCase` en
  `settings.json` y `default_settings.toml`, y en `snake_case` en el `struct`
  de Rust (`serde(rename_all = "camelCase")`). Los eventos de Tauri en
  `kebab-case` (`pty-data`, `env-changed`); los de la ventana, `CustomEvent`
  con el prefijo histórico `winslim:` (`winslim:open-panel`).

### 2. Textos e idiomas

- **Ningún texto visible fuera del catálogo.** En Svelte, `app.t('clave',
  'texto en español')` o `translated(…)` con `{marcadores}`; en Rust,
  `t.t("clave", "texto")` / `t.tp(…)`. El español es el respaldo y la clave va
  en los **15** catálogos de `src-tauri/locales/`.
- `npm run check:i18n` (`verify-i18n.mjs`) comprueba: que cada clave usada
  existe; que los 15 catálogos tienen las mismas claves; que los `{marcadores}`
  se conservan; que nada se quedó copiado del español (salvo lo revisado en
  `scripts/i18n-identical-allowlist.json`) y que lo copiado del inglés no crece;
  y que las respuestas de las órdenes internas (`writeInternal`) no llevan texto
  fuera del catálogo.
- **Lo que llega del backend ya viene traducido** con el idioma activo
  (`i18n::active_language()`), y la ventana lo **vuelve a pedir al cambiar de
  idioma**: si no, se queda en el de cuando se abrió (pasó con el almacenamiento
  de Ajustes, 13-12). Si el backend cachea algo con textos, se rehacen los
  textos al servirlo (`toolchain_store.rs` › `with_current_texts`). Un texto que
  el backend da en español y la ventana traduce por id (grupos de entornos,
  temas) pasa por su función (`environmentGroupLabel`,
  `translateThemeDescription`), nunca se pinta tal cual.
- **El barrido de idiomas lo comprueba de verdad**: el E2E `language-sweep`
  (suite `nuevas`) pone los 15 idiomas, recorre cada pestaña de Ajustes y la
  ventana, y falla si a la vista queda un texto del catálogo español con otra
  traducción, una palabra en «-ción» fuera del español, una clave o un
  `{marcador}` sin rellenar. Cada hallazgo dice en qué elemento está.
- **No se traducen** los nombres propios, las rutas, las órdenes y su salida
  (traducir una orden la rompería). La sintaxis de las órdenes de la ayuda va en
  español o en inglés, que es lo que entienden sus argumentos.

### 3. Ajustes: todo configurable

- **Todo aspecto de la interfaz y de la terminal es configurable** salvo que se
  rompa algo; los temas, al 100 %.
- **Cada ajuste nace en `default_settings.toml`, con un comentario encima** que
  explica qué hace, su valor de fábrica y por qué. Ese comentario es también lo
  que la guía para las IA le cuenta de ese ajuste.
- **El backend valida siempre** (`preferences.rs` › `sanitize_preferences`):
  tipo, rango, lista cerrada (`one_of`). Lo que llega de la ventana o de un
  `settings.json` viejo o tocado a mano nunca se usa sin pasar por ahí.
- **Se guarda solo lo cambiado**, en cola, y de forma atómica (temporal, copia,
  renombrado): ver el [flujo de guardar un ajuste](../flujos/guardar-un-ajuste.md).
- Cada ajuste está en un grupo de `src/lib/settings-reset.ts` (para
  restablecer por partes) y en la tabla de [todos los ajustes](../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md).

### 4. La frontera entre la ventana y Rust

- **El frontend no llama a `invoke` directamente**: todo pasa por `api.ts` y
  su `invokeLogged`, que mide cada llamada y la registra (`ipc.<comando>`).
- **Cada `invoke` tiene su comando registrado** en `lib.rs`
  (`generate_handler!`): lo comprueba `verify-test-surface.mjs`.
- **La ventana nunca manda algo que el backend no le haya dado antes**: una
  ruta que el panel no enseñó (`visible_item`), una acción de instalación que
  no estaba en la lista autorizada, una URL que no pasó por la comprobación de
  enlaces. El backend vuelve a validarlo todo.
- **Lo que cambia el equipo se hace a la vista**, escrito en una pestaña como si
  lo tecleara el usuario, con su salida y su código real. Nada se ejecuta en
  silencio.
- **Administrador, siempre con el permiso de Windows** (UAC, gsudo o el sudo de
  Windows en línea); nunca a escondidas.

### 5. Rust

- `cargo fmt` y `cargo clippy -- -D warnings` sin avisos (`npm run check`).
- **Tablas de datos alineadas** con `#[rustfmt::skip]`: son datos y se leen
  mejor en columnas.
- **Lo lento, fuera del hilo de la ventana**: `spawn_blocking` o un hilo
  propio; nunca bloquear la interfaz con una sonda, `git` o WinGet.
- **Procesos sin ventanas de consola** (`process::hidden_command`) y con tiempo
  máximo; las sondas, con su ranura y prioridad.
- **El registro con metadatos**: `log_info!("Pestaña creada", json!({...}))`.
  Nunca claves, tokens ni el texto de una pregunta a una IA.
- **Lo de Windows tras `#[cfg(windows)]`**, con su versión vacía para Linux
  (devuelve un error claro o un estado «no disponible»).
- **Sin dependencias de más.** Tres crates sustituyen lo que Node traía de
  serie: `sysinfo`, `reqwest` y `portable-pty`.

### 6. La ventana (Svelte 5 y TypeScript)

- Runas de Svelte 5 (`$state`, `$derived`, `$effect`, `$props`).
- **La lógica pura va a `src/lib`** y se prueba sin ventana en
  `scripts/test-frontend-logic.mjs`; los componentes solo la usan.
- **`data-testid` en todo lo que una prueba E2E tenga que encontrar.**
- **Ningún color fijo en los estilos de los componentes**: todo sale de las
  variables del tema (`app.css`); una prueba lo vigila.
- `svelte-check` sin errores ni avisos.

### 7. Pruebas

- **Cada fallo arreglado deja una prueba o un contrato** que fallaría si
  volviera: una prueba de Rust en el mismo archivo, un caso en
  `test-frontend-logic.mjs`, un escenario E2E, o un contrato en
  `verify-test-surface.mjs` (una marca en el código que tiene que seguir ahí).
- **Las carreras se reproducen a propósito** en E2E (retrasos solo de E2E, como
  `LTERMINAL_E2E_SETTINGS_SAVE_DELAY_MS` o `LTERMINAL_E2E_INTEGRATION_DELAY_MS`), y se repiten (`--repeat`) en un
  binario de release antes de gastar una build entera.
- Ver [pruebas](pruebas/README.md).

### 8. Documentación

- **Toda la documentación está en `documentacion/`**, una página por función,
  y el `README.md` raíz es su índice. Junto a él solo se publican `SECURITY.md`
  y `CONTRIBUTING.md`. Lo que escriben los asistentes de IA para trabajar
  (traspasos, auditorías, borradores) va a `docs-ia/`, que está en `.gitignore`.
- **Los diagramas se escriben a mano**, con los archivos y funciones reales en
  cada nodo, y `npm run check:flows` comprueba que esas funciones siguen
  existiendo.
- **La [referencia del código](../referencia/codigo/README.md) se genera**
  (`npm run docs:reference`) y `npm run check:docs-reference` falla si alguien
  cambia el código y no la regenera.
- `npm run check:docs` comprueba cada enlace y cada ancla de todos los
  Markdown, y `npm run check:links` cada URL externa.
- Al cambiar un comportamiento, se actualiza su página **en el mismo cambio**.

### 9. Archivos, codificación y git

- **UTF-8 y saltos de línea LF** en todo (`.gitattributes`); los `.ps1` con BOM,
  porque Windows PowerShell 5.1 los lee mal sin él (`npm run check:encoding`).
- **Nada de basura en el repositorio**: los informes y builds van a
  `artifacts/` (ignorada), y el [limpiador](limpieza-del-repositorio.md) borra
  los restos con nombres de informe (`build-*.md`, `*-report.md`, `*-audit.md`).
- **Commits firmados** (SSH; `build-tools/configure-git-signing.sh`).
