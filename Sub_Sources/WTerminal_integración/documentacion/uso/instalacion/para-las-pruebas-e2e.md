# WTerminal · Para las pruebas E2E

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Instalación](README.md)

## 3. Para las pruebas E2E

Para ejecutar la batería E2E al final del build hace falta además
`tauri-driver`, un controlador nativo compatible y una sesión gráfica. En
Windows no hace falta instalar el navegador Microsoft Edge: el builder instala
`tauri-driver` con Cargo si falta (el E2E lo busca en `TAURI_DRIVER`,
`%CARGO_HOME%\bin`, `%USERPROFILE%\.cargo\bin` y el `PATH`, por este orden: con
`CARGO_HOME` en la carpeta propia de WTerminal, `cargo install` lo deja ahí y
antes solo se miraba `~\.cargo\bin`), detecta la versión registrada de WebView2
Runtime y descarga en `src-tauri/target/e2e-driver/` el `msedgedriver.exe`
compatible. Se puede usar un driver preparado manualmente mediante
`TAURI_NATIVE_DRIVER=C:\ruta\msedgedriver.exe`; `-InstallE2eDriver` sigue
aceptándose por compatibilidad, pero ya no es necesario. En Linux, `--install-e2e-driver`
instala los controladores cuando sea posible y `--e2e-driver
/ruta/WebKitWebDriver` permite indicar el ejecutable nativo si la distribución
no lo incluye. Si una precondición no puede prepararse, el script lo indica y
no marca la release como verificada.

---

[← Para compilarla](para-compilarla.md) · [Wine para la validación cruzada →](wine-para-la-validacion-cruzada.md)
