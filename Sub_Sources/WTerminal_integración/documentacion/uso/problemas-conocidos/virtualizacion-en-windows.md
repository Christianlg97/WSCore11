# WTerminal · Virtualización en Windows

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Problemas conocidos](README.md)

## 4. Virtualización en Windows

KVM, libvirt y virt-manager son componentes de
Linux y, cuando procede, se ofrecen dentro de WSL. Windows nativo dispone de
acciones separadas para Hyper-V, Virtual Machine Platform y Windows Sandbox,
además de QEMU, VirtualBox y VMware Workstation Pro. No se presentan como si
fueran KVM nativo: cada opción indica sus requisitos, edición de Windows y
reinicio necesario.
Cuando la activación de una característica devuelve `EnablePending`, Windows
ya ha instalado el paquete pero todavía no publica su ejecutable; el reinicio
del sistema es obligatorio antes de abrir Windows Sandbox. La acción elevada
de WTerminal conserva ese estado, muestra el requisito de reinicio y no vuelve
a ejecutar la instalación como si estuviera ausente.

Antes de pedir Hyper-V, Virtual Machine Platform o Windows Sandbox, la acción
comprueba que el equipo expone virtualización por hardware
(`VIRTUALIZATION_CHECK`). La da por buena si Device Guard ve la
«compatibilidad con la virtualización base» (`Win32_DeviceGuard`,
`AvailableSecurityProperties` con 1), que sigue saliendo con el hipervisor de
Windows ya en marcha. Sin Device Guard, mira la CPU: VT-x/AMD-V, SLAT y firmware.

Si no la hay, la acción no pide nada y explica por qué. Sin virtualización,
Windows deja la característica pendiente, la deshace al arrancar (0x800f0922) y
deshace con ella todo lo demás pendiente. En una VM de VMware sin virtualización
anidada se llevó WSL1 por delante (29-11). `HypervisorPresent` no sirve para
saberlo: en esa VM era `True`, el hipervisor de VMware. Por eso tampoco lo usa ya
la sonda de `system::virtualization`, que añade `hardware_support` (línea
`virtualizacion-base=`). `WTERMINAL_FORCE_VIRTUALIZATION=1` salta la comprobación
si Windows se equivoca.

«Activar WSL» hace lo mismo: con virtualización, `wsl --install
--no-distribution` (WSL2); sin ella, solo el componente de WSL1 con DISM.
Instalar una distro sin virtualización la registra como WSL1 (`--version 1`).

---

[← El inventario de WSL sale incompleto](el-inventario-de-wsl-sale-incompleto.md) · [Catálogo WinGet →](catalogo-winget.md)
