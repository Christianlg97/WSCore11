# WTerminal · Al abrir WTerminal

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entornos y shells](../README.md) › [Permisos de administrador y NSudo](README.md)

## 9.3 Al abrir WTerminal

**Al abrir WTerminal** es una sola elección con tres formas, excluyentes entre
sí (elegir una quita la otra):

- **Sin permisos de administrador** (de fábrica).
- **Iniciar siempre como administrador** (`startAsAdmin`; lo pide WTerminal):
  al arrancar sin ser administrador se relanza con UAC
  (`StartElevation::should_relaunch`); con el UAC cancelado, se abre sin
  elevar. No se relanza nunca si ya es el relanzamiento (evita bucles), si ya
  es administrador ni en pruebas automáticas (`LTERMINAL_E2E_TESTING` o
  `LTERMINAL_E2E_DISABLE_ADMIN`). Vale para cualquier copia que use esos
  ajustes. Probado en Windows con una cuenta que eleva sin preguntar: la copia
  relanzada tiene token elevado y la primera se cierra.
- **Marcar WTerminal.exe como «ejecutar como administrador»** (lo hace
  Windows): pone la marca de compatibilidad `RUNASADMIN` en este ejecutable,
  solo para el usuario actual (`HKCU\…\AppCompatFlags\Layers`, conservando las
  demás marcas: `layers_with_run_as_admin`). El Explorador muestra el escudo en
  su icono y Windows pide el UAC antes de abrirlo; si se cancela, no se abre.

Las dos formas de abrirlo como administrador elevan lo mismo (toda la app);
cambia quién pide el UAC y qué pasa si se cancela. Volver a «Sin permisos» las
quita las dos, pero la copia en marcha sigue elevada hasta reiniciarla: para
eso está «Reiniciar sin permisos de administrador».

---

[← En Ajustes](en-ajustes.md) · [La carpeta al entrar y salir de NSudo →](la-carpeta-al-entrar-y-salir-de-nsudo.md)
