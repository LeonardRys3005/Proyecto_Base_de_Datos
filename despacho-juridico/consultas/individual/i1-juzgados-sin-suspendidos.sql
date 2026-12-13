-- Pregunta: ¿Qué juzgados no tienen ningún asunto suspendido?  (reunión externa izquierda + IS NULL)
SELECT j.id_juzgado, j.nombre, j.alcaldia
  FROM juzgado j
  LEFT JOIN asunto a ON a.id_juzgado = j.id_juzgado AND a.estado = 'suspendido'
 WHERE a.id_asunto IS NULL
 ORDER BY j.nombre;
