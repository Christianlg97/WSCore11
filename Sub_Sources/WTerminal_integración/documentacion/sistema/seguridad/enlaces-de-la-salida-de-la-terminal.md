# WTerminal · Enlaces de la salida de la terminal

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Seguridad](README.md)

## 4. Enlaces de la salida de la terminal

### 4.1 El riesgo

Cualquier programa puede escribir texto o un hipervínculo OSC 8 en la salida,
así que nada de eso se abre por sí solo.

### 4.2 Qué hace falta para abrir uno

Ctrl+clic, de fábrica una confirmación que enseña la URL completa y su host (en
punycode si el dominio es internacional), y que
`terminal::links::validate_link` lo acepte.

### 4.3 Qué se rechaza

- Solo `http`, `https` y `file`; se rechazan `javascript:`, `data:` y
  protocolos de aplicaciones como `ms-settings:`.
- Credenciales `usuario:contraseña@`, caracteres de control o invisibles
  (controles bidireccionales, anchos cero).
- Los `file://` de otro equipo, que en Windows se convertirían en una ruta UNC
  y una conexión SMB. Un `file:` a un archivo solo lo muestra en su carpeta;
  nunca lo ejecuta.

### 4.4 Por qué siempre hay un manejador propio

El WebView no tiene `opener:allow-open-url`, y sin `linkHandler` xterm abriría
los OSC 8 con `window.open`: WTerminal siempre instala el suyo, también con los
enlaces desactivados (no hace nada).

---

[← Red y descargas](red-y-descargas.md) · [Claves, secretos y la IA →](claves-secretos-y-la-ia.md)
