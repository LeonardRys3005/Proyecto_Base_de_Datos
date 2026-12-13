-- Tema: Reunión de una tabla consigo misma
-- Pregunta: ¿Qué pares de abogados han coincidido en 3 asuntos o más?
-- Correcta porque: participacion se une consigo misma por asunto; p1.cedula < p2.cedula evita el par repetido (A,B)/(B,A) y el par de uno consigo mismo.

SELECT a1.nombre AS abogado_1, a2.nombre AS abogado_2, COUNT(DISTINCT p1.id_asunto) AS asuntos_juntos
  FROM participacion p1
  JOIN participacion p2 ON p2.id_asunto = p1.id_asunto AND p1.cedula < p2.cedula
  JOIN abogado a1 ON a1.cedula = p1.cedula
  JOIN abogado a2 ON a2.cedula = p2.cedula
 GROUP BY a1.nombre, a2.nombre, p1.cedula, p2.cedula
HAVING COUNT(DISTINCT p1.id_asunto) >= 3
 ORDER BY asuntos_juntos DESC, abogado_1, abogado_2;
