-- Tema: Reunión externa derecha
-- Pregunta: ¿Cuántos asuntos activos tiene cada juzgado, incluyendo los que tienen cero?
-- Correcta porque: La condición estado='activo' va en el ON y no en el WHERE: si estuviera en el WHERE descartaría a los juzgados con cero asuntos activos.

SELECT j.nombre, COUNT(a.id_asunto) AS activos
  FROM asunto a
 RIGHT JOIN juzgado j ON j.id_juzgado = a.id_juzgado AND a.estado = 'activo'
 GROUP BY j.id_juzgado, j.nombre
 ORDER BY activos, j.nombre;
