# WTerminal · Windows instalable

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 2. Windows instalable

La release completa (`npm run dist:win`) y su alias
explícito `npm run dist:win:installer` generan un NSIS y lo publican como
`release/WTerminal-<versión>-x64-setup.exe`. De serie usa el
`downloadBootstrapper` de Tauri: si al instalar falta WebView2, el asistente
lo descarga de Microsoft; si ya está, no descarga nada. Con
`windows\build.ps1 -WebView2 Offline` el NSIS lleva el instalador offline
completo (pasa de unos 8 a unos 220 MB), y la carpeta y el portable reutilizan
ese mismo instalador: es la variante para equipos recortados o despliegues sin
Internet.
El asistente lleva el icono y las imágenes de WTerminal (barra lateral de
bienvenida y final, cabeceras del instalador y del desinstalador, en
`src-tauri/windows/installer/`, generadas con
`scripts/generate-installer-art.ps1`) y pregunta el idioma al empezar, en los
mismos 15 de la app: español, inglés, francés, alemán, italiano, portugués,
ruso, ucraniano, polaco, rumano, árabe, japonés, coreano, chino e hindi. La CLI
de Tauri no trae polaco, rumano ni hindi: sus textos van en
`src-tauri/windows/installer/{Polish,Romanian,Hindi}.nsh`
(`customLanguageFiles`).

---

[← Windows portable](windows-portable.md) · [Instalador modular →](instalador-modular.md)
