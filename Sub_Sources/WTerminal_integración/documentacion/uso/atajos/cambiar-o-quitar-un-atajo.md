# WTerminal · Cambiar o quitar un atajo

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Atajos de teclado](README.md)

## 2. Cambiar o quitar un atajo

Para desasignar un atajo, también uno de fábrica como `Ctrl+Shift+T` o
`Ctrl+Shift+P`, pulsa «×» junto a su campo (o `Retroceso`/`Supr` con el campo
enfocado). El campo vacío se guarda tal cual en `settings.json`
(`"shortcutNewTab": ""`) y sigue vacío tras reiniciar; la acción sigue a mano
por sus otras vías si las tiene (botón, paleta de comandos o comando `:`). La
paleta solo se abre con su atajo: sin él no aparece hasta que se le asigne
otro. En cambio, un valor que no forma un atajo (una tecla sin modificador, un modificador
repetido, una tecla desconocida) o que no es texto vuelve al de fábrica al
cargarse, igual que una clave que falte en un perfil antiguo. Si «Modo
terminal limpia» se queda sin atajo, la guía de ese modo indica `:settings`
como salida en lugar de anunciar un atajo que ya no existe.

Los 37, con su tecla de fábrica (— es que no tiene) y el ajuste que la guarda.
La tabla sale de `src/lib/shortcuts.ts` (`SHORTCUT_DEFINITIONS`) y de
`src-tauri/default_settings.toml`:

| Tecla de fábrica | Acción | Ajuste |
|---|---|---|
| `Ctrl+Shift+P` | Abrir la paleta de comandos | `shortcutCommandPalette` |
| `Ctrl+Shift+F` | Buscar en el historial de la terminal | `shortcutSearchTerminal` |
| `Ctrl+Shift+R` | Buscar en las órdenes escritas | `shortcutSearchHistory` |
| `Ctrl+Shift+↑` | Ir a la orden anterior | `shortcutPreviousCommand` |
| `Ctrl+Shift+↓` | Ir a la orden siguiente | `shortcutNextCommand` |
| `Ctrl+Shift+T` | Nueva pestaña | `shortcutNewTab` |
| `Ctrl+Tab` | Pestaña siguiente | `shortcutNextTab` |
| `Ctrl+Shift+Tab` | Pestaña anterior | `shortcutPreviousTab` |
| `Ctrl+Shift+\` | Dividir terminales | `shortcutCyclePanes` |
| `Ctrl+Shift+E` | Mostrar explorador | `shortcutToggleExplorer` |
| `Ctrl+Shift+M` | Modo terminal limpia | `shortcutToggleTerminalOnly` |
| `Ctrl+Alt+←` | Foco a la izquierda | `shortcutPaneLeft` |
| `Ctrl+Alt+→` | Foco a la derecha | `shortcutPaneRight` |
| `Ctrl+Alt+↑` | Foco arriba | `shortcutPaneUp` |
| `Ctrl+Alt+↓` | Foco abajo | `shortcutPaneDown` |
| `Ctrl+,` | Abrir ajustes | `shortcutOpenSettings` |
| — | Abrir proyectos | `shortcutOpenProjects` |
| — | Abrir biblioteca | `shortcutOpenScripts` |
| — | Abrir entorno y dependencias | `shortcutOpenDependencies` |
| — | Cerrar panel | `shortcutClosePanel` |
| — | Volver a detectar entornos | `shortcutRefreshEnvironments` |
| — | Seguir la ruta de la terminal | `shortcutExplorerFollow` |
| — | Llevar la terminal a esta carpeta | `shortcutExplorerCd` |
| — | Limpiar terminal | `shortcutClearTerminal` |
| — | Abrir en el explorador del sistema | `shortcutOpenSystemExplorer` |
| `Ctrl+Alt+=` | Aumentar el tamaño de la interfaz | `shortcutUiScaleUp` |
| `Ctrl+Alt+-` | Reducir el tamaño de la interfaz | `shortcutUiScaleDown` |
| `Ctrl+Alt+0` | Tamaño de la interfaz al 100 % | `shortcutUiScaleReset` |
| `Ctrl+Shift+W` | Cerrar la pestaña | `shortcutCloseTab` |
| — | Renombrar la pestaña | `shortcutRenameTab` |
| — | Copiar la salida de la última orden | `shortcutCopyLastOutput` |
| — | Guardar la salida en un archivo | `shortcutSaveTerminalOutput` |
| `Ctrl+=` | Agrandar la letra de la terminal | `shortcutTerminalFontUp` |
| `Ctrl+-` | Achicar la letra de la terminal | `shortcutTerminalFontDown` |
| `Ctrl+0` | Letra de la terminal a su tamaño de fábrica | `shortcutTerminalFontReset` |
| `Ctrl+Shift+A` | Mostrar u ocultar el chat de agentes | `shortcutToggleAgentChat` |
| `Ctrl+Shift+1` | Ir a la pestaña 1 (con 2…9 y 0, las siguientes) | `shortcutGoToTab` |

Y los de edición, que son de la terminal y no se reasignan:

| Tecla | Acción |
|---|---|
| `Ctrl+Shift+C` | Copiar la selección |
| `Ctrl+Shift+V` | Pegar |
| `Ctrl+Shift+X` | Cortar la entrada seleccionada |

---

[← Cómo se resuelven](como-se-resuelven.md) · [Moverse entre paneles →](moverse-entre-paneles.md)
