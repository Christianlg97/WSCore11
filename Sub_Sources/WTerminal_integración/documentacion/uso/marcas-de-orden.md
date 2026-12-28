# WTerminal · Marcas de orden

[WTerminal](../../README.md) › [Documentación](../README.md) › [Guía de uso](README.md)

## Marcas de orden

### 1. Qué son y qué permiten

cmd, PowerShell y bash (Git Bash y WSL) marcan en su prompt dónde empieza y
acaba cada orden con las secuencias OSC 133. Las marcas no ocupan columnas ni se
ven; con ellas la terminal puede:

- **Saltar entre órdenes** con `Ctrl+Shift+Up` y `Ctrl+Shift+Down`.
- **Señalar las que fallan** con una barra roja en la fila de la orden (con un
  prompt de varias filas, como el de Git Bash, en la del `$`). Al pasar el
  ratón por encima enseña el código de salida y lo que tardó. cmd no da el código
  de salida en su prompt. Solo se reconoce una orden que no existe: su salida
  lleva el mensaje 9009 de `cmd.exe` («… no se reconoce como un comando interno
  o externo»), que `terminal/cmd_failure.rs` lee del propio Windows en su idioma
  (`cmd_not_found_text`). Esa orden cuenta como fallida con 9009, su
  `ERRORLEVEL`: barra roja y, con el modo consejero, el aviso. Los demás fallos
  de cmd no se ven.
- **Copiar la salida de la última orden** desde el menú contextual o la paleta.
- **Avisar al acabar una orden de 10 segundos o más**: enseña lo que tardó y, si
  la ventana no tiene el foco, parpadea en la barra de tareas.

### 2. Cómo se apagan

Se apagan en `Ajustes › Terminal` con «Marcar dónde empieza y acaba cada orden»,
y el cambio vale para las pestañas nuevas. El prompt propio de la persona se
respeta: las marcas lo envuelven sin cambiarlo. En zsh, fish y las demás shells
no se añaden, pero si la shell las emite por su cuenta, la terminal las aprovecha.

### 3. Dónde funcionan

Las órdenes que lanza un botón de un panel (instalar, Git, Biblioteca…) cuentan
igual que las tecleadas: la pestaña recibe la orden de verdad
(`pty-command-written`) y el marco de la acción deja su código real para la
marca de fin. Antes no contaban, y el chat hablaba de la orden tecleada antes.

Las órdenes internas (`:set`, `:theme`…) y los Intro vacíos no cuentan. La app
ejecuta la orden interna por su cuenta y manda uno o dos Intro (o el `ayuda …`
de `:help`) para que la shell dibuje un prompt nuevo. Antes de cada uno avisa al
rastreador (`CommandTracker.appEnter`): la marca D con la que la shell cierra
esa línea no es una orden, y si el Intro de la orden siguiente llega antes que
esos prompts, se guarda para el último. Con una orden en marcha, en una shell
sin marcas o si el prompt no llega en 5 s, el aviso no cuenta. Antes esas marcas
cerraban la línea `:set …` o, con la máquina cargada, la orden siguiente antes
de su salida, con código vacío: tapaban el 9009 de `wtordenquenoexiste`
(builds 92 y 93, intermitentes con Clink).

Por eso la barra roja y el modo consejero (`agentChatAdvisor`) no valen en todas
partes:

| Dónde | Órdenes fallidas |
|---|---|
| PowerShell (Windows PowerShell y pwsh) | Todas, con su código |
| bash: Git Bash, MSYS2, WSL con bash | Todas, con su código |
| cmd | La orden que no existe (9009) y las acciones de los botones, con su código |
| zsh, fish, sh (por ejemplo WSL con zsh, como Kali) | Ninguna, salvo que la shell emita las marcas |
| Dentro de un REPL (Python, Node…) o de una IA de terminal | Ninguna: no hay prompt de shell que marcar |

---

[← Órdenes internas y alias](ordenes-y-alias/README.md) · [Entornos y shells →](entornos-y-shells/README.md)
