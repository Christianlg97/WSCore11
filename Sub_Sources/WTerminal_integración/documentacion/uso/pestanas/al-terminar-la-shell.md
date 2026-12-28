# WTerminal · Al terminar la shell

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Pestañas y vista dividida](README.md)

## 6. Al terminar la shell

Al terminar la shell (`exit`, Ctrl+D) **la pestaña se cierra sola**, y con la
última se cierra la aplicación. Las excepciones son las sesiones que acaban con
un código distinto de cero sin haber llegado a arrancar; ahí la pestaña se queda
con el motivo a la vista:

- una shell que muere en los primeros 3 segundos;
- un REPL (Python, Node, Elm…) que muere en los primeros 15 segundos (dentro de
  WSL, en el primer minuto, lo que tarda WSL en rendirse);
- una IA de terminal (`ai:*`), tarde lo que tarde. Casi siempre sale así porque
  le falta la clave o la sesión, y antes de decirlo puede tardar mucho mirando
  actualizaciones o la red (Grok tardó 16 s con el equipo cargado). Con la
  pestaña abierta se ve su mensaje y el aviso para meter la clave
  (`aiKeyOffer`).

---

[← Cambiar de entorno](cambiar-de-entorno.md) · [Desplazarse: vertical y horizontal →](desplazarse-vertical-y-horizontal.md)
