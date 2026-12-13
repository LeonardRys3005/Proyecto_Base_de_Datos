-- Tema: GROUP BY con JOIN y HAVING
-- Pregunta: ¿Qué juzgados con al menos 10 asuntos tienen más actuaciones por asunto en promedio?
-- Correcta porque: Se agrupa por juzgado, se descartan los de menos de 10 asuntos y se ordena por el promedio del dato derivado total_actuaciones.

SELECT j.nombre, COUNT(*) AS asuntos, ROUND(AVG(a.total_actuaciones), 2) AS actuaciones_promedio
  FROM asunto a
  JOIN juzgado j ON j.id_juzgado = a.id_juzgado
 GROUP BY j.id_juzgado, j.nombre
HAVING COUNT(*) >= 10
 ORDER BY actuaciones_promedio DESC, j.nombre;
