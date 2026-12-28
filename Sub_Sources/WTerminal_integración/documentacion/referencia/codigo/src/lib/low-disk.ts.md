# `src/lib/low-disk.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/low-disk.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): El aviso de poco disco antes de actualizar todo un origen (23-12): `BULK_UPDATE_IDS` (todas las acciones de actualizar por origen), `LOW_DISK_BYTES` (5 GB) y `confirmLowDisk`, que usan igual Entorno y dependencias y el aviso de actualizaciones de programas.

*TypeScript · 28 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `LOW_DISK_GB` | constante | Por debajo de estos GB, «Actualizar todo» pide confirmación antes de empezar. El de fábrica de `lowDiskWarnGb` (0: nunca). |
| `BULK_UPDATE_IDS` | constante | Las que actualizan de golpe todo un origen (o todos): las que pueden llenar el disco. 23-12 (ESTANDARIZAR): todas las de actualizar por origen, y la misma comprobación en Entorno y dependencias y en el aviso. |
| `confirmLowDisk` | función | «Actualizar todo» llegó a dejar C: con 0,03 GB y programas rotos. Si no se puede medir el disco, no se molesta con un aviso. |

## Relaciones

**Usa:** [`src/lib/api.ts`](api.ts.md)

**Lo usan:** [`src/App.svelte`](../App.svelte.md), [`src/components/DependenciesPanel.svelte`](../components/DependenciesPanel.svelte.md)

## Textos traducidos

Usa 1 claves del catálogo (`src-tauri/locales/*.json`).

<details><summary>Ver las claves</summary>

`deps.lowDiskConfirm`

</details>
