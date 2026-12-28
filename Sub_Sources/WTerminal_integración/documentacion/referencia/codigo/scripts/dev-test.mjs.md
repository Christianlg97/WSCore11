# `scripts/dev-test.mjs`

[Documentación](../../../README.md) › [Referencia del código](../README.md) › `scripts/dev-test.mjs`

**Qué es** (del [mapa del código](../../../arquitectura/mapa-del-codigo/README.md)): `npm run dev:test`: compila con el perfil `fast` (release sin LTO e incremental) y ejecuta solo los escenarios, la matriz limitada, los tests de Rust o los scripts pedidos, con vídeo y repeticiones si se piden; firma lo que compila y resume en `artifacts/dev-test/`.

**Lo que dice el propio archivo:**

> Bucle rápido de desarrollo (`npm run dev:test`): compila con el perfil de
> Cargo `fast` (como release, pero sin LTO y con compilación incremental: un
> cambio tarda uno o dos minutos en vez de nueve) y ejecuta solo lo pedido:
> unos escenarios E2E concretos, la matriz de shells limitada a unos entornos,
> tests de Rust filtrados o checks JS sueltos, con vídeo si se pide y
> repitiendo N veces. Lo que compila lleva dentro las claves públicas del
> actualizador y queda firmado en su carpeta de resultados, igual que una
> release. No sustituye a `windows/build.ps1 -ReleaseValidation`: el binario
> `fast` no se publica.
>
>   npm run dev:test -- --only resize-type --repeat 3
>   npm run dev:test -- --matrix lang:haskell,lang:scala --build none
>   npm run dev:test -- --only shell-assist --video
>   npm run dev:test -- --rust wsl::tests --js test:frontend-logic

*JavaScript (Node) · 404 líneas · lo ejecuta `npm run dev:test`*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `parseDevTestArgs` | función | — |
| `defaultKeysDir` | función | La carpeta que recuerda `windows/build.ps1` o, si no hay, la habitual. |
| `findSigningKeys` | función | Ruta de cada clave, en la carpeta o en su `.ssh`; la que falta no aparece. |
| `trustEnv` | función | Las claves públicas forman parte del ejecutable (`updater/security.rs`), así que compilar con ellas es lo que hace que el binario sea como el publicado. La privada no se pasa aquí: la compilación no la necesita. |
| `prepareSigning` | función | Decide si esta tanda firma y con qué claves, antes de compilar nada. |
| `signBinary` | función | Firma el binario como una release: manifiesto, Ed25519 y SSHSIG verificadas. |
| `resolveScenarios` | función | Cada id pedido con la suite que lo contiene; el primero que aparezca. |
| `binaryFor` | función | El binario que deja cada tipo de build (Tauri usa la carpeta del perfil). |
| `freeGb` | función | GB libres en la unidad de `path`, o `null` si no se puede medir. |
| `roomyBase` | función | La misma regla que `windows/build.ps1` (23-11): si la unidad del temporal no llega a los 5 GB que piden las capturas y el vídeo y la de `target` va sobrada (10 GB o más), los resultados y el temporal de esta ejecución van junto a `target`. 25-11: la auditoría del catálogo dejó C: a 0 MB con sus 1,8 GB de capturas y no pudo escribir su informe. Devuelve la carpeta base o `null` si no hace falta. |
| `run` | función | — |

## Relaciones

**Usa:** [`tests/e2e/run-scenario.mjs`](../tests/e2e/run-scenario.mjs.md), [`tests/e2e/suites.mjs`](../tests/e2e/suites.mjs.md)

**Lo usan:** [`scripts/assemble-release.mjs`](assemble-release.mjs.md), [`scripts/publish-github-release.mjs`](publish-github-release.mjs.md), [`scripts/sign-build.mjs`](sign-build.mjs.md), [`scripts/test-dev-test.mjs`](test-dev-test.mjs.md)
