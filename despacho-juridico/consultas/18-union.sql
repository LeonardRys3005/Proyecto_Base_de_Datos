-- Tema: UNION
-- Pregunta: ¿Qué expedientes requieren atención del 14 al 18 de diciembre de 2026, ya sea por una audiencia o por un término que vence?
-- Correcta porque: UNION elimina los expedientes que aparecen en ambas ramas; las dos ramas devuelven una sola columna del mismo tipo (compatibilidad de unión).

SELECT a.num_expediente, a.id_juzgado
  FROM asunto a JOIN audiencia au ON au.id_asunto = a.id_asunto
 WHERE au.fecha BETWEEN DATE '2026-12-14' AND DATE '2026-12-18'
UNION
SELECT a.num_expediente, a.id_juzgado
  FROM asunto a JOIN termino t ON t.id_asunto = a.id_asunto
 WHERE NOT t.cumplido
   AND t.fecha_vencimiento BETWEEN DATE '2026-12-14' AND DATE '2026-12-18'
 ORDER BY 1;
