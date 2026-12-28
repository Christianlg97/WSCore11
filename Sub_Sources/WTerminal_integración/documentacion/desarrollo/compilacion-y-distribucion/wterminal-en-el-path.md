# WTerminal · WTerminal en el `PATH`

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 3. WTerminal en el `PATH`

En el primer inicio, WTerminal se añade automáticamente al `PATH` del usuario
para poder invocarse como `wterminal`. En **Ajustes > Sistema** puedes
desactivar o volver a activar esa integración; la elección se conserva entre
inicios. Windows actualiza el `Path` de HKCU y notifica el cambio; las consolas
abiertas deben reiniciarse para recibir el entorno actualizado. Linux crea un
lanzador en `~/.local/bin` y administra un bloque reversible en los perfiles de
Bash, Zsh y Fish. Solo se registra WTerminal; cada tool gestiona las aplicaciones
que instala.

---

[← Permisos de administrador al arrancar](permisos-de-administrador-al-arrancar.md) · [Firma de los commits de Git →](firma-de-los-commits-de-git.md)
