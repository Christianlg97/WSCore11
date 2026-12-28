# WTerminal · Licencia

[WTerminal](../README.md) › [Documentación](README.md)

## Licencia

WTerminal / LTerminal es software libre. Se distribuye con la **GNU Affero
General Public License, versión 3 únicamente** (`AGPL-3.0-only`, texto completo
en `LICENSE`). Copyright © 2026 Darkeiser003.

En la práctica:

- **Uso:** cualquiera puede usarlo, estudiarlo, modificarlo y redistribuirlo, también
  dentro de una empresa, sin pagar nada.
- **Obligación:** quien distribuya una versión modificada, o la ofrezca a otros a
  través de la red, tiene que publicar todo su código con la misma AGPL-3.0.
- **Garantía:** no la hay (secciones 15 y 16 de la licencia).

**Licencia comercial, soporte y servicios.** El titular de los derechos ofrece
la misma aplicación con licencia comercial, para quien quiera usarla o
integrarla sin las obligaciones de la AGPL: por ejemplo, dentro de un producto
cerrado o en un servicio sin publicar sus cambios. También ofrece soporte,
servicio, builds a medida y garantías por contrato. Contacto:
<tebarcascallarromen@gmail.com> (el `supportEmail` de
`src-tauri/config/package-metadata.json`); las condiciones se fijan en un
contrato aparte.

**Contribuciones.** Para poder ofrecer las dos licencias, cada contribución
externa necesita el CLA de [CONTRIBUTING.md](../CONTRIBUTING.md). Las
actualizaciones automáticas de versiones (Dependabot) no lo necesitan. Para que
GitHub lo exija, se instala en el repositorio la app CLA Assistant
(cla-assistant.io) con el texto del CLA en un gist; el bot pide aceptarlo en el
primer pull request de cada persona. No se usa un workflow propio: necesitaría
`pull_request_target` con permisos de escritura, que el análisis de zizmor de
`workflow-security.yml` marca como peligroso.

**Permiso adicional (sección 7 de la AGPL-3.0).** En Windows la aplicación se
distribuye con `WebView2Loader.dll`, un redistribuible de Microsoft que no es
software libre, y usa el runtime de WebView2 del sistema. Como permiso
adicional, el titular permite combinar WTerminal con esas bibliotecas de
Microsoft y distribuirlo junto a ellas sin que ellas queden sujetas a la AGPL.
Todo lo demás sigue con la AGPL. ConPTY y OpenConsole son MIT y no lo
necesitan.

**Marca.** «WTerminal», «LTerminal», «WTerminal Project» y su logotipo
identifican al proyecto de Darkeiser003. La AGPL no da permiso para usarlos
(sección 7 e).

- **Referirse al proyecto:** se pueden usar para eso («basado en WTerminal»,
  «compatible con LTerminal»).
- **Versiones modificadas:** una versión modificada o redistribuida por otros
  cambia el nombre y el icono, y no se presenta como oficial ni insinúa el
  respaldo del proyecto.
- **Productos y servicios:** un producto o servicio no lleva el nombre ni el
  logotipo sin permiso escrito.
- **Builds oficiales:** son las de las releases de `Darkeiser003/Terminal`,
  con el manifiesto firmado con Ed25519 y SSH ([Seguridad de las
  releases](desarrollo/compilacion-y-distribucion/seguridad-de-las-releases.md#13-seguridad-de-las-releases)).

**Código anterior.** Lo que se publicó con licencia MIT antes de este cambio
(10-11-2026) sigue siendo MIT para quien lo obtuvo; lo nuevo es AGPL-3.0-only.
Las dependencias y los recursos de terceros conservan sus licencias
(`THIRD-PARTY-NOTICES.txt`). Las de producción del frontend (Tauri y xterm.js)
son MIT o MIT/Apache-2.0. Las de Rust las limita `deny.toml` a licencias
permisivas, MPL-2.0 y LGPL-2.1, todas compatibles con la AGPL-3.0.

Este apartado y el CLA son borradores del titular, sin revisión legal; el
contrato de la licencia comercial conviene redactarlo con un abogado.

---

[← Arquitectura](arquitectura/README.md)
