# Práctica 9-12 · Ejercicio 3.3 · EXPLAIN ANALYZE con y sin índice (≥ 100,000 renglones)

Script: `tests/08-rendimiento.sql`, sobre la copia `despacho_pruebas`. Salida completa: `evidencias/08-rendimiento.txt`. Los tiempos cambian un poco en cada corrida; lo que se mantiene es el **plan**.

**Escenario.** El despacho registra cada consulta que un abogado hace al expediente electrónico: `consulta_expediente(id_consulta, id_asunto, cedula, momento)`, **200,000 renglones** (se crea en el script).
**Pregunta.** ¿Cuántas consultas hizo un abogado en marzo de 2025?

| | Plan | Renglones leídos | Tiempo (esta corrida) |
|---|---|---|---|
| **Sin índice** | `Parallel Seq Scan on consulta_expediente` con `Rows Removed by Filter: 99900` por cada uno de los 2 procesos | los 200,000 | ≈ 19-22 ms |
| **Con índice** `(cedula, momento)` | `Bitmap Index Scan on ix_consulta_cedula_momento` + `Bitmap Heap Scan` | 200 (los que cumplen) | ≈ 0.3-0.4 ms |
| Consulta poco selectiva (`momento >= '2024-01-01'`, casi todo) | `Parallel Seq Scan` **aunque haya índice** | los 200,000 | ≈ 17-19 ms |

**Lectura.** Con el índice compuesto el gestor va directo a la zona del abogado y del rango de fechas (primero igualdad en `cedula`, después rango en `momento`: ese orden importa) y lee **200 filas en vez de 200,000**: unas 50 a 60 veces más rápido. En el tercer caso el índice no se usa porque casi todo el contenido cumple la condición; leer la tabla completa en orden es más barato que saltar por el índice 200,000 veces. Un índice no es siempre mejor: también se paga en espacio y en cada `INSERT`.

## COPY contra INSERT (Práctica 4, ejercicio 1.4, punto 6)

`tests/comparar_carga.py` carga 20,000 renglones de las dos formas en una tabla temporal: un `INSERT` por renglón ≈ 1.2 s contra `COPY` ≈ 0.008 s (**≈ 150 veces más rápido**; `evidencias/08b-copy-vs-insert.txt`). Por eso `poblar.sql` usa `\copy` a una tabla de paso y luego un solo `INSERT ... SELECT`.
