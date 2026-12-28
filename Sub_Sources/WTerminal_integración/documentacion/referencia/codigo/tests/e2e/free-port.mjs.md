# `tests/e2e/free-port.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `tests/e2e/free-port.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Un puerto libre para tauri-driver al que `fetch` acepte conectarse: Node rechaza unos cuantos (1719, 2049, 6000…) aunque estén libres.

*JavaScript (Node) · 41 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `fetchAllowsPort` | función | Si `fetch` acepta hablar con ese puerto. Tiene una lista fija de puertos que rechaza sin intentar conectar («bad port»: 1719, 2049, 6000…), y no se puede consultar: se le pregunta. Que no haya nadie escuchando da igual. |
| `findFreePort` | función | Un puerto libre al que `fetch` se puede conectar. Windows reparte desde el 1024 donde el usuario ha ampliado su intervalo, y ahí están los que rechaza: tauri-driver respondía en el 1719 y la prueba esperaba 45 s para nada. |

## Relaciones

**Lo usan:** [`scripts/test-e2e-free-port.mjs`](../../scripts/test-e2e-free-port.mjs.md), [`tests/e2e/smoke.mjs`](smoke.mjs.md)
