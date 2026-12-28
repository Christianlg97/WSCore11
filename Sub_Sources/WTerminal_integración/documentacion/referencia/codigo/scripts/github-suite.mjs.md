# `scripts/github-suite.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/github-suite.mjs`

**Lo que dice el propio archivo:**

> La suite «github»: las mismas pruebas que hace GitHub al subir un commit.
> Los flujos de .github/workflows solo eligen el equipo y llaman aquí, así que
> lo que pasa en el PC es lo que pasa allí. En local se prueba una copia limpia
> de lo que entraría en el commit (lo que Git ignora no está), con las
> variables y el PATH de un equipo recién hecho; lo de Linux, en una Ubuntu de
> WSL aparte.
>
>   npm run ci:github                    todo, antes del commit
>   npm run ci:github -- --prepare       deja lista la Ubuntu (una vez)
>   npm run ci:github -- --job quality   solo un trabajo (o varios, con comas)
>   npm run ci:github -- --no-linux      solo lo que se puede hacer en este equipo
>   npm run ci:github -- --list
>   … --here                             aquí mismo, sin copia: lo que usa GitHub
>   … --checks                           todo check:local, sin parar en el primer fallo

*JavaScript (Node) · 482 líneas · lo ejecuta `npm run ci:github`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `NODE` | constante | Versiones fijas, aquí y en GitHub: con «la última», una regla nueva de shellcheck o de clippy tumbaba un commit que no había tocado nada de eso. |
| `RUST` | constante | — |
| `DISTRO` | constante | — |
| `TOOLS` | constante | — |
| `JOBS` | constante | `needed`: si falla, lo demás no puede ejecutarse. Los otros pasos se hacen todos aunque falle uno: un solo commit enseña todos los errores. |
| `parseGithubArgs` | función | — |
| `runJobs` | función | — |
| `summary` | función | — |

## Relaciones

**Lo usan:** [`scripts/test-github-suite.mjs`](test-github-suite.mjs.md), [`scripts/verify-github-security.mjs`](verify-github-security.mjs.md)
