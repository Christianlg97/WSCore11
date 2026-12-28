# WTerminal · Reglas comunes de «Gestionar…»

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Proyectos y GitHub](../README.md) › [Mi GitHub (con GitHub CLI)](README.md)

## 5.3 Reglas comunes de «Gestionar…»

En «Gestionar…» rigen las mismas reglas (`projects/gh_manage.rs`,
`projects/git_local.rs`): argumentos fijos y validados (ramas y etiquetas con
las reglas de git y sin guion delante, temas en minúsculas, web http(s),
adjuntos con ruta absoluta, existentes y sin `#`), lo que se lee de `gh` se
sanea (una URL que no es de github.com no llega al panel) y solo se actúa sobre
repositorios del listado de la cuenta. La carpeta de la copia local la calcula
el backend (`<proyectos>/<propietario>/<nombre>`), nunca el panel. Crear una
release con adjuntos o subirlos tiene 30 minutos de margen; lo demás, 45 s.

---

[← La ficha «Gestionar…»](la-ficha-gestionar.md) · [Seguridad →](seguridad.md)
