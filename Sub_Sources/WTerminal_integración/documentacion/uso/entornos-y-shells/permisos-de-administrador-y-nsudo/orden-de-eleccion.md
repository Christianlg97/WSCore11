# WTerminal · Orden de elección

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entornos y shells](../README.md) › [Permisos de administrador y NSudo](README.md)

## 9.1 Orden de elección

Orden de elección (`environments::nsudo_launcher`): si WTerminal ya es
administrador, NSudo directo; si no, gsudo si está instalado; si no, el sudo de
Windows en modo «En línea» (los modos «ventana nueva» y «entrada deshabilitada»
no sirven para una pestaña); si no hay ninguno, las entradas de NSudo salen
**deshabilitadas con una nota que explica qué hacer**, en vez de fallar con
`-1`. Un `runas` normal no sirve de puente: Windows abriría el proceso elevado
en una ventana aparte, fuera de WTerminal; gsudo y el sudo «En línea» lo dejan
en la misma consola.

---

[En Ajustes →](en-ajustes.md)
