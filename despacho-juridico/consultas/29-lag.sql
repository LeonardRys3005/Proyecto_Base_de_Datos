-- Tema: Ventana con LAG
-- Pregunta: ¿Cuántos días pasan en promedio entre una actuación y la siguiente, por materia?
-- Correcta porque: LAG toma la fecha de la actuación anterior del mismo asunto; la primera de cada asunto da NULL y AVG la ignora.

WITH d AS (
  SELECT id_asunto, fecha - LAG(fecha) OVER (PARTITION BY id_asunto ORDER BY no_actuacion) AS dias
    FROM actuacion)
SELECT a.materia, COUNT(d.dias) AS intervalos, ROUND(AVG(d.dias), 1) AS dias_promedio
  FROM d JOIN asunto a ON a.id_asunto = d.id_asunto
 GROUP BY a.materia
 ORDER BY a.materia;
