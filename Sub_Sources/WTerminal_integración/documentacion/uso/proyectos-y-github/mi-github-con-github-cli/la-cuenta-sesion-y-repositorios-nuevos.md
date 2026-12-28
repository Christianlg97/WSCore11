# WTerminal · La cuenta, sesión y repositorios nuevos

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Proyectos y GitHub](../README.md) › [Mi GitHub (con GitHub CLI)](README.md)

## 5.1 La cuenta, sesión y repositorios nuevos

- **Sin `gh`**, ofrece instalarlo (Entorno y dependencias → GitHub CLI).
- **Iniciar sesión** escribe `gh auth login --hostname github.com
  --git-protocol https --web` en una pestaña nueva y visible: `gh` abre el
  navegador con un código y sus preguntas (`Y/n`) se responden en esa pestaña.
  Una pestaña nueva da la shell por lista en cuanto ve, tras el banner, una
  línea de prompt aunque lleve una orden detrás (`terminalStartupReady`): sin
  eso, un programa que pregunta nada más arrancar dejaba las teclas retenidas
  hasta el seguro de 35 s. **Comprobar de nuevo** lee la sesión
  (`gh api user`); con ella, WTerminal ejecuta una vez `gh auth setup-git` para
  que git use esas credenciales al clonar o actualizar repositorios privados.
- Con sesión se ven la cuenta y sus repositorios (`gh repo list --json …`),
  con las acciones de siempre (clonar, actualizar, `cd`, release, anclar) y,
  en «⋯», **hacer público/privado**, **archivar/desarchivar**, **renombrar** y
  **borrar**. Borrar exige escribir el nombre completo (`propietario/nombre`);
  si falta el permiso `delete_repo`, ofrece **Dar permiso para borrar**
  (`gh auth refresh --scopes delete_repo`, en la terminal).
- **Nuevo repositorio**: nombre, descripción, privado o público, README
  inicial y, si se quiere, clonarlo en la carpeta de proyectos.
- **Cerrar sesión** (`gh auth logout`) también va a la terminal, porque `gh`
  pide confirmación.

---

[La ficha «Gestionar…» →](la-ficha-gestionar.md)
