-- Tema: Proyección con DISTINCT
-- Pregunta: ¿Qué especialidades distintas tienen los abogados del despacho?
-- Correcta porque: DISTINCT elimina repetidos y la condición IS NOT NULL descarta a quienes no declararon especialidad; hay 4 valores posibles en el generador.

SELECT DISTINCT especialidad
  FROM abogado
 WHERE especialidad IS NOT NULL
 ORDER BY especialidad;
