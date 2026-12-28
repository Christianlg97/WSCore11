# WTerminal · Seguridad

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Proyectos y GitHub](../README.md) › [Mi GitHub (con GitHub CLI)](README.md)

## 5.4 Seguridad

Seguridad (`projects/gh_cli.rs`): las órdenes son `gh` con argumentos fijos,
sin shell de por medio; los nombres nuevos siguen las reglas de GitHub y no
pueden empezar por guion (`gh` lo tomaría como una opción); solo se cambia,
renombra o borra un repositorio que haya salido del listado de la propia
cuenta en esta sesión. `gh` se busca en el PATH, que se resincroniza con el
del sistema, así que se encuentra nada más instalarlo. Pruebas: unidad del
parseo, la validación y los argumentos (también de cada orden de
«Gestionar…»), git de verdad en una carpeta temporal (commit, estado y ramas)
y el E2E `github-account` con un `gh` simulado que anota cada llamada; las de
«Gestionar…» se comparan argumento a argumento, porque Rust cita a su manera
los argumentos de un `.cmd`.

---

[← Reglas comunes de «Gestionar…»](reglas-comunes-de-gestionar.md)
