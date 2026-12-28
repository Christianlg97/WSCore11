# WTerminal · Auditoría de release y comportamiento observable

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Pruebas](README.md)

## 3. Auditoría de release y comportamiento observable

Una build correcta no basta: hay que abrir el artefacto que se va a entregar y
comprobar la ruta que recorrerá el usuario. La batería oficial hace lo siguiente:

### 3.1 Qué recorre

1. Arranca el ejecutable desempaquetado de Windows y espera la confirmación de
   ventana, frontend, IPC, xterm y primera PTY; si falla `app.load()`, la ventana
   se revela para mostrar el error en vez de quedarse oculta.
2. Ejecuta el AppImage con su runtime normal y con extracción controlada, valida
   ELF/AppDir, y comprueba que termina sin procesos residuales.
3. Recorre comandos internos (`:help`, `:panel`, `:shell`, `:terminal`,
   `:language`, `:banner`, `:panes`), alias de shell, cambio de entorno,
   preferencias, paneles, acordeones, explorador, menús contextuales,
   pestañas, división, redimensionado y fastfetch.
4. Conserva capturas y un informe JSON fuera del repositorio. Los logs y
   capturas temporales se ignoran mediante `.gitignore`; la documentación
   mantenida se concentra en este README.

### 3.2 Límites de confianza

Cada informe explicita sus límites de confianza: una prueba headless no acredita
la presentación gráfica y Wine no acredita Windows nativo. Si una plataforma o
una fase no se pudo ejecutar, no se declara aprobado ese alcance.

---

[← Lo que tiene que pasar antes de compilar](lo-que-tiene-que-pasar-antes-de-compilar.md) · [La batería ampliada de las builds →](la-bateria-ampliada-de-las-builds.md)
