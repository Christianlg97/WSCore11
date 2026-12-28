# WTerminal · Firma de los commits de Git

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 4. Firma de los commits de Git

La firma de commits Git es independiente de la compilación y de la firma
Ed25519 de las releases. No se solicita al buildear. Para activar la firma SSH
automática solo en este checkout, ejecuta
`bash build-tools/build.sh --setup-git-signing`. También puedes elegir la
opción 5 del menú. El asistente usa una clave SSH existente, configura Git
localmente y muestra la clave pública que debes añadir en GitHub como
**Signing key**; nunca sube la clave ni muestra la privada.

---

[← WTerminal en el `PATH`](wterminal-en-el-path.md) · [Los builders directos →](los-builders-directos.md)
