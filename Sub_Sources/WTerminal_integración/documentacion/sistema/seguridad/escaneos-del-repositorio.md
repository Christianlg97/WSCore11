# WTerminal · Escaneos del repositorio

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Sistema e integración](../README.md) › [Seguridad](README.md)

## 6. Escaneos del repositorio

### 6.1 Código y workflows

Los workflows de GitHub Actions separan las comprobaciones por superficie:
CodeQL analiza el código Rust, TypeScript/JavaScript y los workflows; Gitleaks
busca secretos en todo el historial; `actionlint` y zizmor revisan sintaxis y
seguridad de Actions. `.gitleaks.toml` exceptúa solo cuatro claves inventadas
de las pruebas.

Todo salvo CodeQL se ensaya antes del commit con `npm run ci:github`, con las
mismas versiones: ver [La suite GitHub](../../desarrollo/pruebas/la-suite-github.md).

### 6.2 El preflight local

Comprueba que cada acción esté fijada a un SHA, que checkout no conserve
credenciales, que los permisos de publicación sean mínimos y que no se restaure
caché en la publicación.

- `npm run check:github-security` ejecuta estas reglas y vuelve a lanzar
  `actionlint`/zizmor si están instalados; las builds rápidas mantienen esta
  comprobación aunque se omita el resto de tests. Los dos están en el
  catálogo de «Entorno y dependencias» (herramientas: «actionlint · workflows
  de GitHub», WinGet `rhysd.actionlint`, la misma 1.7.12 que fija CI, y
  «zizmor · seguridad de GitHub Actions», WinGet `zizmor.zizmor`); instalados
  desde ahí, `npm run check` los pasa también en local (06-12).
- Es de solo lectura: no reescribe workflows ni cierra avisos remotos. Tras
  corregirlos, la ejecución de CI vuelve a analizar y subir SARIF, y GitHub
  actualiza el estado de Code Scanning.
- Define `LTERMINAL_REQUIRE_GITHUB_SECURITY_TOOLS=1` para hacer fallar también
  el control local si falta alguno de esos dos escáneres.

### 6.3 Dependencias

- CI ejecuta `npm audit`, `cargo audit` y `cargo deny`. El 29-11 `npm audit`
  dio dos avisos altos: vite ≤ 6.4.3 (launch-editor y `server.fs.allow`) y
  source-map-js ≤ 1.2.1. `npm audit fix`, dentro de los rangos de
  `package.json`, los dejó en vite 6.4.6 y source-map-js 1.2.4: solo cambió
  `package-lock.json` y quedan 0 avisos.
- El 28-12 `cargo audit` dio 20 vulnerabilidades en `src-tauri/Cargo.lock`;
  las quitó actualizar las dependencias dentro de sus rangos. `chrono`, sin
  mantenimiento, se cambió por `jiff`.
- Dependency Review compara los cambios de dependencias de cada PR con el aviso
  de vulnerabilidades y la política de licencias.
- Dependabot agrupa actualizaciones minor/patch por ecosistema y aplica un
  periodo explícito de siete días antes de las actualizaciones de versión; las
  versiones major quedan separadas para poder revisarlas antes de integrarlas.
- Los binarios ConPTY ya no se versionan: las builds obtienen la pareja desde el
  paquete de Microsoft fijado y verifican su SHA-512 de NuGet, los miembros ZIP
  y los CRC antes de instalarlos.

### 6.4 OpenSSF

OpenSSF Scorecard revisa semanalmente las prácticas de seguridad del
repositorio. El workflow da al análisis permisos de lectura para consultar
commits, issues, pull requests y checks; conserva el SARIF cinco días para
diagnosticar fallos y publica los resultados en Code Scanning.

- Los avisos de `Code-Review`, `Branch-Protection` y `Maintained` dependen
  también de la actividad y de reglas configuradas en GitHub, no solo del
  workflow. `Maintained` depende de actividad real sostenida y no se puede
  corregir con un cambio de configuración.
- La evaluación OpenSSF Best Practices es una autoevaluación externa: no se
  marcará como aprobada ni se añadirá un distintivo hasta completar sus
  preguntas con evidencia.

### 6.5 Licencia

El proyecto publica la licencia AGPL-3.0-only en `LICENSE` y en los metadatos
de paquete (`check:metadata` y `check:github-security` comprueban que el texto
y los manifiestos coinciden). `License` se publica como AGPL-3.0-only y los
notices de Microsoft se incluyen en los paquetes.

---

[← Claves, secretos y la IA](claves-secretos-y-la-ia.md) · [Riesgos conocidos y lo descartado →](riesgos-conocidos-y-lo-descartado.md)
