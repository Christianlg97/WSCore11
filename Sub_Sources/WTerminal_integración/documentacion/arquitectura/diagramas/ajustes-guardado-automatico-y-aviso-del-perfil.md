# WTerminal · Ajustes: guardado automático y aviso del perfil

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Ajustes: guardado automático y aviso del perfil

Para enseñarse, Ajustes solo espera a sus preferencias. Lo que muestra del
sistema (integración con Windows, PATH, plugins y perfiles) se pide a la vez y
se rellena al llegar (`fillWhenReady`, `src/lib/settings-fill.ts`): la primera
consulta de la integración busca en el PATH los programas de todas las
extensiones y puede tardar medio segundo. Mientras tanto, Sistema pone
«Comprobando…». Si el usuario cambia un interruptor antes de que llegue la
respuesta, vale lo del interruptor. La E2E `appearance` lo comprueba con esa
respuesta retrasada 5 s (`LTERMINAL_E2E_INTEGRATION_DELAY_MS`).

El guardado automático y el aviso «Guardar en el perfil» al cerrar Ajustes,
sin carreras entre lo que se está guardando y lo que compara el aviso. Están en
`SettingsPanel.svelte` (`enqueueSave`, `flushPendingSave`, `lastQueuedDraft`),
`App.svelte` (`considerProfileUpdate`, `fingerprintWhenSettled`) y
`appState.svelte.ts` (`preferencesQueuedSoFar`, `preferencesSettled`, la cola
`preferencesSaveQueue`); en Rust lo guarda `settings_save`.

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuario
    participant SP as Ajustes
    participant App as App
    participant AS as appState
    App->>AS: al abrir, la huella
    U->>SP: cambia un ajuste
    SP->>SP: espera 360 ms
    SP->>AS: enqueueSave, solo lo cambiado
    AS->>AS: settings_save, en cola
    U->>App: cierra Ajustes
    App->>SP: flushPendingSave
    SP->>AS: envía ya lo pendiente
    App->>AS: preferencesSettled
    App->>App: huella antes y después
    alt cambios que no están en el perfil
        App-->>U: «Guardar en el perfil»
    end
```

### Ajustes de los programas

La pestaña Programas no guarda en `settings.json`: cada valor va donde lo lee
su programa (`config/programs.rs`, `programs_more.rs` y el catálogo de
`programs_catalog.rs`, con el criterio en
[Programas](../../uso/configuracion/programas-cmd-powershell-y-git.md)).

```mermaid
flowchart TD
  U["ProgramsSettings.svelte: se cambia un valor"] --> S["programs.rs set"]
  S --> V{"valid_value: opción, número en su rango<br/>o texto sin saltos de línea"}
  V -->|"no"| X["se dice por qué; no se guarda nada"]
  V -->|"sí"| D["deshacer.json: el valor anterior"]
  D --> K{"¿dónde lo lee el programa?"}
  K -->|"id en mayúsculas"| E["programs_more.rs user_env_write:<br/>variable de usuario y aviso a Windows"]
  K -->|"su propia orden"| O["git config, npm config,<br/>pip config, gh config"]
  K -->|"un archivo"| F{"text_to_edit: ¿se lee como UTF-8?"}
  F -->|"no"| X
  F -->|"sí"| B["backup_once: una copia antes del primer cambio"]
  B --> W["ini_set, json_set, toml_set o with_block:<br/>solo esa clave"]
  E --> R["only: se relee ese programa"]
  O --> R
  W --> R
```


---

[← Órdenes internas y su idioma](ordenes-internas-y-su-idioma.md) · [«Actualizar todo con winget» →](actualizar-todo-con-winget.md)
