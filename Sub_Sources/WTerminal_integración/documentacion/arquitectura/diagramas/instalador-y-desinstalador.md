# WTerminal · Instalador y desinstalador

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Instalador y desinstalador

Lo que se elige en cada asistente y quién lo hace. El instalador no instala
programas ni cambia ajustes: lo deja escrito y lo aplica WTerminal.

### Al instalar

```mermaid
flowchart TD
  Cat["src-tauri/locales/*.json"] -->|"scripts/installer-strings.mjs"| Str["strings.nsh: los textos en 15 idiomas"]
  Str --> Page
  Page["Página de componentes (hooks.nsh)<br/>integración · ajustes · shells · lenguajes · herramientas · IA"] --> Post["NSIS_HOOK_POSTINSTALL"]
  Silent["/S, /P o /UPDATE: sin página"] --> Factory["queda lo de fábrica"]
  Post --> File["first-run.json junto al ejecutable"]
  Post -->|"terminal predeterminada y<br/>consolas de administrador marcadas"| Admin["integration set default-terminal-admin on"]
  File --> Start["primer arranque de cada usuario<br/>platform/first_run.rs pending"]
  Start --> Set["apply_settings: solo lo que no<br/>quedó como de fábrica"]
  Start --> Path["apply_path: el PATH, antes de la primera pestaña"]
  Start --> Int["apply_integration: menús, wterminal://<br/>y terminal predeterminada"]
  Set --> Pend["save_pending_programs, sin perfil"]
  Pend --> App["App.svelte: profilePending"]
  App -->|"al cerrar los primeros pasos"| Queue["install-queue.svelte.ts:<br/>cada programa en su pestaña, de uno en uno"]
  Queue -->|"acabar o parar"| Clear["profile_pending_clear"]
```

### Al desinstalar

```mermaid
flowchart TD
  Pre["un.WtComponentsPre"] -->|"--wterminal-uninstall-report"| Rep["first_run.rs uninstall_report:<br/>datos, apartados de la carpeta propia y programas, con su tamaño"]
  Rep --> Page["Página «Qué se borra», todo sin marcar"]
  Page --> Hook["NSIS_HOOK_PREUNINSTALL"]
  Hook -->|"por cada programa marcado"| Prog["--wterminal-uninstall-program:<br/>uninstall_program, la acción del catálogo"]
  Prog --> Clean["--wterminal-uninstall-cleanup<br/>PATH, menús, protocolo y terminal predeterminada"]
  Hook -->|"apartados marcados"| Del["--wterminal-delete-store cache,ia,…<br/>store_deletions: qué herramientas salen del entorno"]
  Del --> Clean
  Clean --> Files["se borran los archivos del programa"]
  Files --> Post["NSIS_HOOK_POSTUNINSTALL"]
  Post --> Q{"¿el informe lo da por<br/>borrable y está marcado?"}
  Q -->|"sí, o no tiene nada dentro"| Gone["se borra esa subcarpeta"]
  Q -->|"no"| Stay["se queda"]
```


---

[← Portable de un solo archivo](portable-de-un-solo-archivo.md) · [Build y release →](tema-build-y-release.md)
