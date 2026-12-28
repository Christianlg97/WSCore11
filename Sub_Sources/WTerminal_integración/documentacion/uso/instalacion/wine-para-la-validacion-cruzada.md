# WTerminal · Wine para la validación cruzada

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 4. Wine para la validación cruzada

Para compilar el ejecutable Windows desde Arch/CachyOS e inspeccionarlo bajo
Wine, instala las herramientas de la cadena cruzada y del entorno gráfico:

```bash
sudo pacman -S --needed mingw-w64-gcc zip wine winetricks cabextract unzip xdotool xorg-server-xvfb openbox
rustup target add x86_64-pc-windows-gnu
```

La batería Rust no necesita WebView2. El smoke predeterminado es headless:
ejecuta el PE Windows real bajo Wine, envía `echo` por stdin, comprueba que el
marcador vuelve por stdout/stderr y exige que la shell termine con código cero.
Usa pipes solo para esta validación; no prueba la GUI ni el ConPTY real. Windows
nativo sigue necesitando su validación propia. La batería y el smoke headless
comparten `WINE_SMOKE_PREFIX` o `WINEPREFIX`; si no se indica ninguno, usan
`~/.cache/lterminal/wine-smoke-prefix`, sin recurrir por defecto a `~/.wine`.

Después ejecuta:

```bash
LTERMINAL_REQUIRE_SIGNING=0 \
bash linux/build-windows.sh --fast --no-install --skip-checks --wine-smoke
```

También se puede fijar un prefijo concreto con `WINE_SMOKE_PREFIX=/ruta/al/prefijo`.
El backend temporal de pipes se activa solo con `LTERMINAL_TEST_UNDER_WINE=1`,
porque Wine no implementa `CreatePseudoConsole` con fidelidad suficiente.
`LTERMINAL_WINE_GUI_SMOKE=1` activa, como diagnóstico opcional, el smoke GUI:
localiza/instala WebView2 en `WINE_SMOKE_PREFIX`, `WINEPREFIX`, `~/.wine`, Lutris
o Steam. `LTERMINAL_WINE_XVFB=auto` (predeterminado) primero comprueba que el
display heredado responde a `xdpyinfo` y, si está roto o ausente, usa un Xvfb
privado. `=1` fuerza Xvfb y `=0` exige el display actual. El smoke busca la
ventana visible, espera a que WebView2 y el PTY estén preparados y guarda una
captura; falla si la imagen sigue negra o vacía. Esto valida la presentación
bajo Wine, no sustituye una prueba nativa de Windows ni demuestra ConPTY real.
La captura puede guardarse fuera de temporales mediante
`LTERMINAL_WINE_GUI_CAPTURE_DIR`. La instalación automática del Runtime GUI se
puede desactivar con `LTERMINAL_WINE_WEBVIEW2_AUTO_INSTALL=0`.

Cada E2E de Windows crea además un perfil WebView2 temporal y exclusivo, que
EdgeDriver recibe mediante `webviewOptions`. Algunas combinaciones de WebView2
y EdgeDriver crean `DevToolsActivePort` dentro del subdirectorio `EBWebView`,
aunque el driver lo busca en la raíz del perfil; durante la creación de sesión
el smoke activa un puerto de depuración dinámico y refleja ese archivo en la
ubicación esperada. Así se automatiza la propia release, sin recompilar un
segundo perfil debug. El protocolo se activa en segundo plano únicamente cuando
el smoke define `LTERMINAL_E2E_WEBDRIVER=1`, incluso si el build está elevado;
el inspector visual solo se muestra al definir
`LTERMINAL_OPEN_DEVTOOLS`, para que no robe el foco de EdgeDriver. El perfil se
elimina al pasar; si falla, su ruta queda en el informe y en la salida para
diagnóstico.
`E2E_WEBVIEW2_USER_DATA_FOLDER` permite fijar una ruta escribible propia cuando
sea necesario.

Una vez de cada ~140 arranques, EdgeDriver no llega a conectar con el WebView2
(«session not created», con «chrome not reachable» o «DevToolsActivePort file
doesn't exist»; builds 96 y 97) y la prueba ni empieza. En Windows el smoke
reintenta entonces la sesión una sola vez. Antes cierra la app que dejó el
intento y borra el `DevToolsActivePort` viejo para que el driver no lea un
puerto muerto. Si la app de verdad no arranca, el segundo intento falla igual y
el error sale. El reintento se apunta en el informe
(`webdriver-session-retry`) y en la salida. `E2E_SIMULATE_SESSION_NOT_CREATED=1`
simula el primer fallo para probarlo.

---

[← Para las pruebas E2E](para-las-pruebas-e2e.md) · [conpty.dll →](conpty-dll.md)
