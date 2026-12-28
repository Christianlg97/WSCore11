# WTerminal · Actualizar por origen

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Actualizar por origen

Desde el aviso al arrancar hasta el resumen de «Actualizar todo (todos los
orígenes)». Cada origen se comporta igual: se detecta, avisa, tiene su botón y
se puede quitar del aviso y de la conjunta, por separado. El flujo contado
paso a paso está en
[Flujo: actualizar por origen](../../flujos/actualizar-por-origen.md).

### El aviso al arrancar

`check_all` pregunta a todos a la vez; el que falla o tarda demasiado queda en
el registro y no retrasa a los demás.

```mermaid
flowchart TD
  classDef ui fill:#dbeafe,stroke:#1d4ed8,color:#0b1f4d
  classDef rust fill:#ffedd5,stroke:#c2410c,color:#431407
  classDef cfg fill:#fef9c3,stroke:#a16207,color:#422006
  classDef fin fill:#dcfce7,stroke:#15803d,color:#052e16

  A["App.svelte, al arrancar<br/>en bajo consumo,<br/>2 minutos después"]:::ui --> On{{"¿buscar al arrancar?<br/>checkPackageUpdatesOnStartup"}}:::cfg
  On -- no --> Nada["no se pregunta<br/>a nadie"]:::fin
  On -- sí --> Mira["check_all<br/>solo los gestores que<br/>están en el equipo"]:::rust
  Mira --> Mute{{"¿silenciado?<br/>packageUpdateMutedSources"}}:::cfg
  Mute -- sí --> Fuera["a ese origen ni<br/>se le pregunta"]:::fin
  Mute -- no --> Q["cada origen en su hilo,<br/>todos a la vez"]:::rust
  Q --> Hay{{"¿alguno tiene algo<br/>pendiente?"}}:::rust
  Hay -- no --> Nada2["no sale<br/>ningún aviso"]:::fin
  Hay -- sí --> Rec{{"¿«Más tarde» hace poco,<br/>con los mismos orígenes?<br/>packageUpdateReminderHours"}}:::cfg
  Rec -- no --> Pop["Aviso «Hay actualizaciones<br/>disponibles»"]:::ui
  Rec -- sí --> Nada3["espera a que<br/>pase el plazo"]:::fin
  Pop --> B1["Actualizar todo,<br/>o el botón de<br/>un origen"]:::ui
  Pop --> B3["Elegir de qué avisar…<br/>«No avisar de X»"]:::ui
  Pop --> B4["Más tarde ·<br/>No volver a mostrar"]:::ui
  B3 --> G["se guarda en<br/>packageUpdateMutedSources"]:::cfg
  B1 --> Disco{{"¿queda poco disco?<br/>lowDiskWarnGb"}}:::cfg
  Disco -- "sí, y no confirma" --> Nada4["no se instala nada"]:::fin
  Disco -- "no, o confirma" --> Run["install_run, en una<br/>pestaña a la vista"]:::rust
```

### «Actualizar todo (todos los orígenes)»

Una sola orden visible que encadena los orígenes (`updates.rs`). Se construye al
pulsar, con los ajustes de ese momento. En Windows solo se elevan Chocolatey y
los programas de WinGet que lo piden.

```mermaid
flowchart TD
  classDef rust fill:#ffedd5,stroke:#c2410c,color:#431407
  classDef cfg fill:#fef9c3,stroke:#a16207,color:#422006
  classDef win fill:#dbeafe,stroke:#1d4ed8,color:#0b1f4d
  classDef nix fill:#ede9fe,stroke:#6d28d9,color:#2e1065
  classDef fin fill:#dcfce7,stroke:#15803d,color:#052e16

  I["install_run › action_to_run<br/>orden recién hecha"]:::rust --> S["skipped_sources lee<br/>packageUpdateAllSkip"]:::cfg
  S --> SO{"¿sistema?"}:::rust

  SO -- Windows --> W1["WinGet<br/>reintenta elevado<br/>solo lo que lo pide"]:::win
  W1 --> W2["Microsoft Store<br/>winget --source msstore"]:::win
  W2 --> W3["Chocolatey, elevado<br/>gsudo, sudo en línea<br/>o ventana con UAC"]:::win
  W3 --> W4["Scoop"]:::win
  W4 --> W5["GitHub y webs oficiales<br/>Kotlin, ADB,<br/>Composer, Racket<br/>si cambió la versión"]:::win
  W5 --> L

  SO -- Linux --> X1["Gestor de la distro"]:::nix
  X1 --> X2["AUR · paru o yay"]:::nix
  X2 --> X3["Flatpak"]:::nix
  X3 --> X4["Snap"]:::nix
  X4 --> L

  SO -- macOS --> M1["Homebrew"]:::nix
  M1 --> M2["Mac App Store · mas"]:::nix
  M2 --> L

  L["Los lenguajes<br/>rustup, npm, pipx, .NET,<br/>Composer, cargo, GHCup<br/>y, en Windows, MSYS2"]:::rust
  L --> P["pip, paquete a paquete:<br/>si rompe una dependencia, vuelve a su versión"]:::rust
  P --> R["Resumen por origen"]:::fin
  R -.-> Git["Repositorios clonados<br/>aparte: su propio<br/>botón (git pull)"]
```

Antes de cada parte (y, en los lenguajes, de cada gestor) se decide lo mismo:

| Situación | Qué hace | En el resumen (Windows) |
|---|---|---|
| Quitado en Ajustes › Aplicación | Se salta y lo dice | «quitado en Ajustes, se saltó» |
| No está en el equipo | Se salta | «no está en este equipo, se saltó» |
| Está y termina bien | Se actualiza | «al día» |
| Está y algo falla | Sigue con el siguiente | «no terminó bien», con el motivo en su parte |

En Linux y macOS, el resumen final solo nombra las partes que no terminaron
bien; lo saltado se dice en cada una.

---

[← «Actualizar todo con winget»](actualizar-todo-con-winget.md) · [gsudo: encontrarlo y repararlo →](gsudo-encontrarlo-y-repararlo.md)
