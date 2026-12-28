# WTerminal · Portable de un solo archivo

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Portable de un solo archivo

Solo con `windows\build.ps1 -SingleFile`: las releases no lo traen
([por qué](../../uso/problemas-conocidos/defender-marca-wterminal-como-troyano.md)).

```mermaid
flowchart TD
  B["scripts/create-single-file-portable.mjs"] --> P["wterminal.exe + conpty.dll + OpenConsole.exe +<br/>WebView2 solo en la variante Offline + índice JSON + trailer WTPORT01"]
  P --> V["--verify: lee el índice y compara cada pieza"]
  V --> R{"config/single_file.rs current:<br/>¿trailer WTPORT01 válido?"}
  R -->|"no"| Normal["arranca como un exe normal<br/>(carpeta desempaquetada)"]
  R -->|"sí"| Cache{"¿ya extraído y entero<br/>en runtime_cache_root?"}
  Cache -->|"sí"| Use["se reutiliza"]
  Cache -->|"no o dañado"| M["Payload::materialize"]
  M -->|"no se puede escribir"| Err["error al arrancar, con la carpeta en el registro"]
  M --> Use
  Use --> S["terminal/pty.rs sideloaded_conpty<br/>LoadLibraryExW del conpty.dll extraído"]
  Use --> K["prune_runtime_cache: borra versiones viejas,<br/>conserva la que está en uso"]
```


---

[← Actualizador](actualizador.md) · [Instalador y desinstalador →](instalador-y-desinstalador.md)
