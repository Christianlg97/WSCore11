# WTerminal · Cambiar de entorno conserva la carpeta

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entornos y shells](README.md)

## 5. Cambiar de entorno conserva la carpeta

Cambiar de entorno **conserva la carpeta**: si en cmd estás en `C:\proyecto` y
abres WSL, la sesión empieza en `/mnt/c/proyecto`; en Git Bash, en
`/c/proyecto`. La traducción la hace cada shell a partir del directorio con el
que se lanza su proceso, sin escribir ningún `cd`. No se hereda donde no puede
funcionar: contenedores Docker (montan una carpeta fija en `/workspace`),
dispositivos ADB, y rutas UNC como `\\wsl$\...`, que cmd.exe no admite como
directorio actual.

---

[← Cómo se comprueba cada distro WSL](como-se-comprueba-cada-distro-wsl.md) · [Kotlin →](kotlin.md)
