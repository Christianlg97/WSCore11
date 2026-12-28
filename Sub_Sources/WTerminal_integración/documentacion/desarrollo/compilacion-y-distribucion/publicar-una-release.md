# WTerminal · Publicar una release

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 14. Publicar una release

Windows y Linux salen **juntos**, en una sola release con un solo
`SHA256SUMS.txt`: el actualizador de cada copia busca en ese manifiesto el hash
de su propio adjunto. Lo que se sube es exactamente lo que pasó la validación
larga, sin recompilar. Se prepara así:

1. Una build larga firmada de cada sistema, en verde y sin
   `release/NO-PUBLICAR.txt`. Cada una deja su carpeta con sus binarios, su
   `SHA256SUMS.txt` y las dos firmas.
   Cada build deja además su **informe de la versión** como plantilla y avisa
   de los campos por rellenar: la build por etapas y, desde el 23-12,
   `windows/build.ps1` cuando pasa suites (`-ReleaseValidation`,
   `-FullTests`, `-ExtraSuites`…; `-NoReport` lo salta), con la etiqueta
   de su carpeta de `artifacts/release-validation` (`<versión>-<fecha>`).
   Si la build está en verde, firmada y sin campos por rellenar, copia ella
   misma el zip del informe a `release/` y vuelve a firmar `SHA256SUMS.txt`
   con él dentro (26-12): no hay que adjuntarlo a mano.
   Para una build que no lo hizo, o con un escenario repetido después, está
   la opción 9 del menú (`build-tools/build.ps1`) o
   `npm run report:build -- --label <etiqueta> --validation-dir <carpeta>
   [--validation-dir <pasada posterior> --repeat-reason test|manual]`. El
   informe dice entonces qué pruebas se repitieron, si fue por un fallo de la
   propia prueba (`test`) o por una intervención manual (`manual`; una sola con
   `<id>=manual`), y que se pasaron sobre el mismo binario: lo comprueba con la
   huella que guarda cada pasada y rechaza la de otro ejecutable. Si lo que
   falló es la aplicación, se corrige y se compila otra vez. Se rellenan en
   [`documentacion/versiones/<versión>.json`](../../versiones/README.md) y
   `npm run report:build -- --label <etiqueta> --release` mete su zip en
   `release/` (`WTerminal-<versión>-informe-windows-x64.zip`; en Linux,
   `LTerminal-<versión>-informe-linux-x86_64.zip`, con `Informe.html` y
   `Adjuntos/` dentro) y vuelve a firmar `SHA256SUMS.txt` con él dentro. Con campos por
   rellenar no lo hace.
2. Se ensamblan con `scripts/assemble-release.mjs`:

   ```bash
   node scripts/assemble-release.mjs --from <release-windows> --from <release-linux> --out <carpeta-vacía>/v1.0.0
   ```

   Se niega si un origen tiene `NO-PUBLICAR.txt`, si un archivo no coincide
   con el hash de su manifiesto, si el manifiesto no lleva sus dos firmas
   válidas (los bytes son los validados), si a un sistema le falta su informe
   o si el informe aún tiene campos por rellenar (`--no-report` lo deja pasar
   sin informe). Copia solo lo publicable a una
   carpeta nueva y vacía, vuelve a calcular cada hash tras copiar, crea el
   manifiesto común con `create-release-manifest.mjs`, lo firma con Ed25519 y
   SSH y verifica las dos firmas. Deja un informe **al lado** de la carpeta
   (`v1.0.0.informe.txt`, con tamaño, hash y origen de cada archivo), no dentro,
   para que no se suba. Las claves se buscan como en `dev:test`
   (`--keys-dir <carpeta>`, de serie `Escritorio\Claves SSH`) y nunca se
   imprimen. `--platforms windows` permite, solo si se pide, una release sin
   Linux; `--no-sign` es para las pruebas.
