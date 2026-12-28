# WTerminal · Flujo de instaladores, inventario y dependencias

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Flujos de ejecución y diagnóstico](README.md)

## 8. Flujo de instaladores, inventario y dependencias

```text
abrir Dependencias
  → install_list devuelve el catálogo conocido/caché rápidamente
  → install_refresh ejecuta detección completa por entorno
      (PATH, WSL, Docker, ADB y gestores aplicables)
  → envs-updated actualiza el inventario
  → se construye el catálogo de acciones por plataforma y gestor
  → install_run escribe el comando visible en la terminal
  → pausa / resultado / salida de la herramienta
  → nueva detección verifica el estado real
```

Una acción de instalación no es solo una etiqueta: tiene id estable, plataforma,
gestor, comando visible, sonda posterior y estado (`instalado`, `actualizable`,
`faltante`, `no aplicable` o `no verificable`). El backend no debe reutilizar el
nombre del paquete de una distribución en otra solo para que los contadores
coincidan.

Para GitHub CLI (`gh`), el id estable es `pkg-gh`: WinGet usa `GitHub.cli`;
Linux usa `gh` en apt/dnf/zypper y `github-cli` en pacman/apk. Un HTTP 404 de un
mirror de CachyOS/Arch después de que el índice anuncie el paquete apunta a
sincronización o contenido del mirror, no necesariamente a un id incorrecto.
La secuencia de diagnóstico es comparar `pacman -Si github-cli`, el repositorio
que lo anuncia y la URL del mirror con la salida de `pacman`; la acción solo debe
marcar éxito cuando la sonda `gh --version` confirma el binario.

Los instaladores comparten la misma frontera de visibilidad que los paneles:
el usuario ve el comando, puede cancelarlo con Ctrl+C y la terminal conserva el
resultado. Las fuentes externas, DNS, índices, mirrors, permisos y reinicios
son dependencias del sistema y se deben distinguir de un error de catálogo o
de IPC en los diagnósticos.

---

[← Flujo de paneles, ajustes y acciones configurables](flujo-de-paneles-ajustes-y-acciones-configurables.md) · [Errores, rendimiento y correlación →](errores-rendimiento-y-correlacion.md)
