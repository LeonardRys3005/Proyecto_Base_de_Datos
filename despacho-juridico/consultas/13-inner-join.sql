-- Tema: Reunión interna
-- Pregunta: ¿En qué juzgado y alcaldía se tramita cada uno de los 15 asuntos más antiguos?
-- Correcta porque: INNER JOIN por la clave foránea; como id_juzgado es NOT NULL, ningún asunto se pierde en la reunión.

SELECT a.num_expediente, a.fecha_inicio, j.nombre AS juzgado, j.alcaldia
  FROM asunto a
  JOIN juzgado j ON j.id_juzgado = a.id_juzgado
 ORDER BY a.fecha_inicio, a.id_asunto
 LIMIT 15;
