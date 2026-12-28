# WTerminal · El `PSModulePath` de Windows PowerShell 5.1

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entorno y dependencias](../README.md) › [Sugerencias y colores en la línea de órdenes](README.md)

## 5.2 El `PSModulePath` de Windows PowerShell 5.1

Todo Windows PowerShell 5.1 que lanza WTerminal (pestañas y sondas) recibe un
`PSModulePath` depurado (`process::windows_powershell_module_path`): sin las
carpetas de PowerShell 7 y con la de usuario de 5.1
(`Documentos\WindowsPowerShell\Modules`) delante, conservando las rutas
personalizadas. Si WTerminal se abría desde PowerShell 7, heredaba su
`PSModulePath`: la sonda no veía el PSReadLine ya instalado y lo seguía
ofreciendo, y las pestañas de 5.1 cargaban el 2.0 del sistema. Además, si al
pulsar una acción ya no está en la última lista del panel (otra comprobación
la dio por instalada), se busca en el catálogo y se ejecuta igual en vez de
responder «La acción seleccionada ya no existe».

---

[← Qué herramienta carga cada shell](que-herramienta-carga-cada-shell.md) · [Aspecto de las sugerencias →](aspecto-de-las-sugerencias.md)
