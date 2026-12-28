# WTerminal · Qué va a la shell y qué no

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Órdenes internas y alias](README.md)

## 6. Qué va a la shell y qué no

Todo lo que **no** empieza por `:` sigue siendo una orden de la shell actual.
Ahí entran los alias `clear`, `cls`, `sysinfo`, `edit`, `ll`, `install`, los
alias de scripts y cualquier comando nativo (`git`, `python`, `docker`, etc.).
WTerminal solo los prepara al crear la pestaña y conserva su sintaxis; la shell
decide cómo ejecutarlos y devuelve su salida y código de salida. Por eso
`install git` ejecuta el gestor real del entorno, mientras que `:panel deps`
abre un panel de la aplicación sin escribir nada en cmd o PowerShell.

### 6.1 El banner inicial

El banner inicial usa **Solo esencial** (5–8 líneas) y se imprime como salida
normal del terminal. `clear/cls` vuelve a mostrar ese fastfetch por defecto; la
preferencia `clearReprintBanner` permite dejar la pantalla limpia sin banner.
Para solicitar todos los campos usa Ajustes o `:banner preset full`; el cambio
se añade al scrollback sin mover la selección ni superponerse al código.

### 6.2 Imagen a la izquierda del banner

En Ajustes → Terminal, activada de fábrica:
como el logo de fastfetch, a la izquierda del resumen aparece el logo de la app
o una imagen propia (PNG, JPEG, GIF, WebP, BMP, ICO o SVG de hasta 8 MB),
elegida con «Elegir imagen…» o escribiendo su ruta; «Usar el logo de la app» la
quita. El ancho se ajusta entre 8 y 40 columnas (20 de fábrica) y la imagen se
encaja sin deformarse en las filas que ocupe el banner. Cómo funciona sin
desalinear ConPTY:

- El backend compone el banner en lo que queda tras un margen de
  `columnas + 2` espacios (`system_info::banner_image_padding`); esos espacios
  llegan igual a ConPTY y a xterm, así que los cursores siguen en la misma
  fila. Si el panel es tan estrecho que al texto le quedarían menos de 40
  columnas, no hay margen ni imagen.
- La imagen no pasa por ConPTY: es una decoración de xterm
  (`src/lib/banner-image.ts`, `attachBannerImages`) anclada a la línea del
  título, que cubre el margen menos 2 celdas a cada lado (`bannerImageBox`): la
  imagen queda centrada, con el mismo hueco hacia el borde de la ventana que
  hacia el texto, tanto si la limita el alto (banner «Solo esencial») como el
  ancho (banner «Mostrar todo», más alto que ancho, donde antes se pegaba al
  borde izquierdo). El frontend reconoce el banner por su título (`<app> <versión>`)
  precedido de un margen de 10 a 42 espacios (8 a 40 columnas más la
  separación), así que vale igual para el banner inicial, `:banner`, `clear`,
  `sysinfo` y los repintados de ConPTY, y cada banner recibe una imagen del
  ancho de su propio margen. Se desplaza con el texto y desaparece con él (al
  limpiar, al salir del historial o si otra salida lo sobrescribe). No
  intercepta clics ni la selección.
- La imagen propia la lee el backend (`banner_image_read`): solo archivos con
  la firma de un formato de imagen y como mucho 8 MB, entregados como `data:`.
  Si no se puede leer, el banner usa el logo y Ajustes muestra el motivo.
  Una imagen nueva se ve al momento en los banners abiertos; el ancho y
  activarla o desactivarla cambian el margen, así que se aplican al siguiente
  banner (`clear`, `sysinfo`, una pestaña nueva o **Mostrar el banner ahora**,
  que lo reimprime en la pestaña activa), como el resto de ajustes del banner.

### 6.3 Los alias de gestor de paquetes

Los alias de gestor de paquetes se resuelven según el entorno: Windows elige
entre winget, Chocolatey o Scoop al crear la pestaña; las shells Unix eligen
entre apt, dnf, yum, pacman, zypper, apk, xbps, emerge, eopkg y brew **en el
momento de invocar el alias**, de modo que dentro de WSL manda el gestor de la
distribución. En un sistema de solo lectura (`/usr` montado `ro`) va primero
Homebrew si está, y después el gestor de imagen: `rpm-ostree` solo si arrancó
desde ostree, `transactional-update` en MicroOS. `update` sin argumentos
actualiza todo el sistema; con argumentos, solo lo indicado. Los permisos se
piden solo cuando hace falta, con sudo, doas o run0, el primero que haya
(nunca con Homebrew, nunca si ya se es root, y **nunca para `search`**:
consultar el catálogo es de solo lectura). Si el
primer argumento es una opción (`install -m 755 origen destino`), se delega en
el programa real de coreutils.

La idea es que el vocabulario sea el mismo en todas las shells: `install git`
funciona igual en cmd, PowerShell, Git Bash, una distro WSL o un contenedor, y
quien lo escribe no necesita saber si detrás hay winget, apt o pacman. `ayuda`
lo explica en la propia sesión, diciendo además cuál le ha tocado.

---

[← Modo de terminal limpia](modo-de-terminal-limpia.md) · [Créditos y easter-eggs →](creditos-y-easter-eggs.md)
