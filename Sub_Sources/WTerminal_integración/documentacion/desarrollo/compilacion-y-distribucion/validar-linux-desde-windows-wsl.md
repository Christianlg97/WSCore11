# WTerminal · Validar Linux desde Windows (WSL)

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 7. Validar Linux desde Windows (WSL)

En Windows, `-CrossLinux` utiliza WSL. Si no existe WSL o no hay una
distribución instalada, intenta instalar WSL y Ubuntu con `winget`/`wsl.exe`;
después ejecuta dentro de WSL `linux/build.sh --full-tests
--install-e2e-driver --no-run`. Para que el E2E gráfico Linux funcione, Windows
debe disponer de WSLg:

```powershell
windows\build.ps1 -NonInteractive -FullTests -CrossLinux
```


---

[← Validar Windows desde Linux (Wine)](validar-windows-desde-linux-wine.md) · [Argumentos y combinaciones →](argumentos-y-combinaciones.md)
