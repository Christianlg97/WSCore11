# `src/lib/profile-parts.ts`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `src/lib/profile-parts.ts`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Perfiles por partes (20-12): `PROFILE_PARTS` (igual que el backend), `profileParts`, `withProfilePart` (nunca deja ninguna), `settingsGroupsFromKeys`/`settingsKeysForGroups` (apartados de «Restablecer» ↔ `profileSettingsKeys`) y `partCount`. Puro.

**Lo que dice el propio archivo:**

> Qué guarda un perfil portable, por partes (20-12, Romen: «modularizar los
> perfiles… que el usuario elija qué guardará: ajustes (global o de forma
> más concreta), programas (ofreciendo autoinstalar todos los programas que
> ya tenías instalados), proyectos (GitHub), biblioteca (scripts)»).
>
> La misma lista está en `app/profile_parts.rs` (`PROFILE_PARTS`) y
> `test-frontend-logic` comprueba que coinciden. Los apartados de ajustes son
> los del diálogo de «Restablecer» (`settings-reset.ts`): elegir unos guarda
> sus claves en `profileSettingsKeys`; ninguno elegido («todos») lo deja vacío,
> y así entran también los ajustes de versiones futuras.

*TypeScript · 77 líneas*

## Lo que expone

| Nombre | Tipo | Qué hace |
|---|---|---|
| `PROFILE_PARTS` | constante | — |
| `ProfilePart` | tipo | — |
| `PROFILE_PARTS_DEFAULT` | constante | — |
| `PROFILE_PART_LABELS` | constante | Nombre y explicación de cada parte (`profile.part.<id>` y `…Hint`). |
| `profileParts` | función | Las partes del ajuste, en orden. Sin ninguna válida, todas (como el backend). |
| `withProfilePart` | función | El ajuste con una parte puesta o quitada. La última no se quita: un perfil sin nada no sirve. |
| `settingsGroupsFromKeys` | función | Los apartados de ajustes cuyas claves están todas en `keys`. Con `keys` vacío no hay ninguno: se guardan todos. |
| `settingsKeysForGroups` | función | `profileSettingsKeys` para unos apartados (vacío = todos los ajustes). |
| `partCount` | función | Lo que dice el resumen de un perfil para cada parte. |

## Relaciones

**Usa:** [`src/lib/settings-reset.ts`](settings-reset.ts.md)

**Lo usan:** [`scripts/test-frontend-logic.mjs`](../../scripts/test-frontend-logic.mjs.md), [`src/components/ProfileImport.svelte`](../components/ProfileImport.svelte.md), [`src/components/SettingsPanel.svelte`](../components/SettingsPanel.svelte.md)
