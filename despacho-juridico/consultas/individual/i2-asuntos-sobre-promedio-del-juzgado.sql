-- Pregunta: ¿Qué asuntos tienen más actuaciones que el promedio de SU PROPIO juzgado?  (subconsulta CORRELACIONADA)
SELECT a.num_expediente, j.nombre AS juzgado, a.total_actuaciones,
       (SELECT ROUND(AVG(b.total_actuaciones), 2) FROM asunto b WHERE b.id_juzgado = a.id_juzgado) AS promedio_juzgado
  FROM asunto a JOIN juzgado j ON j.id_juzgado = a.id_juzgado
 WHERE a.total_actuaciones > (SELECT AVG(b.total_actuaciones) FROM asunto b WHERE b.id_juzgado = a.id_juzgado)
 ORDER BY a.total_actuaciones DESC, a.num_expediente
 LIMIT 15;
