# WTerminal · Flujo: guardar un ajuste

[WTerminal](../../README.md) › [Documentación](../README.md) › [Flujos](README.md) › Guardar un ajuste

> Qué pasa desde que cambias una casilla de Ajustes hasta que el cambio está en
> disco, aplicado en todas las pestañas y, si toca, ofrecido para tu perfil
> portable.

## Lo que ve el usuario

1. Cambia algo en Ajustes (una casilla, un número, un color, un atajo).
2. El pie de Ajustes pasa a «Guardando automáticamente…» y, un momento después, a «Cambios guardados automáticamente».
3. El cambio se ve ya: el tema, la letra, el banner de las pestañas nuevas…
4. Al cerrar Ajustes, si hay un perfil portable y lo cambiado no está en él,
   aparece el aviso «Guardar en el perfil».

No hay botón «Guardar»: se guarda solo. `:set <ajuste> <valor>` y la paleta
usan el mismo camino desde el paso 4.

## La cadena, paso a paso

| # | Dónde | Qué pasa |
|---|---|---|
| 1 | [`SettingsPanel.svelte`](../referencia/codigo/src/components/SettingsPanel.svelte.md) | El campo cambia `draft` (el borrador del formulario). Se programa el guardado automático: `autoSaveTimer`, **360 ms** después del último cambio, para no guardar en cada tecla de un número. |
| 2 | `SettingsPanel.svelte` › `saveDraft` | Normaliza el borrador (`normalizedDraft`) y comprueba que ningún atajo choque con otro (`shortcutConflict`); si choca, no guarda y lo marca en el campo. |
| 3 | `SettingsPanel.svelte` › `enqueueSave` | Calcula **solo lo cambiado** (`draftChanges`) frente a lo último encolado (`lastQueuedDraft`) o, si no hay nada en cola, frente a lo leído (`draftBase`). Mandar el borrador entero revertía lo que otra vía (`:set`, la paleta) hubiera guardado entretanto. |
| 4 | [`appState.svelte.ts`](../referencia/codigo/src/lib/appState.svelte.ts.md) › `savePreferences(patch)` | Lo pone en la **cola de guardados** (`preferencesSaveQueue`): un guardado no empieza hasta que acaba el anterior, así nunca se pisan. Mezcla `{ ...preferencias actuales, ...patch }`. |
| 5 | [`api.ts`](../referencia/codigo/src/lib/api.ts.md) › `savePreferences` | `invoke('settings_save', { incoming })`, medido y registrado como `ipc.settings_save`. |
| 6 | [`commands.rs`](../referencia/codigo/src-tauri/src/app/commands.rs.md) › `settings_save` | Lo valida entero con [`preferences.rs`](../referencia/codigo/src-tauri/src/config/preferences.rs.md) › `sanitize_preferences`: cada ajuste a su tipo y rango (un número fuera de rango vuelve al límite, un atajo mal formado al de fábrica, un id de tema desconocido al de respaldo). Lo que llega de la ventana nunca se escribe sin pasar por aquí. |
| 7 | [`settings.rs`](../referencia/codigo/src-tauri/src/config/settings.rs.md) › `save_settings` → `save_merged` | Escritura **atómica**: con el candado `SETTINGS_IO`, fusiona el cambio sobre lo que hay en disco, escribe un temporal, renombra el `settings.json` actual a copia de seguridad y el temporal a `settings.json`. Si algo falla, el archivo queda como estaba. |
| 8 | `settings.rs` › `save_settings` | Si cambió algo de la carpeta propia (`toolchainStore…`), refresca las variables de las terminales nuevas (`toolchain_store::refresh_environment`) y el PATH del usuario si su integración está activa (`path_integration::sync_tool_bins`). |
| 9 | `commands.rs` › `settings_save` | Regenera el banner y la ayuda de **todas las pestañas** (`refresh_all_banner_files`, `refresh_all_help_files`): `clear` y `ayuda` ya salen con lo nuevo (idioma, campos del banner…). |
| 10 | `appState.svelte.ts` › `applyPayload` | Recibe lo que de verdad quedó guardado (ya saneado) y lo publica en el estado de la app: Svelte vuelve a pintar todo lo que dependa de esas preferencias (tema con `applyTheme`, tamaño de la interfaz, letra de cada xterm…). Si cambió el modo terminal limpia, antes ajusta el marco de la ventana (`syncWindowDecorations`). |
| 11 | `appState.svelte.ts` | Emite `winslim:banner-settings-changed` para que cada pestaña recomponga el banner si cambió algo suyo. |
| 12 | `SettingsPanel.svelte` | El pie pasa a «Cambios guardados automáticamente» (`data-testid="settings-autosave"`, `data-state="saved"`; los estados son `idle`, `pending`, `saving`, `saved` y `error`). |
| 13 | [`App.svelte`](../referencia/codigo/src/App.svelte.md) › `considerProfileUpdate` | **Al cerrar Ajustes:** `flushPendingSave` manda ya lo que estuviera esperando sus 360 ms; se espera a la cola (`preferencesSettled`); se compara la huella de las preferencias de antes y de después (`fingerprintWhenSettled`, `fingerprintDiff`) y, si hay perfil portable y lo cambiado no está en él, sale el aviso. |

