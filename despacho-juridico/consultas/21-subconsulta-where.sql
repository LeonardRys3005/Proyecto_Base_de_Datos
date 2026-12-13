-- Tema: Subconsulta escalar en WHERE
-- Pregunta: ¿Qué juicios civiles reclaman más que el promedio de todos los juicios civiles?
-- Correcta porque: La subconsulta se evalúa una sola vez y devuelve el promedio; la comparación excluye de forma natural a los de monto NULL.

SELECT a.num_expediente, jc.tipo_accion, jc.monto_reclamado
  FROM juicio_civil jc
  JOIN asunto a ON a.id_asunto = jc.id_asunto
 WHERE jc.monto_reclamado > (SELECT AVG(monto_reclamado) FROM juicio_civil)
 ORDER BY jc.monto_reclamado DESC
 LIMIT 15;
