# WTerminal · Los tests de Rust

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Desarrollo](../README.md) › [Pruebas](README.md)

## 1. Los tests de Rust

Los tests viven junto al módulo que prueban, en su `mod tests`. Están escritos
en español y sus nombres son frases que dicen qué garantiza cada uno, no qué
función llaman:

```rust
fn instalar_y_actualizar_nunca_se_ofrecen_a_la_vez_para_la_misma_herramienta()
fn el_archivo_descargado_no_puede_acabar_junto_al_ejecutable()
fn con_hipervisor_en_marcha_no_se_manda_a_nadie_a_la_bios()
```

Varios documentan un fallo real que se encontró probando contra el sistema, para
que no vuelva. No dependen de lo que haya instalado en la máquina: lo que
consulta al sistema se inyecta para poder simularlo.

---

[Lo que tiene que pasar antes de compilar →](lo-que-tiene-que-pasar-antes-de-compilar.md)
