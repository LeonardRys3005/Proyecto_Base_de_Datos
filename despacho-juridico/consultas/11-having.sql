-- Tema: HAVING sobre un agregado
-- Pregunta: ¿Qué abogados participan en 15 asuntos o más?
-- Correcta porque: HAVING filtra grupos ya agregados (WHERE no puede, porque el conteo no existe aún). Se cuenta DISTINCT id_asunto porque un abogado puede tener dos roles en un asunto.

SELECT ab.cedula, ab.nombre, COUNT(DISTINCT p.id_asunto) AS asuntos
  FROM abogado ab
  JOIN participacion p ON p.cedula = ab.cedula
 GROUP BY ab.cedula, ab.nombre
HAVING COUNT(DISTINCT p.id_asunto) >= 15
 ORDER BY asuntos DESC, ab.nombre;
