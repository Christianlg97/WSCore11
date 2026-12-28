# WTerminal · Glosario

[WTerminal](../../README.md) › [Documentación](../README.md) › [Guía de uso](README.md)

## Glosario

| Término | Qué es |
|---|---|
| Entorno | Lo que se puede abrir en una pestaña: una shell (cmd, PowerShell, Git Bash), una distro de WSL, un contenedor Docker, un dispositivo Android, un REPL o una IA de la terminal. El selector los agrupa. |
| Rejilla o vista dividida | De 1 a 4 terminales visibles a la vez (`:panes`), sin cerrar las pestañas que no se ven. |
| Orden interna | Una línea que empieza por `:` (`:theme`, `:set`, `:keys`…). La procesa WTerminal y no llega a la shell. |
| Alias compartidos | Los mismos nombres en todas las shells (`install`, `ll`, `clear`, `sysinfo`…): cambia solo la orden real que ejecutan. |
| Carpeta propia (`toolchainStoreDir`) | Donde WTerminal instala lenguajes y herramientas, con las variables que necesitan (`PYTHONUSERBASE`, `GOPATH`, `CARGO_HOME`…). |
| Acción | Cada botón de Entorno y dependencias (instalar, actualizar, desinstalar, reparar). Se ejecuta a la vista, en una pestaña, con su código de salida real. |
| LTools | El catálogo de acciones rápidas de la Biblioteca: SSH, red, servicios, Docker, Kubernetes, ADB. |
| Perfil portable | Un archivo con todos tus ajustes, temas y atajos, para llevar tu WTerminal a otro equipo. |
| Marcas de orden | Las marcas OSC 133 que deja cada shell: dónde empieza y acaba cada orden y su salida. Permiten saltar entre órdenes y copiar la última salida. |
| Modo terminal limpia | Solo la terminal, sin barras ni paneles (`Ctrl+Shift+M`). |
| ConPTY | La consola de Windows con la que WTerminal habla con las shells. |
| Traspaso de consolas | Recibir en una pestaña una consola que otro programa ya creó: lo que hace la terminal predeterminada de Windows. |
| Guía de los agentes | Lo que WTerminal les cuenta a las IA sobre cómo usarlo (`wterminal --agent-guide`). |

---

[← Empezar en cinco minutos](empezar.md) · [Instalación →](instalacion/README.md)
