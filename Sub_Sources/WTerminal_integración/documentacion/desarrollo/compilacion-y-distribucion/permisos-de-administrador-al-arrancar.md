# WTerminal · Permisos de administrador al arrancar

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 2. Permisos de administrador al arrancar

En Windows, WTerminal arranca **sin** permisos de administrador y no escribe
por su cuenta la marca de compatibilidad `RUNASADMIN`. Quien los necesite tiene
en Ajustes → Sistema → Permisos de administrador «Reiniciar como
administrador», «Reiniciar sin permisos de administrador» y una sola elección
«Al abrir WTerminal»: sin permisos (de fábrica), «Iniciar siempre como
administrador» (lo pide WTerminal) o la marca de Windows en WTerminal.exe; el
detalle, junto con NSudo y gsudo, está en
[Permisos de administrador y NSudo](../../uso/entornos-y-shells/permisos-de-administrador-y-nsudo/README.md#9-permisos-de-administrador-y-nsudo).

---

[← El menú de `build-tools/`](el-menu-de-build-tools.md) · [WTerminal en el `PATH` →](wterminal-en-el-path.md)
