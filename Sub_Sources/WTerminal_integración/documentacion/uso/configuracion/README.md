# WTerminal · Configuración

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › Configuración

> Ajustes: dónde se guardan, cada ajuste, temas, avisos, pestañas de Ajustes y programas.

## Configuración

## Contenido

| Página | De qué trata |
|---|---|
| [Dónde se guarda](donde-se-guarda.md) | Todo se edita desde **Ajustes** y persiste validado en `settings.json`; el propio panel muestra su ruta. |
| [Restablecer](restablecer.md) | «Restablecer», al pie de Ajustes, abre un diálogo para elegir qué vuelve a su valor de fábrica. |
| [Buscar un ajuste](buscar-un-ajuste.md) | Para encontrar un ajuste sin recorrer las pestañas: |
| [Valores de fábrica](valores-de-fabrica.md) | Los valores de fábrica viven en `src-tauri/default_settings.toml`; Cargo los incluye en el binario y los valida al iniciar. |
| [Metadatos del paquete](metadatos-del-paquete.md) | Los metadatos editables del paquete viven en `src-tauri/config/package-metadata.json`: |
| [Todos los ajustes, con su tipo y su valor de fábrica](todos-los-ajustes-con-su-tipo-y-su-valor-de-fabrica.md) |  |
| [Temas](temas.md) | Hay 15, agrupados por color y con al menos dos variantes cada uno (`THEME_FAMILIES` en `config/preferences.rs`, que un test mantiene: |
| [Temas instalables](temas-instalables.md) | Un tema instalable cambia la ventana entera (colores, botones, iconos, menús y dónde va cada parte): cómo usarlo, sus estilos, el editor, plantillas para copiar y qué límites tiene. |
| [Ajustes que no se editan desde la interfaz](ajustes-que-no-se-editan-desde-la-interfaz.md) | `viewportCols` y `viewportRows` no se editan desde la interfaz: |
| [Si el entorno inicial ya no existe](si-el-entorno-inicial-ya-no-existe.md) | Si el entorno inicial guardado deja de existir, se usa el entorno automático del sistema. |
| [Privacidad y red](privacidad-y-red.md) | WTerminal no envía telemetría. |
| [Avisos](avisos.md) | Los avisos son las barras que WTerminal saca por su cuenta para ofrecer algo: |
| [Las pestañas de Ajustes](las-pestanas-de-ajustes.md) | Qué hay en cada pestaña de Ajustes y para qué sirve. |
| [Programas (cmd, PowerShell, Git y más)](programas-cmd-powershell-y-git.md) | La pestaña **Programas**: 259 ajustes propios de 29 programas (cmd, PowerShell, Git, WSL, Docker, npm, Python, Rust…) que WTerminal escribe donde los lee cada uno, y con qué criterio se eligen. |
