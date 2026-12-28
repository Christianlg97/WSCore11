# WTerminal · Cómo se organiza

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entorno y dependencias](README.md)

## 1. Cómo se organiza

Dos niveles: grupos temáticos y, dentro, un subgrupo plegable por herramienta.
De cada herramienta se ve **o** «instalar» (si falta) **o**
actualizar/desinstalar/ver versión (si está), nunca las dos mitades a la vez.
Cada componente separa una descripción concisa de su finalidad de la nota
operativa: la descripción explica para qué sirve; `hint` reserva requisitos,
permisos, reinicios y procedencia. El buscador consulta ambos textos y los tests
rechazan componentes agrupados sin descripción o descripciones que solo hablen
del instalador.

**Lo que se pone se puede quitar.** Cada «Instalar» tiene su «Desinstalar» y
cada «Activar», su «Desactivar»: WSL y cada distribución (`wsl --unregister`,
que borra su disco), Hyper-V, Virtual Machine Platform, Windows Sandbox, los
editores, las herramientas de Go, Elixir y Haskell, GHCup, Composer, el DevKit
de Ruby, PSReadLine, Homebrew… Lo que se quita es solo lo que puso WTerminal:
un programa con el mismo nombre que vino por otra vía no se toca, y la acción
lo dice. El test `auditoria_lo_que_se_pone_se_puede_quitar` recorre el
catálogo de Windows, Linux y macOS y falla si algo se puede poner y no quitar.
La única excepción es «Preparar OTP para Mix», que es parte de Erlang y se va
con él.

**Qué va en cada apartado de shells.** Un criterio, el del selector de
entorno:

| Apartado | Qué entra | Ejemplos |
|---|---|---|
| Shells | Lo que abre una pestaña propia, sola o lanzando otras shells | cmd, PowerShell 7, Nushell, Xonsh, Elvish, bash, zsh, fish; gsudo y NSudo, que abren las shells elevadas |
| Complementos de shell | Lo que no abre nada: se carga dentro de una shell que ya tienes y cambia cómo editas, sugiere o colorea | Clink (cmd), PSReadLine (PowerShell), ble.sh (bash) |
| Sistema y herramientas | Programas que ejecutas dentro de una shell | git, fzf, ripgrep… |

**Actualizaciones** tiene un botón por origen y uno que los encadena todos,
sin git (ver [Actualizar por origen](../../flujos/actualizar-por-origen.md)).

La instalación y la desinstalación se seleccionan componente a componente: la
build no genera ni ejecuta un script masivo de entorno. Los scripts de desarrollo
para preparar el proyecto siguen en `scripts/` y se usan desde el código fuente.

---

[Carga por partes y caché de estados →](carga-por-partes-y-cache-de-estados.md)
