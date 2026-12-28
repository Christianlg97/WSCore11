# WTerminal · Idioma

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Pruebas](README.md)

## 6. Idioma

### 6.1 Idioma de los scripts

Cuando la Biblioteca escribe un script en la pestaña activa, WTerminal conserva
su intérprete y argumentos originales, pero añade la variable de entorno
`LTERMINAL_LANGUAGE` (`es`, `en`, etc.) al proceso. Así, los scripts propios o
integrados pueden seleccionar sus textos según el idioma elegido en Ajustes;
la aplicación no traduce código arbitrario ni cambia la sintaxis de PowerShell,
CMD, Bash, Python o Node.

### 6.2 Cambiar de idioma con las pestañas abiertas

Al cambiar el idioma desde Ajustes o `:language`, la interfaz se actualiza y el
backend regenera en ese mismo momento los archivos `help-<pestaña>.txt`, sus
secciones y el runner de cada pestaña existente. No hace falta cerrar ni volver
a crear la shell. Si el arranque falla antes de montar xterm, el error se
presenta en la ventana mediante la ruta de recuperación `frontend_reveal`.

---

[← La IA en las pruebas](la-ia-en-las-pruebas.md) · [La integración con Windows →](la-integracion-con-windows.md)
