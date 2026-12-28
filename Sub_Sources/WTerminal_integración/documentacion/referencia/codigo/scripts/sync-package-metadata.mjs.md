# `scripts/sync-package-metadata.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/sync-package-metadata.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Sincroniza metadatos entre manifiestos.

*JavaScript (Node) · 188 líneas · lo ejecuta `npm run metadata:sync`, `npm run check:metadata`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `readJson` | función | — |
| `writeText` | función | Escribe solo si cambia algo, y reintenta si otro programa tiene el archivo abierto un instante (indexador, antivirus): en Windows sale como UNKNOWN, EBUSY o EPERM y paraba la build entera (23-12). |
| `writeJson` | función | — |
