# WTerminal · La integración con Windows

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Pruebas](README.md)

## 7. La integración con Windows

Los menús del Explorador, «Abrir con», el doble clic, el buscador y la terminal
predeterminada (ver
[Explorador, buscador y asociaciones](../../sistema/integracion-con-windows/explorador-buscador-y-asociaciones.md))
se prueban solos, en seis capas. No hay ninguna comprobación a mano.

| Capa | Orden | Qué toca |
|---|---|---|
| Lógica y registro | `cargo test` (en `npm run check`) | Una rama propia de HKCU que se borra al terminar (`registry_hive::TestHive`) |
| El Explorador de verdad | `npm run test:windows-shell` | El registro del usuario, con otro nombre (`wtprueba`); lo quita al terminar |
| Cada programa de la tabla, de verdad | `npm run test:runners` | Ejecuta el ejemplo de cada extensión con lo que haya instalado |
| Con permisos de administrador, de verdad | `npm run test:elevation` | Abre 18 consolas elevadas que se cierran solas; Windows puede pedir confirmación en cada una |
| La aplicación entera | E2E `external-open` y `library-types` | Enciende WTerminal como terminal predeterminada, abre consolas y repone lo que había; ejecuta desde la Ruta actual una herramienta de Rust y una orden propia |
| El instalador | `npm run e2e:installer` | Instala, enciende todo, desinstala y busca restos en el registro |

### 7.1 Lógica y registro

| Qué | Dónde (`src-tauri/src/`) |
|---|---|
| Cada extensión de la tabla tiene su ejemplo y da una orden en cada shell (cmd, PowerShell, bash, fish, Nushell, WSL…), con nombres de archivo que intentan colar otra orden | `scripts/runners/tests.rs` |
| Encender y apagar cada parte deja el registro como estaba | `platform/script_associations.rs`, `platform/explorer_menus.rs` |
| El tipo de archivo, el icono y la elección de otras aplicaciones no se tocan | `platform/script_associations.rs` |
| Actualizar desde las versiones 1 a 6: se deshace lo que escribían y queda encendido lo mismo | `platform/windows_shell_legacy.rs`, `platform/shell_startup_legacy.rs` |
| Dos copias a la vez, una copia borrada y desinstalar una de las dos | los mismos y `platform/windows_shell_extras.rs` |
| La terminal predeterminada: poner, quitar, reparar lo que borró un antivirus y las consolas de administrador | `platform/default_terminal.rs` |

### 7.2 El Explorador de verdad

```powershell
npm run test:windows-shell
```

`src-tauri/src/platform/shell_probe/` registra una WTerminal de prueba con otro
nombre y le pide las cosas a Windows con la misma API que usa el Explorador
(`IContextMenu`, `IAssocHandler`, `ShellExecuteEx`). Otro programa hace de
WTerminal y apunta con qué argumentos lo han abierto. Comprueba:

- Cada extensión de la tabla tiene una sola entrada en su menú, WTerminal sale entre las dos primeras de «Abrir con» y lo de las demás aplicaciones no cambia.
- Un archivo con espacios, acentos, símbolos o emojis en el nombre llega entero desde el menú, «Abrir con» y el doble clic, con sus argumentos.
- Varios archivos seleccionados se abren todos.
- «Abrir WTerminal aquí», también como administrador, en carpetas, discos y su fondo; «Abrir con WTerminal» en cualquier archivo.
- Una extensión que ya abre otra aplicación conserva su icono, su tipo y su dueño, y Windows pregunta al usuario.
- Con el doble clic apagado, WTerminal no se queda con ninguna extensión.
- Los .bat y .cmd se siguen ejecutando sin preguntar.
- Se abre desde Win+R, una dirección wterminal:// y un acceso directo.
- Si falta el ejecutable de WTerminal, las demás aplicaciones siguen abriendo lo suyo.
- Al quitarla, los menús, «Abrir con» y el registro quedan como estaban.
- Cada tipo de archivo tiene un icono que Windows dibuja.
- Ajustes lee el estado de todas las extensiones en menos de 1,5 segundos.
- La entrada propia de una extensión sustituye a la general en su menú.

- En pantalla puede asomar un momento el «¿Cómo quieres abrir este archivo?» de
  Windows: lo cierra la propia prueba.
- Una prueba nueva sin su texto en `TITLES` (`scripts/test-windows-shell.mjs`)
  hace fallar `npm run test:build-report`.
- El resultado queda en `artifacts/windows-integration/windows-integration.json` y
  sale en el informe de la versión. La build lo pasa antes de empaquetar y no
  sigue si algo falla.

### 7.3 Añadir una extensión o una herramienta

Basta una fila en `FILE_RUNNERS`. Estas pruebas fallan si falta algo:

| Falta | Prueba |
|---|---|
| El ejemplo que se ejecuta de verdad | `cada_fila_tiene_su_ejemplo` |
| El nombre del grupo en los idiomas | `cada_grupo_tiene_nombre_y_alguna_extension`, `npm run check:i18n` |
| Que el catálogo sepa instalar su programa | `lo_que_falta_se_ofrece_instalar_con_el_catalogo` |
| Su sitio en el menú y en «Abrir con» | `cada_extension_tiene_su_entrada_y_sale_en_abrir_con` |
| Su casilla en la Biblioteca y la Ruta actual, y su orden | `cada_fila_de_la_tabla_esta_en_el_panel_y_se_ejecuta`, `todo_lo_que_el_panel_deja_ejecutar_tiene_su_orden` |
| La extensión en la documentación | `npm run check:test-surface` |

### 7.4 Lo que no se automatiza

- La **instalación real de todo el catálogo** (`npm run e2e:suite -- --suite
  real-install --binary <exe>`) cambia el equipo y tarda horas: va aparte de
  las builds, en una VM.
- Las herramientas que piden **iniciar sesión** (`gh auth login`, los
  asistentes de IA, Docker Desktop, Tailscale…) se instalan solas, pero la
  sesión la inicia la persona: ni las pruebas ni WTerminal escriben
  credenciales.
- El **diálogo de UAC** de verdad: las acciones de administrador se prueban por
  gsudo sin elevar (`admin-actions`).

---

[← Idioma](idioma.md) · [La suite GitHub →](la-suite-github.md)
