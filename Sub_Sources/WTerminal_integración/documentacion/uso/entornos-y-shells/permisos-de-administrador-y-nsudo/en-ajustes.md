# WTerminal · En Ajustes

[WTerminal](../../../../README.md) › [Documentación](../../../README.md) › [Guía de uso](../../README.md) › [Entornos y shells](../README.md) › [Permisos de administrador y NSudo](README.md)

## 9.2 En Ajustes

En **Ajustes → Sistema → Permisos de administrador** se ve el estado
(si WTerminal es administrador, por dónde se abre NSudo y qué hay de NSudo,
gsudo y el sudo de Windows), con:

- **Reiniciar como administrador**: guarda lo pendiente, pide el UAC y abre
  otra copia elevada con los mismos argumentos más `--elevated-relaunch`; si
  se acepta, esta copia se cierra; si se cancela, todo sigue igual.
- **Instalar gsudo**: abre Entorno y dependencias ya filtrado por gsudo.
- **Ofrecer gsudo** (`offerGsudo`, encendido; 14-11, Romen): si NSudo está
  instalado y esta copia no puede abrirlo (no es administrador, ni hay gsudo ni
  el sudo de Windows en línea, `offer_gsudo`), sale abajo la misma barra que
  la de las actualizaciones de WinGet (desde el 17-11), con **«Instalar
  gsudo»** (lanza la acción `winget-gsudo` de WTerminal en una pestaña, a la
  vista), **«Ahora no»** (esta sesión) y **«No volver a mostrar»** (apaga el
  ajuste; se recupera en su casilla o en Ajustes › Aplicación › Avisos).
  Nunca sale en las pruebas E2E, donde un aviso que no esperan movería la
  terminal.
  gsudo se busca en el PATH y, si no está, donde lo deja cada forma de
  instalarlo (11-12, Christian: se lo ofrecía, lo instalaba y se lo seguía
  ofreciendo): `<carpeta de programas>gerardog.gsudoCurrent`,
  `Program FilesgsudoCurrent`, `Program Files (x86)gsudo` (1.x), los
  atajos de WinGet (`WinGetLinks`), Scoop (`scoopshims`) y Chocolatey
  (`chocolateyin`). El MSI de WinGet apunta su carpeta en el PATH de la
  máquina, y eso no llega a lo que ya estaba abierto ni a lo que se abre desde
  ahí. La búsqueda está en `path_env::which` (`gsudo_known_location`), así que
  la ven igual este aviso, las acciones de administrador, el panel de
  dependencias y el lanzador de NSudo.
  Y la causa más probable del bucle de Christian, reproducida en la VM: gsudo
  registrado en «Aplicaciones instaladas» pero **sin sus archivos** (una
  carpeta borrada a mano, una limpieza). `winget install` responde «ya está
  instalado» (0x8A15002B), la acción lo daba por bueno con ✔, gsudo seguía sin
  estar y el aviso volvía. Desinstalarlo tampoco sirve (el MSI necesita sus
  archivos: 1603). Ahora «Instalar gsudo» (`GSUDO_REPAIR`), si después de
  instalar gsudo no aparece, lo repara (`winget install --force`, que vuelve a
  dejar sus archivos en `<carpeta><versión>`) y rehace la unión `Current` a
  la que apunta el PATH, que la reparación no crea; en Program Files la crea
  con el propio gsudo reparado. Y la app lo encuentra también en esa carpeta de
  versión aunque falte `Current` (`gsudo_in_version_folder`, la versión más
  alta por número).
- **Reiniciar sin permisos de administrador** (solo siendo administrador): un
  proceso elevado no puede soltar sus permisos y todo lo que lanza los hereda,
  así que `run_unelevated` copia el token del Explorador (la shell del
  escritorio, sin elevar), abre con él otra copia (`CreateProcessWithTokenW`,
  mismos argumentos sin `--elevated-relaunch`) y esta se cierra. Solo se
  habilita con «Sin permisos de administrador» elegido
  (`unelevated_restart_blocker`): con las otras formas la copia nueva se
  volvería a elevar. Si el Explorador también está elevado, lo explica y no
  cierra nada.

---

[← Orden de elección](orden-de-eleccion.md) · [Al abrir WTerminal →](al-abrir-wterminal.md)