## Diagrama

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuario
    participant SP as SettingsPanel.svelte
    participant AS as appState.svelte.ts
    participant R as commands.rs settings_save
    participant D as settings.json
    participant A as App.svelte
    U->>SP: cambia un ajuste
    SP->>SP: espera 360 ms sin más cambios
    SP->>AS: enqueueSave, solo lo cambiado
    AS->>R: invoke, en preferencesSaveQueue (de uno en uno)
    R->>R: sanitize_preferences
    Note over R: un valor fuera de rango<br/>se recorta, uno<br/>desconocido se descarta
    alt no se puede escribir el archivo
        R-->>AS: Err «No se pudieron guardar las preferencias»
        AS-->>U: aviso de error, y el valor de antes sigue en vigor
    else se escribe
        R->>D: archivo temporal, copia y renombrado
        R->>R: refresh_all_banner_files y refresh_all_help_files
        R-->>AS: lo guardado, ya saneado
        AS->>AS: applyPayload: todo se repinta con lo guardado
    end
    U->>SP: cierra Ajustes
    SP->>AS: flushPendingSave: lo pendiente sale ya a la cola
    A->>AS: preferencesSettled: espera a que acabe la cola
    alt offerProfileUpdate apagado, Ajustes abierto otra vez o ya está en el perfil
        A->>A: no pregunta (el motivo queda en el registro)
    else hay cambios que el perfil no tiene
        A-->>U: «Guardar en el perfil»
    end
```

## Si algo falla

| Síntoma | Por qué | Qué hacer |
|---|---|---|
| El pie dice «No se pudo guardar automáticamente.» | `settings_save` devolvió error (disco lleno, permisos, archivo bloqueado por otro programa) | El mensaje lleva el motivo; `settings.json` sigue como estaba |
| Un valor «vuelve» a otro al guardar | El backend lo saneó: estaba fuera de rango o no era válido | Es intencionado; el rango de cada ajuste está en [todos los ajustes](../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md) |
| Un atajo no se guarda y el campo se marca | Choca con otro atajo o con uno reservado de la shell | Elige otra combinación o quita la del otro |
| El aviso del perfil no sale | No hay perfil portable, o lo cambiado ya está en él | Ver [perfiles portables](../uso/perfiles-y-plugins/README.md) |

## En los registros

`logs\main.log` de la carpeta de datos (ver [datos y registros](../sistema/datos-y-registros/README.md)):

- `ipc.settings_save` con su duración y `ok` o `error`;
- con `LTERMINAL_LOG_LEVEL=debug`: «Guardando preferencias», «Preferencias escritas; regenerando banners y ayuda» y «Preferencias guardadas»;
- `profile.update.check` con el motivo por el que se ofrece o no el aviso del perfil.

## Qué lo prueba

- Rust: `guardar_sin_tocar_nada_no_cambia_ninguna_preferencia`, `el_retraso_de_guardar_ajustes_solo_existe_en_e2e` y las de `sanitize_preferences` en [`preferences.rs`](../referencia/codigo/src-tauri/src/config/preferences.rs.md).
- Lógica del frontend (`scripts/test-frontend-logic.mjs`): «lo tocado mientras carga se pone encima de lo recién leído».
- E2E: `settings-search` (con los guardados retrasados 3 s para que la carrera ocurra siempre), `settings-nav`, `nuevas` (todas las casillas y el ida y vuelta de Ajustes).

## Para profundizar

- [Diagrama: Ajustes, guardado automático y aviso del perfil](../arquitectura/diagramas/ajustes-guardado-automatico-y-aviso-del-perfil.md)
- [Configuración](../uso/configuracion/README.md) y [todos los ajustes](../uso/configuracion/todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md)
- [Flujo de paneles, ajustes y acciones configurables](../arquitectura/flujos-de-ejecucion/flujo-de-paneles-ajustes-y-acciones-configurables.md)
