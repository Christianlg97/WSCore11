# WTerminal · Documentación

[WTerminal](../README.md) › Documentación

> Toda la documentación de WTerminal, por temas y con una página por función.

## Cómo está organizada

| Carpeta | Para quién | Qué hay |
|---|---|---|
| [Guía de uso](uso/README.md) | Quien usa WTerminal | Todo lo que se puede hacer, función por función: instalar, pestañas, atajos, paleta, órdenes internas, entornos, Entorno y dependencias, Proyectos y GitHub, Biblioteca, explorador, IA, configuración, perfiles, idiomas y problemas conocidos. |
| [Flujos](flujos/README.md) | Quien quiere entender o arreglar algo | Cada acción de principio a fin: lo que ve el usuario, cada paso por el código, qué puede fallar, qué mirar en los registros y qué pruebas lo cubren. |
| [Sistema e integración](sistema/README.md) | Quien integra WTerminal con Windows u otros programas | La línea de órdenes, la integración con Windows, los datos y registros, y la seguridad. |
| [Desarrollo](desarrollo/README.md) | Quien trabaja en el código | La estructura del repositorio, las convenciones, el entorno, los scripts npm, compilar, probar y publicar. |
| [Arquitectura](arquitectura/README.md) | Quien necesita ver el conjunto | Visión general, tecnologías, diagramas, flujos de ejecución, mapa del código y contrato IPC. |
| [Referencia del código](referencia/codigo/README.md) | Quien busca un archivo o una función | Una página por archivo, generada del código. |
| [Versiones](versiones/README.md) | Quien publica una versión | El contenido explicado del informe de cada versión (funciones, ajustes y pruebas) y cómo se rellena. |
| [Licencia](licencia.md) | Todos | AGPL-3.0-only y la licencia comercial. |

## Por dónde empezar

- **Usar WTerminal:** [Empezar en cinco minutos](uso/empezar.md) y el [glosario](uso/glosario.md).
- **Entender una función por dentro:** su página en [flujos](flujos/README.md), y desde ahí la [referencia](referencia/codigo/README.md) de cada archivo.
- **Cambiar el código:** la [estructura del repositorio](desarrollo/estructura-del-repositorio.md) («dónde tocar para cada cambio»), las [convenciones](desarrollo/convenciones.md) y las [pruebas](desarrollo/pruebas/README.md).
- **Un fallo:** [problemas conocidos](uso/problemas-conocidos/README.md), la [matriz de síntomas](arquitectura/flujos-de-ejecucion/matriz-de-sintomas-y-primera-evidencia.md) y los [registros](sistema/datos-y-registros/README.md).

## Cómo se mantiene

- Los diagramas se escriben a mano y `npm run check:flows` comprueba que cada función que citan sigue existiendo.
- La referencia del código se genera con `npm run docs:reference`; `npm run check:docs-reference` falla si no está al día.
- `npm run check:docs` comprueba cada enlace y cada ancla; `npm run check:diagrams` dibuja cada diagrama Mermaid y falla si alguno tiene un error.
- Al cambiar un comportamiento, se actualiza su página en el mismo cambio.
