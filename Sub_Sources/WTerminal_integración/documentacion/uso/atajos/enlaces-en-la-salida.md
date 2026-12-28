# WTerminal · Enlaces en la salida

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Atajos de teclado](README.md)

## 5. Enlaces en la salida

Las direcciones `http://`, `https://` y `file://` que aparecen en la salida, y
los hipervínculos OSC 8 que escriben programas como `ls --hyperlink`, `gcc` o
`gh`, se subrayan al pasar el ratón y el aviso dice «Ctrl+clic para abrir».
Un clic normal sigue siendo un clic de la terminal (foco, selección); solo
**Ctrl+clic** abre el enlace:

- Las páginas web se abren en el navegador predeterminado.
- Un `file://` a una carpeta la abre en el gestor de archivos; a un archivo lo
  muestra seleccionado en su carpeta. Nunca se ejecuta nada, aunque el enlace
  apunte a un `.exe`.
- Antes de abrir, una confirmación enseña la dirección completa y su destino
  (el host en negrita y en punycode si el dominio es internacional). `Intro`
  abre y `Esc` cancela.

En **Ajustes → Terminal** se desactivan los enlaces («Enlaces clicables en la
salida») o solo la confirmación («Pedir confirmación antes de abrir un
enlace»). Las rutas sueltas como `C:\Users\…` no se detectan: el prompt de cmd
y PowerShell es una ruta y quedaría subrayado en cada línea. Un enlace con otro
esquema (`javascript:`, `mailto:`, `ms-settings:`…), con contraseña, con
caracteres invisibles o un `file://` de otro equipo no se abre y se avisa en la
esquina de la terminal.

---

[← Los atajos sin tecla de fábrica](los-atajos-sin-tecla-de-fabrica.md)
