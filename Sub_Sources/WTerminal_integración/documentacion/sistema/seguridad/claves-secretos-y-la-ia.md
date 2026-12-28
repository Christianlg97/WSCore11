# WTerminal · Claves, secretos y la IA

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Seguridad](README.md)

## 5. Claves, secretos y la IA

- **Claves de API:** cifradas con DPAPI para tu usuario de Windows
  (`ai-keys.json`); no vuelven al frontend ni van al log. Ver
  [Clave de API cuando falta](../../uso/inteligencia-artificial/clave-de-api-cuando-falta-aikeyoffer-solo-windows.md#clave-de-api-cuando-falta-aikeyoffer-solo-windows).
- **Lo que se manda a un agente:** antes de mandar la salida de la terminal al
  chat se ocultan los secretos que se reconocen (`redactSecrets`), y el mensaje
  enseña qué se mandó. La pregunta va por la entrada estándar, nunca como
  argumento, y el modelo elegido solo admite letras, números y `. _ : / @ -`:
  nada de eso lo interpreta un `.cmd`.
- **Nada se ejecuta solo:** ni el chat ni el consejero escriben un Intro.
  «Insertar» deja la orden escrita, sin ejecutar.

---

[← Enlaces de la salida de la terminal](enlaces-de-la-salida-de-la-terminal.md) · [Escaneos del repositorio →](escaneos-del-repositorio.md)
