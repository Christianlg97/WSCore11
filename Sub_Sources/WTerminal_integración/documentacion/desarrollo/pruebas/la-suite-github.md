# WTerminal · La suite GitHub

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Pruebas](README.md)

## La suite GitHub

GitHub ejecuta sus comprobaciones cada vez que se sube un commit a `main` o se
abre una pull request. Esta suite hace **lo mismo en el PC, antes del commit**:
los flujos de `.github/workflows/ci.yml` solo eligen el equipo y llaman a
`scripts/github-suite.mjs`, así que hay una sola lista de pasos para los dos
sitios. El recorrido está en
[su diagrama](../../arquitectura/diagramas/github-al-subir-un-commit.md).

### Usarla antes de un commit

```powershell
npm run ci:github
```

Acaba con una tabla y una frase: «Pasaría en GitHub» o «NO pasaría en GitHub»,
con los pasos que fallan. No hace commit, no sube nada y no toca el índice de
Git. También está en los menús de pruebas: la opción 12 de
`build-tools/build.ps1` y la 8 de `build-tools/build.sh`.

Las builds de release de Windows (`-ReleaseValidation`, `-QuickValidation` y
`build-stages.ps1`) pasan antes de compilar los trabajos de Windows. Se quitan
con `-NoGitHubSuite`, y `-GitHubSuite` los añade a cualquier otra build.

| Orden | Para qué |
|---|---|
| `npm run ci:github` | Todos los trabajos |
| `npm run ci:github -- --list` | Trabajos y pasos, sin ejecutar nada |
| `npm run ci:github -- --job quality` | Solo un trabajo, o varios separados por comas |
| `npm run ci:github -- --no-linux` | Solo los trabajos de Windows, sin WSL: lo que pasan las builds |
| `npm run ci:github -- --prepare` | Crear o poner al día la Ubuntu de pruebas |
| `npm run ci:github -- --here` | Sin copia limpia ni Ubuntu: lo que usa GitHub |
| `npm run ci:github -- --checks` | Todo `check:local` en paralelo, sin parar en el primer fallo |

### Qué prueba

| Trabajo | Dónde | Qué hace |
|---|---|---|
| `quality` | Linux | `npm audit`, las comprobaciones locales, formato, clippy, pruebas de Rust, vulnerabilidades (`cargo audit`), licencias y orígenes (`cargo deny`) |
| `windows-rust` | Windows | clippy y pruebas de Rust del código que solo se compila en Windows |
| `toolbar-layout` | Los dos | La barra superior en todos los anchos, idiomas y opciones |
| `shell-policy` | Linux (y Windows en local) | `shellcheck`, `gitleaks` y la seguridad de los flujos |
| `linux-build` | Linux | Compila la AppImage de verdad |

- Un paso que falla no esconde los demás: se hacen todos y un solo commit
  enseña todos los errores. Solo se para lo que depende de un paso
  imprescindible, como `npm ci`.
- `linux-build` no espera a `quality`. Cuando esperaba, cualquier fallo de
  calidad la omitía y no se sabía si Linux seguía compilando.
- Las herramientas llevan versión y huella SHA-256 fijas en `TOOLS`. Con «la
  última», una regla nueva tumbaba un commit que no había tocado nada de eso.

### Por qué se parece a GitHub

- Prueba una **copia limpia de lo que entraría en el commit**: lo que Git
  ignora no está, igual que en GitHub.
- En Windows usa un perfil de usuario vacío y un `PATH` mínimo, con el Node de
  GitHub (22.12.0) y no el del equipo.
- En Windows se ejecuta **como administrador** y con el nombre corto de la
  carpeta temporal (`C:\Users\RUNNER~1\…`), como los equipos de GitHub: hay
  pruebas que solo fallan así. Pide permiso una vez y abre una ventana
  minimizada; sin permiso sigue sin él y la tabla lo dice.
- Lo de Linux corre en una Ubuntu de WSL aparte, `WTerminal-CI`, sin el `PATH`
  ni los discos de Windows. No usa ni cambia las demás distribuciones. Se crea
  sola la primera vez; se quita con `wsl --unregister WTerminal-CI`.
- Lo compilado se conserva de una vez a otra; el resto se rehace.

`WTERMINAL_CI_LOCATION` elige la carpeta de esa Ubuntu al crearla y
`WTERMINAL_CI_DIR` la de la copia de Windows (por defecto,
`artifacts/github-suite`). Los registros de cada paso quedan en `registros/` y
la tabla en `resumen.md`.

### Lo que no puede adelantar

- CodeQL, Dependency Review y Scorecard: solo existen en GitHub.
- Una caída de red de sus servidores o una imagen de equipo cambiada por GitHub.
- Una vulnerabilidad publicada después de la pasada.

### Qué deja en GitHub

Cada paso que falla escribe una anotación con el final de su registro, que se
lee en la portada del commit, y cada trabajo deja la tabla en su resumen. Los
registros y la AppImage se guardan 14 días como artefactos. Un commit nuevo en
la misma rama cancela las pruebas del anterior.

### Variables, secretos y entorno

Las pruebas de un commit no usan ningún secreto. Los necesita
`release.yml`, y se configuran a mano en GitHub (**Settings**):

| Nombre | Dónde |
|---|---|
| `LTERMINAL_UPDATE_PUBLIC_KEY`, `LTERMINAL_SSH_UPDATE_PUBLIC_KEY`, `LTERMINAL_SSH_SIGNING_IDENTITY` | Variables del repositorio: no son secretas. Si siguen como secretos, también valen |
| `LTERMINAL_SIGNING_PRIVATE_KEY`, `LTERMINAL_SSH_SIGNING_PRIVATE_KEY` | Secretos del entorno `release` |

El entorno `release` permite exigir una aprobación antes de firmar. Ver
[Seguridad de las releases](../compilacion-y-distribucion/seguridad-de-las-releases.md).

### Añadir una comprobación

Se añade en `JOBS`, dentro de `scripts/github-suite.mjs`, y llega a los dos
sitios. `npm run test:github-suite` comprueba la suite sin ejecutar sus
trabajos, y `npm run check:github-security`, que los flujos la usan.

---

[← La integración con Windows](la-integracion-con-windows.md)
