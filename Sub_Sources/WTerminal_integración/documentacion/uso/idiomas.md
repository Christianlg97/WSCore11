# WTerminal · Internacionalización

[WTerminal](../../README.md) › [Documentación](../README.md) › [Guía de uso](README.md)

## Internacionalización

### 1. Idiomas

La interfaz está disponible en 15 idiomas. Por defecto sigue al idioma del sistema
(`auto`); el desplegable de Ajustes permite fijar uno, y el cambio se aplica al
instante sin reiniciar. Alcanza a los paneles, el menú contextual, el
explorador, los mensajes de error y el banner de cada sesión.

### 2. Lo que no se traduce, a propósito

Nombres propios (Docker, PowerShell, Nautilus),
rutas, comandos y su salida. Traducir un comando lo rompería, y la salida es de
los programas que ejecuta el usuario.

### 2.1 Lo que contesta la terminal

Las respuestas de las órdenes internas (`:theme list`, `:panel`, `:keys`…) y
la ayuda (`ayuda`, `:help`) salen en el idioma de la interfaz. Hasta el 12-12
las secciones de órdenes internas, alias, Biblioteca, menús, plugins y soporte
de la ayuda, y unas cincuenta respuestas de las órdenes internas, salían en
español en los 15 idiomas: pasaban por `writeInternal`, que las envuelve en una
clave genérica, y el control de `verify-i18n` no las veía. Ahora:

- Las frases van al catálogo (`terminal.cmd.*` y `help.*`) y las palabras de la
  sintaxis (`<nombre>`, `[sección]`) salen en español o en inglés: son lo que
  entienden los argumentos (`help packages`, `:keys tab`), y en muchos idiomas
  serían una copia del inglés.
- `verify-i18n` falla si una llamada a `writeInternal` lleva texto literal con
  palabras fuera de `app.t`/`translated` (la regla habría encontrado las 50 de
  antes).
- `test-frontend-logic` comprueba que cada orden que enseña la paleta como
  pista (`:ui-scale +`, `:panel deps`…) la reconoce el parser de Rust.

### 3. Los catálogos

Los catálogos viven en `src-tauri/locales/*.json`. El español es el idioma de
referencia y sirve de respaldo, de modo que una clave sin traducir se ve en
español y nunca como un identificador.

### 4. Añadir un idioma

1. Añadir un catálogo JSON a `src-tauri/locales/` con las mismas claves.
2. Añadir el idioma a `LANGUAGES` en `src-tauri/src/config/i18n.rs` para que
   aparezca en Ajustes.
3. Ejecutar `npm run check:i18n`; avisa de las claves que falten, de las que
   sobren y de los usos de interfaz sin respaldo en el catálogo español.

Las etiquetas del panel de dependencias se traducen por dos vías: las generadas
por molde (`action.install`, `action.updateShort`…), que cubren la mayor parte
del catálogo, y las sueltas, por el identificador estable de cada acción
(`action.<id>.label`). La finalidad usa `action.<id>.description`; si encabeza
un acordeón, cabecera y tarjeta reutilizan esa misma traducción.

Lo que no tiene clave propia se busca, por su texto en español, en
`src-tauri/locales/actions/en.json`: las etiquetas «Instalar X», «Descargar X» o
«Ver versión de X» se componen en el idioma elegido y las explicaciones largas
(`hint` y finalidades) salen en inglés en todos los idiomas menos el español.
La prueba `cada_ayuda_es_la_suya_y_esta_traducida` falla si una acción nueva
no está en ese archivo.

### 5. Cómo se comprueba que todo sale traducido

Además de `npm run check:i18n` (el código y los catálogos), el E2E
`language-sweep` mira la aplicación de verdad: pone uno a uno los 15 idiomas,
recorre todas las pestañas de Ajustes y la ventana, y falla si queda a la vista
un texto del catálogo español con otra traducción, una palabra en «-ción»
fuera del español, una clave del catálogo o un `{marcador}` sin rellenar.

Su primera pasada (13-12) encontró lo que el validador no podía ver:

| Qué | Por qué se veía en español |
|---|---|
| El almacenamiento de Ajustes (nombres, para qué sirve cada carpeta y si se puede borrar) | Lo escribía el backend en español. Ahora sale del catálogo (`store.*`) en el idioma activo |
| Ese mismo almacenamiento tras cambiar de idioma | Ajustes no lo volvía a pedir: se quedaba en el idioma con que se abrió |
| La explicación de cada casilla al pasar el ratón | Se copiaba una vez y no se actualizaba al cambiar de idioma |
| Los grupos de entornos en Ajustes («Shells del sistema»…) | Se pintaban como los manda el backend |
| La descripción de los temas al pasar el ratón | Venía del backend en español; ahora `themeHint.<id>` |
| El aviso de las claves de confianza en Acerca de | Texto del actualizador sin catálogo |

Después (13-12), lo que el barrido no ve porque no sale en Ajustes:

| Qué | Cómo sale ahora |
|---|---|
| Los mensajes de git de Proyectos (commit, ramas, «no está clonado»…) | Del catálogo (`git.local.*`), con los nombres de botón de cada idioma («Push (upload)», «Clone»…). El error que da git va tal cual: es la salida de un programa |
| Los mensajes del actualizador (no hay paquete, falta la firma, ya hay una actualización en curso, el gestor de paquetes…) | Del catálogo (`update.err.*`) |
| Las comprobaciones hondas del actualizador (firma Ed25519 y SSH, hash, contenido del paquete) | Una frase traducida delante («La verificación de seguridad de la actualización falló: …», «No se pudo instalar la actualización: …») y el detalle técnico tal cual, como un registro: solo salen con una release rota o manipulada |
| La guía para las IA en inglés, apartado 11 | Los grupos de programas instalados, por su clave (`group.*`), ya no en español |

Lo que queda en español a propósito: el registro (`logs/main.log`), que es
para quien diagnostica, y el detalle técnico de esas comprobaciones hondas.

---

[← Perfiles portables y plugins](perfiles-y-plugins/README.md) · [Problemas conocidos →](problemas-conocidos/README.md)
