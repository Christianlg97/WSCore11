# WTerminal · gsudo: encontrarlo y repararlo

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## gsudo: encontrarlo y repararlo

Cómo se decide si gsudo está, y qué hace «Instalar gsudo» cuando WinGet lo da
por instalado sin que estén sus archivos.

```mermaid
flowchart TD
    Buscar["¿Está gsudo?<br/>elevation.rs gsudo_path"] --> Path{"path_env.rs which<br/>¿en el PATH?"}
    Path -- sí --> Listo["gsudo listo: shells de administrador<br/>y reintentos elevados"]
    Path -- no --> Conocido["path_env.rs known_install_location<br/>→ elevation.rs gsudo_known_location"]
    Conocido --> Candidatos["gsudo_candidates: la carpeta propia, Program Files\gsudo\Current,<br/>WinGet\Links, scoop\shims y chocolatey\bin"]
    Candidatos --> Hay{"¿alguno tiene gsudo.exe?"}
    Hay -- sí --> Listo
    Hay -- no --> Version["gsudo_in_version_folder:<br/>la versión más alta, si falta la unión Current"]
    Version -- encontrado --> Listo
    Version -- nada --> Ofrecer["Entorno y dependencias ofrece «Instalar gsudo»"]
    Ofrecer --> Instalar["winget install gerardog.gsudo<br/>y después actions.rs GSUDO_REPAIR"]
    Instalar --> Fantasma{"¿WinGet dice «ya instalado»<br/>pero no hay gsudo.exe?"}
    Fantasma -- no --> Listo
    Fantasma -- sí --> Reparar["--force y se rehace la unión Current<br/>a la versión más alta"]
    Reparar --> Listo
```


---

[← Actualizar por origen](actualizar-por-origen.md) · [Integración con Windows: pestañas desde fuera →](integracion-con-windows-pestanas-desde-fuera.md)
