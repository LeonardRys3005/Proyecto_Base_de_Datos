-- Tema: COUNT(DISTINCT)
-- Pregunta: ¿Cuántos abogados distintos y cuántos asuntos distintos aparecen en la tabla de audiencias?
-- Correcta porque: Sin DISTINCT se contarían las 397 audiencias; con DISTINCT se cuenta cada abogado y cada asunto una vez.

SELECT COUNT(*)                AS audiencias,
       COUNT(DISTINCT cedula)    AS abogados,
       COUNT(DISTINCT id_asunto) AS asuntos
  FROM audiencia;
