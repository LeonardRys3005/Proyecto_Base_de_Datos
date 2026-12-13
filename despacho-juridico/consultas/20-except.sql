-- Tema: EXCEPT
-- Pregunta: ¿Qué asuntos activos no tienen audiencias posteriores al 11 de diciembre de 2026?
-- Correcta porque: Todos los activos menos los que sí tienen una audiencia futura; EXCEPT conserva lo que está en la primera rama y no en la segunda.

SELECT id_asunto FROM asunto WHERE estado = 'activo'
EXCEPT
SELECT id_asunto FROM audiencia WHERE fecha > DATE '2026-12-11'
 ORDER BY 1;
