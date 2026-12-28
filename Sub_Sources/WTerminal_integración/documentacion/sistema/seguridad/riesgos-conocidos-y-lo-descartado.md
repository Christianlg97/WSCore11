# WTerminal · Riesgos conocidos y lo descartado

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Seguridad](README.md)

## 7. Riesgos conocidos y lo descartado

### 7.1 `glib`

El aviso de vulnerabilidad de `glib` requiere una actualización compatible de
la pila GTK3/WebKit/Tauri: la versión usada por `webkit2gtk` aún pertenece al
rango afectado y no se ocultará mediante una supresión de auditoría. Mientras
el ecosistema no publique una ruta compatible corregida, CI debe seguir
mostrando ese riesgo. El parser de destinos GitHub ya tiene tests y fuzzing
continuo de ClusterFuzzLite.

### 7.2 APIsec

No se conserva el workflow de ejemplo de APIsec: apuntaba al proyecto de
prueba `VAmPI`, mientras que LTerminal es una aplicación de escritorio y no
expone la API HTTP que ese escáner necesita. Si se incorpora una API real en el
futuro, se podrá añadir un escaneo DAST específico para ese servicio.

---

[← Escaneos del repositorio](escaneos-del-repositorio.md)
