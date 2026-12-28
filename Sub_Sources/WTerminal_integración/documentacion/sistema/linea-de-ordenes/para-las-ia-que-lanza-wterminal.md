# WTerminal · Para las IA que lanza WTerminal

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Línea de órdenes](README.md)

## 2. Para las IA que lanza WTerminal

| Argumento | Qué hace | Código |
|---|---|---|
| `--ctl <orden>` | Manda la orden al WTerminal que lanzó a esta IA, escribe la respuesta y sale con el código que devuelve WTerminal (0 si se hizo). Sale con 2 si no hay `WTERMINAL_CTL` y `WTERMINAL_CTL_TOKEN` (no la lanzó WTerminal o `agentControl` está apagado) o si no puede conectar | `app/agent_control.rs` (`run_cli`) |
| `--agent-guide [tema]` | Imprime la guía para agentes y sale sin abrir ventana. Temas: `temas` (los lista), `todo` (por defecto), `principios`, `chat`, `tareas`, `limites`, `control`, `integracion`, `atajos`, `internos`, `paquetes`, `sesion`, `alias`, `biblioteca`, `menus`, `soporte` y `ajustes` | `environments/agent_guide.rs` |

El protocolo de `--ctl` va por una tubería con nombre
(`\\.\pipe\WTerminal.ia.<proceso>.<azar>`; en Linux, un socket Unix con permiso
`0600`), que se abre al lanzar la primera IA y que solo puede abrir el propio
usuario, con la misma protección que
[la tubería de control](../integracion-con-windows/la-tuberia-de-control.md).
WTerminal no abre ningún puerto de red. Es una línea
`WTCTL1 <llave> <pestaña o -> <orden>` (la orden, como mucho 2000 caracteres) y
la respuesta, otra en JSON: `[hecho, "texto"]`. Lo que pide
permiso espera hasta 3 minutos a que el usuario conteste. Detalle en
[«Inteligencia artificial en la terminal»](../../uso/inteligencia-artificial/README.md#inteligencia-artificial-en-la-terminal).

---

[← Para usarlos a mano o desde el sistema](para-usarlos-a-mano-o-desde-el-sistema.md) · [Para el instalador →](para-el-instalador.md)
