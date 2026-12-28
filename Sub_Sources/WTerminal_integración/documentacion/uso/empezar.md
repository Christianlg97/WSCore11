# WTerminal · Empezar en cinco minutos

[WTerminal](../../README.md) › [Documentación](../README.md) › [Guía de uso](README.md)

## Empezar en cinco minutos

Lo esencial para usar WTerminal sin leer el resto. Todo lo que sale aquí se
puede cambiar: en Ajustes, con `:set` o reasignando el atajo.

```mermaid
flowchart TB
    subgraph Ventana["La ventana de WTerminal"]
        direction TB
        Barra["Barra superior: pestañas, «+», selector de entorno<br/>y los paneles: Entorno y dependencias, Proyectos, Biblioteca, Ajustes"]
        subgraph Centro["Zona de trabajo"]
            direction LR
            Explorador["Explorador de archivos<br/>Ctrl+Shift+E"] ~~~ Terminal["Terminal, o rejilla de 1 a 4<br/>:panes 2 · Ctrl+Shift+#92;"] ~~~ Chat["Chat con agentes de IA<br/>Ctrl+Shift+A"]
        end
        Paleta["Paleta de comandos, Ctrl+Shift+P:<br/>todas las acciones, entornos, temas y órdenes internas, con búsqueda"]
        Barra ~~~ Centro ~~~ Paleta
    end
```

| Quiero… | Cómo |
|---|---|
| Otra pestaña | `Ctrl+Shift+T` o el botón «+» |
| Otra shell en esta pestaña (cmd, PowerShell, Git Bash, una distro WSL…) | el selector de entorno, o `:shell list` y `:shell pwsh` |
| Un intérprete (Python, Node, Ruby…) | `:repl python` |
| Ver varias terminales a la vez | `:panes 2` (de 1 a 4) o `Ctrl+Shift+\` |
| Encontrar cualquier acción | la paleta, `Ctrl+Shift+P` |
| Instalar, actualizar o quitar programas y lenguajes | Entorno y dependencias (`:panel deps`) |
| Cambiar tema, letra o idioma | `:theme list`, `:skin list`, `:terminal font-size 14`, `:language list` |
| Agrandar o achicar toda la interfaz | `Ctrl+Alt+=` y `Ctrl+Alt+-`, o `:ui-scale 125` |
| Ver todos los atajos con su tecla | `:keys` (o `:keys tab`, que filtra) |
| Cambiar cualquier ajuste sin ratón | `:set list <texto>` y `:set <ajuste> <valor>` |
| Preguntar a una IA sin salir de la terminal | el chat, `Ctrl+Shift+A` |
| Ayuda dentro de la terminal | `ayuda`, `ayuda internos` o `:help` |
| Solo la terminal, sin barras | `Ctrl+Shift+M` (y otra vez para volver) |

Las órdenes que empiezan por `:` las procesa WTerminal, no la shell, y
contestan en el idioma de la interfaz; todo lo demás va a la shell tal cual
([qué va a la shell y qué no](ordenes-y-alias/que-va-a-la-shell-y-que-no.md#6-qué-va-a-la-shell-y-qué-no)).

---

[Glosario →](glosario.md)
