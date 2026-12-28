# WTerminal · Comprobaciones que hacen los scripts, y por qué

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Compilación y distribución](README.md)

## 15. Comprobaciones que hacen los scripts, y por qué

| Comprobación | Por qué está |
|---|---|
| Nada en marcha (puerto 1420, proceso de la app) | Windows no deja borrar un archivo en uso y `npm ci` empieza vaciando `node_modules`: con un servidor de desarrollo abierto falla con un `EPERM` sobre `esbuild.exe` que no dice cuál es la causa. De la app solo frena las copias que la build va a reemplazar, las abiertas desde el repositorio o desde `target`: una copia de otra carpeta (por ejemplo `releases\…`) puede seguir abierta mientras se compila (25-11). |
| Recursos ConPTY oficiales verificados | El build los descarga si faltan y aborta si no puede verificar el paquete o la pareja DLL/host. |
| WebKitGTK (Linux) | Su ausencia son cientos de líneas de error de enlazado a mitad de la compilación. |
| Solo el artefacto esperado | Un `.deb` o `.rpm` que se cuele acabaría publicado en una release sin que nadie lo haya probado. Hasta que `linux/build.sh` los valide, `tauri.linux.conf.json` deja `targets: ["appimage"]`, aunque ya lleva la configuración de los dos paquetes (sección `utils`, metadatos AppStream). |
| Comprobación de humo | Que compile no significa que arranque. |
| `release\NO-PUBLICAR.txt` mientras corre | Desde que prepara `release\` hasta que termina, la build deja el aviso «Build en curso» y solo lo quita si todo salió en verde (si no, lo cambia por la lista de lo pendiente). Una build cortada a mitad, como la 52 cuando la VM cayó, dejaba binarios firmados sin validar y sin ninguna marca. `assemble-release.mjs` y `publish-github-release.mjs` se niegan a usar una carpeta con el aviso. El «Resumen de la build» no lista ese aviso en curso (21-12): se escribe justo antes de borrarlo y hacía creer que una build verde estaba marcada como no publicable. |
| Release al día (menú `build-tools/build.ps1`) | Al abrir el menú se compara el paquete más antiguo de `release\` (el manifiesto se vuelve a firmar al final, con el informe) con los archivos de la app (`src`, `src-tauri`, configuración): si hay alguno más nuevo, avisa de que la release es anterior a los cambios y conviene recompilar antes de probarla o publicarla. |
| Espacio libre en la unidad del repositorio (Windows) | Por debajo de 5 GB la build se detiene con un mensaje claro; por debajo de 12 GB avisa. Antes se quedaba sin disco a mitad y fallaba con un `os error 112` que no decía la causa. |
| Pruebas con depuración ligera (Windows) | Durante `npm run check` se compila con `CARGO_PROFILE_DEV_DEBUG=line-tables-only` y `CARGO_INCREMENTAL=0` (salvo que ya vengan definidas): los pánicos siguen dando archivo y línea, y `target\debug` ocupa unos pocos GB en vez de más de 8. |
| Linker, 7-Zip y ffmpeg (Windows) | `rust-lld` solo se usa si hay bibliotecas del SDK y del CRT; si no, se instalan las Build Tools. 7-Zip (solo con `-WebView2 Offline`, para sacar WebView2 del NSIS) y ffmpeg (vídeo del E2E) se instalan al principio si faltan, no a mitad de build. |

---

[← Publicar una release](publicar-una-release.md)
