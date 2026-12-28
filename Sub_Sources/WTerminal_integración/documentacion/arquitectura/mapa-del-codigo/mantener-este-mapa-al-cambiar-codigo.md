# WTerminal · Mantener este mapa al cambiar código

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Mapa del código](README.md)

## Mantener este mapa al cambiar código

1. Al mover o crear un archivo fuente, actualizar su entrada en el inventario
   de esta sección (el contrato `check:flows` exige que esté cada archivo). Al cambiar un comando IPC, actualizar la cadena de la
   tabla y el diagrama afectado junto con `api.ts` y `generate_handler!`.
2. Al cambiar geometría, readiness o colas PTY, actualizar el diagrama de
   entrada/salida y explicar qué barrera evita la carrera. Indicar también el
   escenario E2E y la evidencia visual que lo comprueba.
3. Al cambiar empaquetado, actualizar el diagrama de artefactos y qué variante
   se ejecutó. Un vídeo de una build anterior no valida el binario nuevo.
4. Ejecutar `npm run check:docs`, `npm run check:flows` y
   `npm run check:architecture` para comprobar rutas y anclas. Estas
   comprobaciones detectan documentación desactualizada estructuralmente;
   hay que revisar el contenido técnico junto al cambio de código.

---

[← Dónde empezar al investigar un síntoma](donde-empezar-al-investigar-un-sintoma.md) · [Reglas que atraviesan todo el backend →](reglas-que-atraviesan-todo-el-backend.md)
