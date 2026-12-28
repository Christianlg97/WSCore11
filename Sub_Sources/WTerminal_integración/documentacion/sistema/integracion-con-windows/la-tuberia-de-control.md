# WTerminal · La tubería de control

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Integración con Windows](README.md)

## 3. La tubería de control

Cada ventana de WTerminal escucha en una tubería con nombre
(`platform/windows/control_pipe.rs`). Es lo que usan `wterminal open` y lo
que puede usar el sistema directamente, sin lanzar procesos.

- **Nombre:** `\\.\pipe\WTerminal.<SID del usuario>.<sesión>`; la de una
  ventana elevada lleva además `.admin`. `wterminal integration status` la
  enseña (`extras.controlPipe`). La variable `WTERMINAL_PIPE` la cambia (las
  pruebas, o el sistema para hablar con una copia concreta); en las pruebas
  automáticas (`LTERMINAL_E2E_TESTING`) sin esa variable no se abre ninguna.
- **Quién la tiene:** la primera WTerminal que se abre
  (`FILE_FLAG_FIRST_PIPE_INSTANCE`). Las demás lo reintentan cada 3 s y la
  heredan cuando la primera se cierra; «la ventana abierta» es esa.
- **Seguridad:** la DACL solo deja entrar al usuario y a SYSTEM
  (`D:P(A;;GA;;;SY)(A;;GA;;;<SID>)`), no se aceptan clientes remotos
  (`PIPE_REJECT_REMOTE_CLIENTS`) y la de la ventana elevada lleva la etiqueta
  de integridad alta (`S:(ML;;NWNR;;;HI)`): un proceso sin elevar no puede
  pedirle nada a una ventana de administrador. El cliente abre con
  `SECURITY_IDENTIFICATION` (el servidor no puede hacerse pasar por él) y
  comprueba que quien sirve la tubería es del mismo usuario y no tiene menos
  integridad. Con `externalControl` apagado, todo lo que no sea `ping`
  contesta `disabled`.
- **Protocolo:** una línea JSON por conexión (como mucho 64 KiB) y una línea
  JSON de respuesta. `v` es la versión del contrato (hoy 1; los campos nuevos
  se añaden sin subirla y los desconocidos se ignoran).

```json
{"v":1,"action":"open","cwd":"C:\\Proyectos","shell":"pwsh","title":"Web","command":"npm test","window":"tab","admin":false,"focus":true}
{"ok":true,"code":"ok","tabId":"tab-4","window":"existing","pid":4120,"elevated":false,"version":"1.0.0","contract":1,"capabilities":["ping","open","run","edit","adopt","window-new","admin-uac"]}
```

| Campo de `open` | Tipo | Lo mismo que |
|---|---|---|
| `cwd`, `shell`, `command`, `run`, `edit`, `title` | texto | `--cwd`, `--shell`, `--command`, `--run`, `--edit`, `--title` |
| `argv` | lista de textos | `-- <orden> [args…]` |
| `args` | lista de textos | los argumentos de `run` |
| `admin`, `focus` | booleano | `--admin`, `--no-focus` (al revés) |
| `window` | `auto`, `tab` o `new` | `--window` |

| `code` de la respuesta | Significa |
|---|---|
| `ok` | Hecho. `tabId` es la pestaña; `window` dice dónde: `existing` (esta ventana), `new` (otra) o `elevated` (otra, tras el UAC) |
| `bad-request` | JSON o campos no válidos |
| `disabled` | `externalControl` apagado |
| `not-found` | El entorno, el script o el archivo no existen |
| `unsupported` | WTerminal no sabe ejecutar ese archivo (añade su extensión a `scriptRunCommands`) |
| `cancelled` | Se canceló el UAC |
| `failed` | Cualquier otro fallo, con `error` |
| `no-instance` | (Solo en el cliente) no hay ninguna WTerminal escuchando |

Desde PowerShell, sin `wterminal.exe`:

```powershell
$pipe = [IO.Pipes.NamedPipeClientStream]::new('.', "WTerminal.$([Security.Principal.WindowsIdentity]::GetCurrent().User.Value).$((Get-Process -Id $PID).SessionId)", 'InOut')
$pipe.Connect(2000)
$writer = [IO.StreamWriter]::new($pipe); $reader = [IO.StreamReader]::new($pipe)
$writer.WriteLine('{"v":1,"action":"open","cwd":"C:\\Temp","command":"dir"}'); $writer.Flush()
$reader.ReadLine()
```


---

[← La línea de órdenes](la-linea-de-ordenes.md) · [Elevación: siempre con el UAC →](elevacion-siempre-con-el-uac.md)
