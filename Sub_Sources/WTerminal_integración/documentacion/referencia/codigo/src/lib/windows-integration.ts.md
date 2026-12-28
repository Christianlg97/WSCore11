# `src/lib/windows-integration.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/windows-integration.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Integración con Windows en Ajustes (11-12): el elemento de cada asociación (`associationItem`), quién abre ahora esa extensión (`associationOpener`), qué no se puede cambiar (`associationLocked`), los grupos con su casilla y el buscador (`groupAssociations`), el nombre de la terminal predeterminada (`defaultTerminalLabel`), las líneas de `scriptRunCommands` que valen (`parseRunCommands`, las mismas reglas que Rust) y la vista previa de la orden de «Abrir con WTerminal». Probado en `scripts/test-frontend-logic.mjs`.

**Lo que dice el propio archivo:**

> Integración con Windows en Ajustes: las extensiones de la terminal, la
> terminal predeterminada y las órdenes de «Ejecutar» y «Abrir con WTerminal».
> Lógica pura, probada en `scripts/test-frontend-logic.mjs`; lo que toca el
> registro está en `platform/script_associations.rs`.

*TypeScript · 157 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `AssociationVerb` | tipo | — |
| `ASSOCIATION_VERBS` | constante | — |
| `associationItem` | función | El elemento de `windows_integration_item_set` / `wterminal integration set`. |
| `associationGroupItem` | función | Lo mismo para todas las extensiones de un grupo a la vez. |
| `associationChecked` | función | — |
| `associationLocked` | función | El doble clic de `.bat` y `.cmd` es el de la terminal predeterminada: sin Windows 11 22H2 no se puede cambiar. |
| `GroupState` | tipo | — |
| `AssociationGroup` | interfaz | — |
| `groupAssociations` | función | Las extensiones por grupos, en el orden de la tabla. Con `query`, solo las que tienen cada palabra en la extensión, en el lenguaje o en el grupo. |
| `associationGroupLabel` | función | — |
| `associationOpener` | función | Quién la abre ahora con doble clic: su nombre, o clave y texto de fábrica. |
| `defaultTerminalLabel` | función | Clave y texto de fábrica de la terminal predeterminada que hay ahora. |
| `RunCommand` | interfaz | — |
| `parseRunCommands` | función | `scriptRunCommands`: las líneas `ext=orden {file}` que valen y las que se ignorarán, con las mismas reglas que `open_contract::parse_run_overrides`. |
| `templatePreview` | función | Cómo quedará una plantilla con `{file}` (la ruta va citada; sin `{file}`, al final), con las comillas de PowerShell, para enseñarla en Ajustes. |

## Relaciones

**Usa:** [`src/lib/types.ts`](types.ts.md)

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/TerminalPane.svelte`](../components/TerminalPane.svelte.md), [`src/components/WindowsIntegrationSettings.svelte`](../components/WindowsIntegrationSettings.svelte.md)
