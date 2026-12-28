# `src-tauri/src/system/virtualization.rs`

[Documentación](../../../../../README.md) › [Referencia del código](../../../README.md) › `src-tauri/src/system/virtualization.rs`

**Qué es** (del [mapa del código](../../../../../arquitectura/mapa-del-codigo/README.md)): Sondas de capacidades de virtualización.

**Lo que dice el propio archivo:**

> Si esta máquina puede virtualizar, y qué se lo impide si no.
>
> Módulo nuevo. Hace falta porque WSL2 y Docker Desktop no arrancan sin
> virtualización, y hasta ahora la app los ofrecía igual: el usuario instalaba
> Docker Desktop entero para descubrir después que su Windows no podía
> ejecutarlo. Saberlo antes convierte un fallo desconcertante en un aviso.
>
> Son dos cosas distintas y se distinguen a propósito:
>
> - **El firmware.** VT-x / AMD-V activado en la BIOS. Sin esto no hay nada
>   que hacer desde el sistema operativo: hay que entrar en la BIOS.
> - **La plataforma del sistema.** Hyper-V y sus componentes. Esto sí se
>   activa y se desactiva desde Windows, y es lo que una build recortada trae
>   quitado.
>
> La diferencia importa: proponer un script que activa Hyper-V a alguien que
> tiene la virtualización apagada en la BIOS es mandarle a dar una vuelta para
> nada.

*Rust · 327 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `Virtualization` | estructura | Qué se sabe de la virtualización de esta máquina. `None` en cada campo significa "no se ha podido averiguar", que no es lo mismo que "no". |
| `Virtualization::needs_platform_enabled` | función | La máquina no puede virtualizar y el motivo es el sistema, no la BIOS: es el único caso en el que tiene sentido ofrecer activarlo desde aquí. |
| `Virtualization::needs_firmware_enabled` | función | El firmware lo tiene desactivado. No se arregla desde Windows. |
| `Virtualization::is_ready` | función | Se puede virtualizar ahora mismo. |
| `HARDWARE_SUPPORT_PREFIX` | constante | Prefijo de la línea de Device Guard en la salida de la sonda. Va marcada porque PowerShell no escribe nada para una propiedad vacía y las otras dos se leen por orden. |
| `VM_PLATFORM_PREFIX` | constante | Prefijo de la línea de la «Plataforma de máquina virtual» (`Win32_OptionalFeature`, `InstallState` 1 = activada). |
| `parse_probe` | función | Interpreta la salida de la sonda: firmware e hipervisor por orden y la virtualización base de Device Guard por su prefijo (si no está, no se sabe). |
| `WslVirtualizationIssue` | enumeración | Lo que impide que WSL virtualice, visto al abrir una pestaña de WSL (21-12, Romen: «el hipervisor de Windows estaba deshabilitado y no se estaba comprobando, dando fallos durante la virtualización»). |
| `wsl_issue` | función | Decide si avisar. Solo con datos: lo que no se sabe (`None`) no avisa. Una distro WSL1 sin la plataforma activada no necesita nada y no avisa. |
| `detect` | función | Pregunta al sistema y conserva el resultado hasta una recarga explícita. |
| `reset_cache` | función | Invalida la sonda para que la siguiente detección consulte de nuevo el estado real del sistema. Solo se llama desde una recarga explícita; abrir el panel sigue reutilizando la caché. |

## Relaciones

**Usa:** [`src-tauri/src/platform/mod.rs`](../platform/mod.rs.md)

**Lo usan:** [`src-tauri/src/environments/mod.rs`](../environments/mod.rs.md), [`src-tauri/src/environments/wsl.rs`](../environments/wsl.rs.md)

## Lo que garantizan sus pruebas

9 pruebas de Rust en este archivo (`cargo test`). Cada nombre es la regla que comprueba:

- La plataforma de vm se lee por su prefijo
- Se avisa al abrir wsl solo cuando algo impide virtualizar
- La sonda se lee como dos booleanos en orden
- Una propiedad vacia se queda en no se sabe y no en no
- Solo se ofrece activar la plataforma cuando el firmware ya esta
- Con hipervisor en marcha no se manda a nadie a la bios
- Con el hipervisor en marcha no hay nada que ofrecer
- Una vm sin virtualizacion anidada no esta lista aunque haya hipervisor
- No se sabe si hay hipervisor no significa que este listo
