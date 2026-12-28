# WTerminal · Carga por partes y caché de estados

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entorno y dependencias](README.md)

## 2. Carga por partes y caché de estados

La navegación es modular y no bloquea la ventana: al abrir el panel se carga
únicamente el catálogo de menús y opciones. Cada herramienta se comprueba al
desplegarla; la sonda cubre su familia de acciones y actualiza instalar,
actualizar, comprobar y desinstalar sin recorrer el resto del sistema. Los
estados confirmados se guardan en `install-actions-cache.json` dentro de los
datos de usuario para que la siguiente sesión pueda pintar el estado conocido
de inmediato. **Repetir detección** invalida esa caché y ejecuta la pasada
completa de verificación.

---

[← Cómo se organiza](como-se-organiza.md) · [Solo caminos que existen de verdad →](solo-caminos-que-existen-de-verdad.md)
