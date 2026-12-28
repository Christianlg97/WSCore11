# WTerminal · La carpeta al entrar y salir de NSudo

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entornos y shells](../README.md) › [Permisos de administrador y NSudo](README.md)

## 9.4 La carpeta al entrar y salir de NSudo (21-11)

NSudo no hereda la carpeta del proceso que lo lanza: la shell TrustedInstaller
empezaba en la suya y, al volver después a una shell normal, esta heredaba
esa carpeta de sistema. La shell nueva **nunca** heredaba los permisos (se abre
siempre con los de WTerminal), pero sí quedaba en un sitio que no era el del
usuario. Ahora:

- al entrar, WTerminal le pasa a NSudo `-CurrentDirectory:<carpeta>` con la
  carpeta en la que estaba la pestaña (`insert_nsudo_current_directory`);
- la pestaña recuerda la carpeta de antes de elevarse
  (`cwd_before_elevated`) y, al cambiar de NSudo a cualquier shell o REPL,
  vuelve a ella (`cwd_for_switch`);
- una pestaña nueva abierta mientras la activa es NSudo tampoco hereda la
  carpeta elevada (`active_cwd`).

---

[← Al abrir WTerminal](al-abrir-wterminal.md) · [Shells de administrador con gsudo →](shells-de-administrador-con-gsudo.md)
