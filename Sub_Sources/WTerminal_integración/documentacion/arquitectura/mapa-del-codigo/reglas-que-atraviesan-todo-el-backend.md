# WTerminal · Reglas que atraviesan todo el backend

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Mapa del código](README.md)

## Reglas que atraviesan todo el backend

- **Las operaciones sensibles validan las rutas en el backend.** Scripts,
  repositorios y entradas de archivos pasan por listas blancas o por una
  comprobación contra la vista actual. La interfaz no debe considerarse una
  frontera de seguridad contra el propio usuario: una terminal permite
  comandos explícitos arbitrarios y las rutas recibidas deben seguir
  revalidándose antes de cada operación.
- **Nada se ejecuta a escondidas.** Lo que un panel «hace» es escribir un
  comando en la terminal visible, con su cabecera y su resultado. El usuario lo
  lee entero antes de que pase nada y puede cancelarlo con Ctrl+C.
- **Los comandos lentos no bloquean la ventana.** En Tauri un comando síncrono
  se ejecuta en el hilo principal, que es el que pinta. Los 40 que tocan disco,
  red o lanzan procesos llevan `#[tauri::command(async)]`. Se quedan en el hilo
  principal los rápidos y **`pty_input`**, que además tiene que conservar el
  orden de las pulsaciones.

---

[← Mantener este mapa al cambiar código](mantener-este-mapa-al-cambiar-codigo.md)
