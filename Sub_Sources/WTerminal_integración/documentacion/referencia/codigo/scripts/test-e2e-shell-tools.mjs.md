# `scripts/test-e2e-shell-tools.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/test-e2e-shell-tools.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): Prueba sin WSL la elección de distro del E2E de bash: orden de preferencia, reintentos, distros sin las órdenes de ble.sh y fallos de instalación.

**Lo que dice el propio archivo:**

> Comprueba, sin WSL, cómo elige `prepareWslBashWithBlesh` la distro del E2E de
> bash: cada caso es un fallo real (build 22: Ubuntu sin contestar; Fedora 44
> sin `awk`, donde ble.sh se quedaba en bucle).

*JavaScript (Node) · 102 líneas · lo ejecuta `npm run test:e2e-shell-tools`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `run` | función | — |

## Relaciones

**Usa:** [`scripts/prepare-e2e-shell-tools.mjs`](prepare-e2e-shell-tools.mjs.md)
