# WTerminal · Integración con Windows: pestañas desde fuera

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Diagramas de flujo](README.md)

## Integración con Windows: pestañas desde fuera

`wterminal open` (y `run`, `edit`) desde el Explorador, un script o el
sistema. Lo leen `open_contract.rs` (`parse_cli`) y `external_open.rs`
(`dispatch`, `send_to_running`); la ventana abierta lo recibe por la tubería
de `control_pipe.rs` (`request`) y lo aplica con `handle`, `apply_in_window`,
`environment_for` y `command_for`. El contrato completo está en
[«Integración con Windows: contrato para el sistema»](../../sistema/integracion-con-windows/README.md#integración-con-windows-contrato-para-el-sistema).

```mermaid
sequenceDiagram
    autonumber
    participant Sys as Quien llama
    participant CLI as wterminal.exe
    participant EO as dispatch
    participant Win as Ventana abierta
    Sys->>CLI: wterminal open --cwd D --shell pwsh
    CLI->>EO: parse_cli → OpenRequest
    EO->>Win: send_to_running, por la tubería
    alt hay una ventana escuchando
        Win->>Win: handle y apply_in_window
        Win-->>CLI: id de la pestaña, código 0
    else otra se está abriendo
        EO->>EO: take_turn: espera a que se vea
        EO->>Win: dispatch otra vez: entra en una pestaña suya
    else no hay ninguna
        EO->>EO: take_turn y apply_startup_request
    end
    opt con --admin
        EO->>EO: launch_elevated: UAC, código 4 si se cancela
    end
```


---

[← gsudo: encontrarlo y repararlo](gsudo-encontrarlo-y-repararlo.md) · [La guía de los agentes →](la-guia-de-los-agentes.md)
