-- Tema: GROUP BY de dos columnas
-- Pregunta: ¿Cuántos asuntos hay por materia y por estado?
-- Correcta porque: La suma de la columna n debe dar 260, el total de asuntos: cada asunto cae en exactamente un grupo.

SELECT materia, estado, COUNT(*) AS n
  FROM asunto
 GROUP BY materia, estado
 ORDER BY materia, estado;
