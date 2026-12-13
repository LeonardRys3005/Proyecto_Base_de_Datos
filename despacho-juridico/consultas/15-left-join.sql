-- Tema: Reunión externa izquierda
-- Pregunta: ¿Qué asuntos activos no tienen ninguna audiencia programada?
-- Correcta porque: El LEFT JOIN conserva todos los asuntos activos; los que no encuentran audiencia quedan con NULL, y ese NULL se filtra.

SELECT a.id_asunto, a.num_expediente, a.fecha_inicio
  FROM asunto a
  LEFT JOIN audiencia au ON au.id_asunto = a.id_asunto
 WHERE a.estado = 'activo'
   AND au.id_audiencia IS NULL
 ORDER BY a.id_asunto;
