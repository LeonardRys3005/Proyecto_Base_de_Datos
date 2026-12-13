# Práctica 5 · Ejercicio 2.3 · Pruebas de integridad referencial

Script: `tests/02-referencial.sql` (cada prueba que modifica datos corre en una transacción y termina en `ROLLBACK`). Salida: `evidencias/02-referencial.txt`. Las acciones elegidas y su justificación están en `referencias.md`.

## 1. Una prueba por acción usada

| Acción | Sentencia | Antes | Después |
|---|---|---|---|
| **ON DELETE CASCADE** | `DELETE FROM asunto WHERE id_asunto = 5` | asunto 1, intervención 2, participación 2, actuación 6, término 3, audiencia 0 | todo en **0**: el borrado arrastró a toda su descendencia |
| **ON DELETE RESTRICT** | `DELETE FROM juzgado WHERE id_juzgado = 1` (tiene 10 asuntos) | 10 asuntos | rechazado: `violates foreign key constraint "fk_asunto_juzgado" on table "asunto"` |
| RESTRICT (abogado) | `DELETE FROM abogado` de uno que participa | — | rechazado: `fk_participacion_abogado` |
| RESTRICT (parte) | `DELETE FROM parte` de una que interviene | — | rechazado: `fk_intervencion_parte` |
| **NO ACTION** | quitar una `participacion` que tiene audiencias | — | rechazado: `fk_audiencia_participacion` |
| **ON UPDATE CASCADE** | `UPDATE juzgado SET id_juzgado = 1000 WHERE id_juzgado = 2` | 9 asuntos con juzgado 2, 0 con 1000 | 0 con juzgado 2, **9 con 1000**: los hijos siguieron a la clave |

## 2. INSERT con clave foránea inexistente

```sql
INSERT INTO actuacion (id_asunto, no_actuacion, fecha, tipo) VALUES (999999, 1, DATE '2026-01-05', 'demanda');
-- ERROR: insert or update on table "actuacion" violates foreign key constraint "fk_actuacion_asunto"
```

## 3. Orden de carga

Una hija antes que su padre se rechaza (el mismo error `23503`; la prueba lo muestra con `audiencia`). Por eso `db/poblar/poblar.sql` carga en este orden: `juzgado, abogado, rol, parte, persona_fisica, persona_moral, telefono_parte, correo_parte, asunto, juicio_civil, juicio_familiar, intervencion, participacion, actuacion, termino, audiencia`: primero lo que no depende de nada, y la tabla `audiencia` al final porque depende de `asunto` y de `participacion`. Todo va en una sola transacción: si algo falla, no queda nada a medias.

## 4. Comprobaciones que deben salir vacías o en cero (ambas bases)

**Proyecto propio** (`evidencias/02-referencial.txt`): las 16 claves foráneas con **0 huérfanos** (consulta generada desde `pg_constraint`, una por restricción); cero duplicados en CURP, RFC, `(cedula, fecha, hora)` y `(id_juzgado, num_expediente)`; cero nulos en columnas obligatorias.

**Almacén asignado** (`asignado/integridad-almacen.sql`, resultados en `asignado/README.md`): 0 hechos huérfanos en las 4 claves foráneas y 0 nulos en las claves de `fact_consumo_agua`.
