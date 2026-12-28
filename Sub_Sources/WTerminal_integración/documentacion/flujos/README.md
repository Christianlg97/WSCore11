# WTerminal · Flujos

[WTerminal](../../README.md) › [Documentación](../README.md) › Flujos

> Cada acción del usuario, de principio a fin: lo que ve, cada paso por el
> código (componente, `api.ts`, comando IPC, función de Rust, eventos de vuelta),
> lo que puede fallar, qué mirar en los registros y qué pruebas lo cubren.

## Cómo leer un flujo

Todas las páginas tienen las mismas partes:

| Parte | Qué cuenta |
|---|---|
| **Lo que ve el usuario** | La acción contada desde fuera, como la vive quien usa WTerminal. |
| **La cadena, paso a paso** | Cada salto por el código, en orden, con un enlace a la página de [referencia](../referencia/codigo/README.md) de cada archivo. |
| **Diagrama** | La misma cadena en un diagrama de secuencia. |
| **Si algo falla** | Los síntomas posibles, por qué pasan y qué hacer. |
| **En los registros** | Qué líneas deja en `logs\main.log` y cómo verlas. |
| **Qué lo prueba** | Las pruebas de Rust y los escenarios E2E que lo cubren. |
| **Para profundizar** | Las páginas de uso y de arquitectura relacionadas. |

El viaje de una petición casi siempre es el mismo:

```mermaid
flowchart TD
    UI["Componente Svelte<br/>(src/components)"] --> Estado["appState.svelte.ts<br/>(estado, colas por pestaña y de Ajustes)"]
    Estado --> Api["lib/api.ts<br/>invokeLogged: medido y registrado"]
    UI --> Api
    Api -->|"invoke: comando IPC"| Cmd["app/commands.rs, panel_commands.rs…"]
    Cmd --> Valida{"¿datos válidos?<br/>(sanitize_*, listas autorizadas)"}
    Valida -- "no" --> Err["Err(texto traducido)<br/>→ aviso en la interfaz"]
    Valida -- "sí" --> Dominio["El módulo del dominio<br/>terminal, packages, projects, config…"]
    Dominio --> Disco["settings.json, registros,<br/>la shell en su pseudoconsola"]
    Dominio -->|"Ok: el resultado"| Api
    Dominio -->|"eventos: pty-data, env-changed…"| Estado
    Err --> UI
    Estado --> UI
```

Dos reglas que atraviesan todos los flujos:

- **La ventana nunca manda algo que el backend no le haya dado antes.** Ni una
  ruta que el panel no enseñó, ni una orden de instalación que no estaba en la
  lista autorizada: el backend lo vuelve a validar todo.
- **Lo que cambia el equipo se hace a la vista.** Instalar, actualizar, hacer
  push o lanzar un script se escribe en una pestaña como si lo tecleara el
  usuario, con su salida y su código real.

## Los flujos

| Flujo | De qué trata |
|---|---|
| [Abrir una pestaña y escribir una orden](abrir-una-pestana-y-escribir.md) | De «+» al prompt, y de teclear `dir` a ver la salida: PTY, ConPTY, eventos y colas por pestaña. |
| [Cambiar de entorno](cambiar-de-entorno.md) | Pasar una pestaña de cmd a PowerShell o a WSL sin cerrarla, en la misma carpeta. |
| [Una orden interna](orden-interna.md) | `:theme ocean`: por qué no llega a la shell, cómo se decide qué es y cómo contesta en tu idioma. |
| [Guardar un ajuste](guardar-un-ajuste.md) | Del clic en Ajustes a `settings.json`, con la cola de guardados y el aviso del perfil. |
| [Instalar una herramienta](instalar-una-herramienta.md) | «Instalar» en Entorno y dependencias: lista autorizada, requisitos, elevación y a la vista. |
| [«Actualizar todo con winget»](actualizar-todo-con-winget.md) | Qué hace el script paso a paso y cómo decide qué quedó sin actualizar. |
| [Actualizar por origen](actualizar-por-origen.md) | Un botón por origen (WinGet, Store, Chocolatey, GitHub y webs, lenguajes; AUR, Flatpak, Snap, Mac App Store) y uno con todos, sin git. |
| [Ejecutar un script](ejecutar-un-script.md) | De la Biblioteca a la shell correcta, con la lista blanca del escaneo. |
| [Hacer un commit y subirlo](hacer-un-commit.md) | La pestaña Git de «Gestionar…»: estado, `git add`, `git commit` y el push a la vista. |
| [Preguntar en el chat](preguntar-al-chat.md) | Del mensaje a la respuesta: guía oculta, clave, carpeta, tiempo máximo y eventos. |
| [Una IA maneja WTerminal](la-ia-maneja-wterminal.md) | `wterminal --ctl`: llave, servidor local, permiso del usuario y respuesta. |
| [Abrir desde fuera](abrir-desde-fuera.md) | `wterminal open` desde el Explorador o un script: tubería de control o ventana nueva. |
| [Actualizar WTerminal](actualizar-la-aplicacion.md) | Cómo se comprueba la versión nueva (doble firma, SHA-256) y cómo se instala. |

## Para profundizar

- [Arquitectura: visión general](../arquitectura/vision-general.md) y [flujos de ejecución](../arquitectura/flujos-de-ejecucion/README.md), con las carreras que se evitan.
- [Diagramas](../arquitectura/diagramas/README.md): un diagrama por flujo, anclado al código.
- [Referencia del código](../referencia/codigo/README.md): cada archivo con sus funciones, comandos y pruebas.
