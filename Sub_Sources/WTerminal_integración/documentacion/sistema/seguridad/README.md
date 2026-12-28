# WTerminal · Seguridad

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › Seguridad

> El puente con Rust, la CSP, la red, los enlaces, las claves y los escaneos.

## Seguridad


WTerminal ejecuta lo que escribes en tus shells, así que lo que protege no es
la shell: es que **nada que llegue de fuera** (la salida de un programa, una
página de GitHub, la respuesta de una IA, un archivo arrastrado) pueda hacer
algo por su cuenta, y que tus claves no salgan de donde las pusiste.

## Contenido

| Página | De qué trata |
|---|---|
| [El puente entre la ventana y Rust](el-puente-entre-la-ventana-y-rust.md) | a los comandos que `api.ts` importa explícitamente. |
| [Lo que puede cargar la ventana (CSP)](lo-que-puede-cargar-la-ventana-csp.md) | propio IPC. |
| [Red y descargas](red-y-descargas.md) | de consultar, comprobando cada redirección contra los hosts de GitHub, con tope de tamaño aplicado mientras se escribe. |
| [Enlaces de la salida de la terminal](enlaces-de-la-salida-de-la-terminal.md) | Cualquier programa puede escribir texto o un hipervínculo OSC 8 en la salida, así que nada de eso se abre por sí solo. |
| [Claves, secretos y la IA](claves-secretos-y-la-ia.md) | (`ai-keys.json`); no vuelven al frontend ni van al log. |
| [Escaneos del repositorio](escaneos-del-repositorio.md) | Los workflows de GitHub Actions separan las comprobaciones por superficie: |
| [Riesgos conocidos y lo descartado](riesgos-conocidos-y-lo-descartado.md) | El aviso de vulnerabilidad de `glib` requiere una actualización compatible de la pila GTK3/WebKit/Tauri: |
