# WTerminal · Cómo se ve que es administrador

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entornos y shells](../README.md) › [Permisos de administrador y NSudo](README.md)

## 9.7 Cómo se ve que es administrador

Cuando WTerminal se ejecuta como administrador, la barra superior muestra un
escudo pequeño junto al botón de volver a detectar entornos (fuera de los
botones de paneles, que antes desplazaba) y el título de la ventana empieza
por «Administrador:», como en Windows Terminal; el log de arranque lo anota
(`"elevated": true`).

Con toda la app como administrador, **todas** las pestañas lo son y Windows
(UIPI) no deja arrastrar archivos desde el Explorador a una ventana elevada;
por eso la opción viene apagada y gsudo o el sudo «En línea» son la forma de
elevar solo una pestaña. WTerminal solo escribe la marca `RUNASADMIN` de
compatibilidad si se marca su casilla. NSudo se busca en `C:\WSCore\Components\Hooks\NSudo`, en
Program Files, en `C:\Tools\NSudo` y subiendo desde la carpeta de la propia
copia (`platform::windows::nsudo_path`).

---

[← Requisitos que faltan](requisitos-que-faltan.md) · [Pruebas →](pruebas.md)
