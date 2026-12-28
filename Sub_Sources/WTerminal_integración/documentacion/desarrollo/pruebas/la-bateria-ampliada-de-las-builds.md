# WTerminal · La batería ampliada de las builds

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Pruebas](README.md)

## 4. La batería ampliada de las builds

### 4.1 Cuándo corre y cómo se omite

La build Linux ejecuta por defecto la batería ampliada. Además del smoke test
de ventana/frontend/PTY, comprueba shells y herramientas instaladas y ejecuta
E2E con `tauri-driver`; si falta una precondición, el AppImage se publica y el
build informa el diagnóstico al final con código 1. Se puede omitir con `linux/build.sh --no-extended-tests` o
`windows/build.ps1 -NoExtendedTests`; en Windows `-FullTests` la selecciona
explícitamente. La falta del driver E2E se registra como diagnóstico y no
oculta el artefacto ya generado.

### 4.2 Qué recorre el smoke

El smoke recorre
Ajustes, Biblioteca, Proyectos, Entorno y dependencias, acordeones, explorador
y menú contextual, comandos internos, respuesta de la shell, división y
varios tamaños de ventana. También ejecuta los atajos globales de nueva pestaña,
navegación entre pestañas, división y explorador, conservando capturas antes y
después. Repite refrescos de entornos, clics de
división y aperturas de paneles para detectar carreras y estados residuales.
En los acordeones exclusivos, la otra lista se cierra en el evento `toggle` de
`<details>`, que el navegador despacha después del clic. Por eso la prueba
espera hasta 3 s a que quede una sola abierta antes de contar. Contando justo
tras el clic vio 2 con el equipo cargado (build 89, 29-11).

### 4.3 El informe y sus fases

El informe JSON se vuelve a validar al terminar y debe contener catorce fases,
incluido el arrastre real de ratón y la matriz de shells con comandos en PTY y
restauración de la shell inicial, las salidas simuladas de actualización y evidencias de menú contextual,
grupos/submenús de dependencias y la matriz responsive con dos paneles y el
explorador visible y oculto. Una ventana que solo arranca y se cierra ya no
puede contarse como E2E superado.

### 4.4 Cobertura de WSL

En Windows, el evento `wsl-distro-selector-coverage` exige que cada distro
instalada (`wsl:<distro>`) se haya probado; su `testedIds` lleva solo las
distros, en su orden, y las variantes de shell de cada una (`wsl:Ubuntu:sh`) van
aparte en `shellVariantIds`, para que probarlas no descuadre la cobertura.

### 4.5 Validación cruzada: Wine, WSLg y WSL1

La ruta Linux→Windows repite el arranque Wine con prefijos independientes; la
ruta Windows→Linux repite el mismo build y E2E dentro de WSLg.
Si la distribución instalada es WSL1, no hay WSLg ni un compositor Linux: se
pueden ejecutar la build, los scripts y la matriz de shells, pero la fase
gráfica completa del AppImage queda condicionada al driver WebKitGTK/X11 y a
que el empaquetador `linuxdeploy` termine sobre `/mnt/c`. El informe conserva
esa limitación como diagnóstico y no la cuenta como una E2E gráfica Linux
aprobada.

---

[← Auditoría de release y comportamiento observable](auditoria-de-release-y-comportamiento-observable.md) · [La IA en las pruebas →](la-ia-en-las-pruebas.md)
