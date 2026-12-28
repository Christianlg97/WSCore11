# WTerminal · Pruebas

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › Pruebas

> Tests de Rust, comprobaciones previas, E2E, auditoría de release e idioma.

## Pruebas


Qué se prueba, con qué y qué no demuestra cada prueba. Las órdenes y los
scripts concretos están en [Mapa de scripts y pruebas](../../arquitectura/mapa-del-codigo/mapa-de-scripts-y-pruebas.md#mapa-de-scripts-y-pruebas).

## Contenido

| Página | De qué trata |
|---|---|
| [Los tests de Rust](los-tests-de-rust.md) | Los tests viven junto al módulo que prueban, en su `mod tests`. |
| [Lo que tiene que pasar antes de compilar](lo-que-tiene-que-pasar-antes-de-compilar.md) | Pasa la verificación de versión, recursos, arquitectura, scripts de build, enlaces locales de documentación, traducciones, contratos cruzados, lógica… |
| [Auditoría de release y comportamiento observable](auditoria-de-release-y-comportamiento-observable.md) | Una build correcta no basta: |
| [La batería ampliada de las builds](la-bateria-ampliada-de-las-builds.md) | La build Linux ejecuta por defecto la batería ampliada. |
| [La IA en las pruebas](la-ia-en-las-pruebas.md) | No se mandan mensajes a IA reales. |
| [Idioma](idioma.md) | Cuando la Biblioteca escribe un script en la pestaña activa, WTerminal conserva su intérprete y argumentos originales, pero añade la variable de entorno… |
| [La integración con Windows](la-integracion-con-windows.md) | Los menús, «Abrir con», el doble clic, la terminal predeterminada y el instalador, probados en el registro, en el Explorador de verdad y con la aplicación entera. |
| [La suite GitHub](la-suite-github.md) | Las comprobaciones de GitHub, ensayadas en el PC antes del commit. |
