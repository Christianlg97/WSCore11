# WTerminal · Clink, PSReadLine y ble.sh: la línea de órdenes

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Tecnologías](README.md)

## 9. Clink, PSReadLine y ble.sh: la línea de órdenes

### 9.1 ¿Qué es?

Editores de línea de cada shell, que dan sugerencias del historial en gris,
colores de sintaxis y mejor completado:
- Clink para cmd;
- PSReadLine para PowerShell;
- ble.sh para bash;
- los plugins de zsh.

### 9.2 ¿Por qué la usamos?

Son las herramientas que la gente ya conoce y usa. WTerminal no reinventa la
línea de órdenes: las integra, las configura desde Ajustes y respeta lo que
cada cual haya configurado.

### 9.3 ¿Para qué sirve en WTerminal?

- `terminal/shell_assist.rs` inyecta Clink con un perfil propio y activa las
  predicciones de PSReadLine si nadie las configuró.
- Carga ble.sh o los plugins de zsh si existen.
- Se instalan desde [Entorno y dependencias](../../uso/entorno-y-dependencias/README.md#panel-de-entorno-y-dependencias).

### 9.4 Alternativas, y por qué esta

Escribir un editor de línea propio dentro de la terminal rompería el contrato
con la shell, porque lo que se teclea dejaría de ser lo que recibe.

### 9.5 Ventajas, futuro y curiosidades

- **La suite `components`** repite las pruebas de eco con Clink y PSReadLine
  encendidos, como los tiene la gente.
- **pyreadline3** hace lo mismo para el REPL de Python 3.12 o anterior, y se
  instala desde Entorno y dependencias.

---

[← Pruebas E2E con WebDriver: comprobar lo que se ve](pruebas-e2e-con-webdriver-comprobar-lo-que-se-ve.md)
