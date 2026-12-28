# WTerminal · Pruebas

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entornos y shells](../README.md) › [Permisos de administrador y NSudo](README.md)

## 9.8 Pruebas

Pruebas: unidad de la elección del lanzador, de los argumentos del
relanzamiento, de la decisión de arranque, del modo del sudo y del citado de
argumentos; el E2E `windows-admin-permissions` (en el recorrido completo y
enfocado con `E2E_WINDOWS_ADMIN_ONLY=1`) compara la sección con el backend,
recorre las tres formas de abrirlo y exige que se excluyan y que volver a «Sin
permisos» quite la preferencia y la marca, que «Reiniciar sin permisos» solo
aparezca siendo administrador, que las entradas de NSudo cuadren con el
lanzador y que el ejecutable acabe sin `RUNASADMIN`, sin pulsar nunca
«Reiniciar» (cerraría la sesión o pediría el UAC); `npm run
e2e:admin` repite el escenario con un token administrativo.

---

[← Cómo se ve que es administrador](como-se-ve-que-es-administrador.md)
