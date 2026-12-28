# WTerminal · Dónde se guarda

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Configuración](README.md)

## 1. Dónde se guarda

Todo se edita desde **Ajustes** y persiste validado en `settings.json`; el
propio panel muestra su ruta. También se puede distribuir preconfigurado
modificando ese JSON: cualquier valor fuera de rango se recorta o se sustituye
por el predeterminado, nunca rompe la aplicación.

### 1.1 El pie de Ajustes, fuera del scroll (07-12)

«Cambios guardados automáticamente / Restablecer» era un `position: sticky`
dentro del formulario, en el scroll del panel. En el equipo de Romen (Ryzen 5
PRO 3400G con gráfica Vega, la WebView compone por GPU) se quedó pintado a
media pantalla, encima de «Modo de permisos» de Claude Code, tras abrir
desplegables de Programas, cambiar una casilla y moverse arriba y abajo: un
elemento sticky va en su propia capa y la WebView no la recolocó tras el
cambio de altura. En la VM, que pinta sin GPU, no se reproduce: 354 pasos en
la 118 con el pie en su sitio en el DOM y en la captura. Las E2E de Windows,
además, apagan la GPU de la WebView a propósito
(`LTERMINAL_E2E_DISABLE_GPU=1`): un fallo que solo da la composición por GPU
no puede salir en ellas, y por eso la causa se quita de raíz.

Ahora `Panel.svelte` tiene un hueco `footer`, hermano del scroll como la
cabecera (`.panel-footer`, `data-testid="panel-footer"`), y Ajustes pone ahí
su pie (`{#snippet settingsFooter()}`). No hay sticky: el scroll acaba donde
empieza el pie y el pie toca el borde de abajo del panel. Sobran los apaños
del sticky (el `bottom` y el margen negativos y el `scroll-margin-bottom` de
64 px). La regla de densidad de `app.css` que daba margen y relleno a
`.footer` pasa a `.panel-footer`: con el margen de antes, el pie nuevo salía
el doble de alto y con una franja vacía encima (lo enseñó la primera captura
de la build rápida; el E2E mira ahora también que el texto y el botón no
dejen más de 20 px arriba ni abajo).

Escenario `settings-nav` (focused, `E2E_SETTINGS_NAV_ONLY`): todas las
pestañas a 1100×820 y a 820×560; en Programas, un desplegable abierto
mientras aún lee, todos de arriba abajo, cerrar de abajo arriba y uno sí y
otro no; la rueda en los dos sentidos; un desplegable de cada pestaña a otra
opción y de vuelta; en Git, los colores y «Limpiar ramas borradas» cambiados
y deshechos con su botón (lo único de Programas que escribe un archivo real,
y se deja como estaba); el alto del panel con su asa. En cada paso mira el
pie en el DOM (pegado al scroll y al borde del panel, nada encima) y en los
píxeles: le pone una raya magenta y la busca en la captura de WebDriver
(`tests/e2e/footer-paint.mjs`, con su test `test:e2e-footer-paint`), que es
lo que vería un fallo de composición que el DOM no ve. Con el pie de antes
(dentro y sticky) comprueba lo mismo con las reglas del sticky.

---

[Restablecer →](restablecer.md)
