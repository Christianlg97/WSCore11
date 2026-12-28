# WTerminal · Restablecer

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Guía de uso](../README.md) › [Configuración](README.md)

## 2. Restablecer

«Restablecer», al pie de Ajustes, abre un diálogo para elegir qué vuelve a
su valor de fábrica.

Antes, un clic lo devolvía todo sin preguntar. El 13-11 eso devolvió la carpeta propia a la de
fábrica y dejó sin `PYTHONUSERBASE` a aider, llm e IPython.

- **Qué se elige:** casillas por pestaña
  y por apartado, 18 en total. Cada apartado dice qué hace y su riesgo:
  - «Solo el aspecto»;
  - «Cambia cómo funciona»;
  - «Borra cosas tuyas»: los temas propios, los atajos, los alias y la
    carpeta propia.
- **Nada viene marcado**, el foco va a «Cancelar», y si se marca algo de lo que
  borra cosas tuyas, el diálogo lo resume en rojo antes de confirmar.
- **Qué hace:** `settings_reset` recibe las preferencias de esos apartados y
  solo devuelve a fábrica esas (`reset_patch`).
- **El reparto** está en `src/lib/settings-reset.ts`, y una prueba exige que
  cada preferencia de `default_settings.toml` esté en exactamente un apartado:
  una preferencia nueva no puede quedarse fuera.
- **Los perfiles portables** (17-11): arriba de las casillas, el diálogo dice
  cuántos hay y en qué carpeta, que restablecer no los toca, y ofrece «Guardar
  perfil ahora» antes de confirmar ([Perfiles portables](../perfiles-y-plugins/perfiles-portables.md#1-perfiles-portables)).

---

[← Dónde se guarda](donde-se-guarda.md) · [Buscar un ajuste →](buscar-un-ajuste.md)
