# WTerminal · Elevación: siempre con el UAC

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Integración con Windows](README.md)

## 4. Elevación: siempre con el UAC

Ninguna petición eleva sin que el usuario lo acepte en el aviso de Windows:

1. `wterminal open --admin` desde un proceso sin elevar pide el UAC él mismo
   (`ShellExecute` con `runas`, `run_elevated`) y relanza `wterminal.exe` con
   la misma petición. Si se cancela, sale con 4.
2. La copia elevada manda la petición a la tubería `.admin`: si ya hay una
   ventana de administrador, la pestaña se abre ahí; si no, ella misma es esa
   ventana.
3. Una petición `admin` que llega por la tubería a una ventana sin elevar
   tampoco se cuela: esa ventana pide el UAC y abre otra elevada
   (`window: "elevated"`).
4. «Abrir WTerminal aquí como administrador» del Explorador es `wterminal
   open --admin --cwd "%V"`, con el escudo (`HasLUAShield`).

Las consolas elevadas no se traspasan por COM entre niveles de integridad: si
la parte de Windows quiere traspasar una consola de administrador, la tiene
que mandar a la tubería `.admin` desde un proceso elevado.

---

[← La tubería de control](la-tuberia-de-control.md) · [Terminal predeterminada: el traspaso de consolas →](terminal-predeterminada-el-traspaso-de-consolas.md)
