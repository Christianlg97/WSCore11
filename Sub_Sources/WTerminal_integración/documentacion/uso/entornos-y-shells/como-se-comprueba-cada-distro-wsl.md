# WTerminal · Cómo se comprueba cada distro WSL

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Entornos y shells](README.md)

## 4. Cómo se comprueba cada distro WSL

Las distribuciones WSL se comprueban entrando en cada una. La primera orden
arranca la máquina virtual de WSL si estaba parada, así que esa sonda espera
hasta 15 s (y reintenta) antes de marcar una distro «sin comprobar». Si aun así
queda marcada y su pestaña arranca bien, la app vuelve a detectar en segundo
plano y la etiqueta se corrige sola.

La misma sonda pregunta si la distro ve la carpeta temporal de Windows en
`/mnt/<unidad>/…`. No la ve cuando su `/etc/wsl.conf` apaga `[automount]` o
monta los discos en otra raíz. En ese caso la pestaña abre como las de Docker:
con su banner y su prompt, pero sin los alias ni la ayuda de WTerminal, que
viajan en archivos de esa carpeta (`Environment::loads_host_files`).

Dentro de cada distro se ofrece el mismo catálogo que en Linux, con el gestor
de paquetes de esa distro, y solo lo que ese gestor puede instalar. La primera
instalación real de todo el catálogo en Ubuntu 26.04 (02-12) dejó dos cambios:
- **Nombres distintos en apt:** Guile se instala como `guile-3.0`, porque
  `guile` es un paquete virtual que apt no elige solo. clang-tidy se instala
  como `clang-tidy`, no como `clang-tools-extra`, que es el nombre de Fedora.
- **Clojure se detecta por `clojure`:** el paquete de Debian y Ubuntu no trae
  `clj` (es de las herramientas oficiales), así que tras instalarlo seguía
  saliendo «Instalar». Su lanzador tampoco entiende `-Sdescribe`, y «Ver
  versión» usa `clojure -e` cuando esa opción falla.
- **No están en Ubuntu ni en Debian:** Deno, Bun, Dart, sbt, Bazel (solo hay
  `bazel-bootstrap` 4.2.3, de 2021), Julia, DuckDB y kubectl. En las distros
  con apt ya no se ofrecen; antes salía un «Instalar» que siempre fallaba.

En la tabla del catálogo, una entrada vacía (`("apt", "")`) marca un gestor que
no tiene el paquete aunque haya uno `default` (`PkgTool::package_for`).

Los REPL de cada distro salen de los dos catálogos de lenguajes, y 18 de ellos
están en ambos (clisp, ecl, gst, gs, utop, purs…). Dentro de WSL cada REPL se
ofrece una sola vez, igual que en Linux nativo. Además, el inventario completo
quita cualquier id repetido antes de enviarlo a la interfaz y lo anota como
aviso en el registro. Un id repetido rompía la lista con clave del selector y
lo dejaba sin ninguna shell. Pasó en la build 95 (03-12), la primera con todo
el catálogo instalado en Ubuntu.

---

[← Los REPL de cada distro](los-repl-de-cada-distro.md) · [Cambiar de entorno conserva la carpeta →](cambiar-de-entorno-conserva-la-carpeta.md)
