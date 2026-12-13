# Trabajo por integrante

**Nombre:** [TU NOMBRE]  ·  **Grupo:** [TU GRUPO]  ·  Proyecto: despacho jurídico (trabajo individual, sin equipo)

> Estos borradores son un punto de partida. La práctica advierte que **se pregunta en clase y se pide modificar una consulta en el momento**: léelos, córrelos y reescribe las explicaciones con tus palabras.

## Prácticas 9-12 · Tres consultas propias

Archivos en `consultas/individual/`. Correr: `psql -f consultas/individual/iN-....sql`.

1. **Reunión externa.** ¿Qué juzgados no tienen ningún asunto suspendido? `LEFT JOIN ... AND estado='suspendido' WHERE a.id_asunto IS NULL`. Resultado: 5 juzgados (2.º y 3.º Civil, 4.º, 5.º y 9.º Familiar). La condición `estado='suspendido'` va en el `ON`, no en el `WHERE`, para no perder a los juzgados sin asuntos suspendidos.
2. **Correlacionada.** ¿Qué asuntos tienen más actuaciones que el promedio de su propio juzgado? La subconsulta usa `b.id_juzgado = a.id_juzgado`, así que se vuelve a calcular el promedio para cada juzgado.
3. **División.** ¿Qué clientes han tenido asuntos civiles **y** familiares? «Para todas las materias existe un asunto del cliente»: `NOT EXISTS (materia sin asunto del cliente)`. Resultado: 35 clientes.

**Modificaciones típicas que te pueden pedir en clase:** (a) en la 1, cambiar `'suspendido'` por `'archivado'`; (b) en la 2, comparar contra el **máximo** o el promedio de la **materia**; (c) en la 3, pedir los clientes que tuvieron asuntos en **todos** los estados.

## Explicación de un disparador (con mis palabras)

Ver `disparadores-y-procedimientos.md`, sección «Explicación del disparador 1» (término que no puede vencer antes que su actuación). Prepárate para contestar: ¿por qué BEFORE y no AFTER?, ¿por qué disparador y no `CHECK`?, ¿qué pasa con un `UPDATE` de la fecha?

## Prácticas 6-8 · Tres consultas propias en álgebra (una con división o reunión externa)

Elige tres de `algebra/algebra.md` que **no** repitan las del equipo (como eres único integrante, usa las 3 siguientes distintas de las que presentes en clase): la 10 (reunión externa), la 13 (división) y la 9 (reunión theta). Cada una ya trae pregunta, álgebra, SQL y resultado; falta tu **captura de RelaX con el árbol**. Además, explica con tus palabras la descomposición de `audiencia_plana` (`normalizacion/normalizacion.md`).

## Práctica 5 · Ejercicio 2.6 · Cambiar una acción referencial

Relación elegida: `fk_asunto_juzgado` (de `RESTRICT` a `CASCADE`). En una copia:

```sql
CREATE DATABASE despacho_individual TEMPLATE despacho;
\c despacho_individual
ALTER TABLE asunto DROP CONSTRAINT fk_asunto_juzgado;
ALTER TABLE asunto ADD CONSTRAINT fk_asunto_juzgado FOREIGN KEY (id_juzgado)
      REFERENCES juzgado (id_juzgado) ON DELETE CASCADE ON UPDATE CASCADE;
SELECT (SELECT count(*) FROM asunto WHERE id_juzgado = 1) AS asuntos, (SELECT count(*) FROM actuacion WHERE id_asunto IN (SELECT id_asunto FROM asunto WHERE id_juzgado = 1)) AS actuaciones;
BEGIN; DELETE FROM juzgado WHERE id_juzgado = 1;
SELECT count(*) FROM asunto WHERE id_juzgado = 1;   -- 0
ROLLBACK;
```

**Qué cambia:** con `RESTRICT`, borrar un juzgado con 10 asuntos se rechaza; con `CASCADE`, se borran en silencio los 10 asuntos con todas sus actuaciones, términos, audiencias y participaciones. **Qué se pierde:** la historia jurídica completa. **Cuál es la correcta:** `RESTRICT`. Un juzgado no desaparece mientras haya expedientes; la baja se maneja con un estado, no con un `DELETE`. (Corre el bloque, anota los conteos reales y pégalos aquí.)
