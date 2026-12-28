# WTerminal · El inventario de WSL sale incompleto

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Problemas conocidos](README.md)

## 3. El inventario de WSL sale incompleto

La sonda rápida solo identifica la
distro; al abrir Dependencias se enumeran también `/usr/local/bin`, las rutas de
usuario, `~/.cargo/bin`, `~/.local/bin`, npm global, nvm, asdf/mise, Volta, Bun y
Deno. Así los lenguajes instalados con gestores de versiones no vuelven a
aparecer como faltantes. Si la sonda rápida (`SHELL_PROBE`) no responde,
la distro aparece igualmente en el selector como «(sin comprobar)».

Si una distro que ya se inventarió bien en esta sesión falla después (no
responde o su inventario no llega a tiempo), conserva su última detección
buena (`wsl.rs` `apply_last_good`, `previous_inventory`): el catálogo y el
estado de Ajustes siguen mostrando sus acciones y herramientas en vez de
vaciarse hasta el siguiente refresco (en la auditoría, las 79 de Alpine). El
selector sigue avisando «(sin comprobar)» y se reintenta pronto; refrescar no
borra esa última detección.

---

[← El REPL de Python con `pyreadline3` en Windows, y por qué va con el ancho visible](el-repl-de-python-con-pyreadline3-en-windows.md) · [Virtualización en Windows →](virtualizacion-en-windows.md)