3. Se crea y sube la etiqueta firmada (`git tag -s v1.0.0 -m "…"` y
   `git push origin v1.0.0`), y se sube la carpeta con
   `scripts/publish-github-release.mjs`:

   ```bash
   npm run release:github -- --dir <carpeta-vacía>/v1.0.0 --tag v1.0.0 --dry-run
   npm run release:github -- --dir <carpeta-vacía>/v1.0.0 --tag v1.0.0
   ```

   Primero `--dry-run`: comprueba todo y enseña las órdenes de `gh` sin
   ejecutarlas. Sin él vuelve a comprobar la carpeta (sin `NO-PUBLICAR.txt`,
   cada archivo con su hash, nada fuera del manifiesto, los adjuntos
   obligatorios de la versión de la etiqueta y las dos firmas, solo con las
   claves públicas de `--keys-dir`), exige sesión de `gh` (`gh auth login`, la
   inicia quien publica) y la etiqueta ya subida, crea la release **en
   borrador** con una tabla de hashes en las notas (o `--notes <archivo>`), sube
   los archivos y comprueba en GitHub que están todos con su tamaño. Nunca
   reemplaza adjuntos: si la release ya los tiene, se niega. Se revisa el
   borrador en GitHub y se publica allí, o se repite con `--publish`. Se suben
   **todos** los archivos de la carpeta, tal cual:

| Sistema | Archivos | ¿Obligatorio? |
|---|---|---|
| Windows | `WTerminal-<versión>-x64-setup.exe`, `WTerminal-Unpacked-<versión>.zip` | Sí, los dos: cada uno es el adjunto que actualiza una forma de distribución |
| Linux | `LTerminal-<versión>-x86_64.AppImage` | Sí |
| Linux | `LTerminal_<versión>_amd64.deb`, `LTerminal-<versión>-1.x86_64.rpm`, `LTerminal-Unpacked-<versión>-x86_64.tar.gz` | Si existen |
| Windows | `WTerminal-<versión>-informe-windows-x64.zip` (dentro, `Informe.html` y `Adjuntos/`) | Sí (salvo `--no-report`): el informe de Windows, rellenado (lo comprueban leyendo `Informe.html` de dentro del zip), con sus vídeos y capturas |
| Linux | `LTerminal-<versión>-informe-linux-x86_64.zip` | Sí (salvo `--no-report`), con nombre propio: no pisa el de Windows |
| Común | `SHA256SUMS.txt`, `SHA256SUMS.txt.sig`, `SHA256SUMS.txt.sshsig` | Sí: sin el manifiesto y sus dos firmas, ninguna copia ofrece la actualización |

`SHA256SUMS.txt` empieza con líneas `#` que dicen qué cubre (por ejemplo
`# Cubre: Windows x64 (2 paquetes e informe) y Linux x86_64 (1 paquete e
informe); release completa.`); la de una build sola dice «solo Windows x64:
Linux va en su propio manifiesto». El actualizador de la app, `sha256sum -c`
y los scripts de la release se saltan esas líneas, y las dos firmas las
cubren.

El workflow `release.yml` sigue disponible a mano para compilar en CI, pero
solo crea borradores y nunca toca una release con adjuntos.

El workflow `Wine` ejecuta la batería Rust Windows con Wine sin requerir
WebView2. El smoke headless se lanza con `--wine-smoke` y
`--full-tests`; el smoke GUI/WebView2 se puede solicitar con
`LTERMINAL_WINE_GUI_SMOKE=1` y localiza o instala automáticamente el Runtime en
un prefijo privado. También admite `WINE_SMOKE_PREFIX` para fijar uno concreto y
`LTERMINAL_WINE_RUNNER=proton` junto con `LTERMINAL_PROTON=/ruta/al/proton`.
En Linux, Wine 11 y Proton 11 están instrumentados y aislados. El smoke headless
confirma entrada, salida y cierre del backend temporal de pipes; no equivale a
probar ConPTY. El GUI smoke de Wine prueba una ventana/captura visible y el
handshake JavaScript/PTY, pero no activa EdgeDriver/CDP ni certifica Windows
nativo. WineHQ recoge un reporte de
ventanas WebView2 negras/blancas que relaciona el síntoma con D3D11 y
DirectComposition ([WineHQ 59370](https://bugs.winehq.org/show_bug.cgi?id=59370),
cerrado como duplicado de [WineHQ 58921](https://bugs.winehq.org/show_bug.cgi?id=58921));
los argumentos de renderizado alternativos probados aquí no lo resuelven de
forma fiable. No es una validación gráfica ni una confirmación de un defecto de
LTerminal: la presentación visual y ConPTY real deben confirmarse en Windows
nativo.

---

[← Seguridad de las releases](seguridad-de-las-releases.md) · [Comprobaciones que hacen los scripts, y por qué →](comprobaciones-que-hacen-los-scripts-y-por-que.md)
