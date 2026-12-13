-- Tema: Rango con BETWEEN
-- Pregunta: ¿Qué asuntos civiles se iniciaron durante 2025?
-- Correcta porque: BETWEEN incluye ambos extremos: del 1 de enero al 31 de diciembre de 2025. Se verificó contando con Python sobre el CSV.

SELECT id_asunto, num_expediente, fecha_inicio
  FROM asunto
 WHERE materia = 'civil'
   AND fecha_inicio BETWEEN DATE '2025-01-01' AND DATE '2025-12-31'
 ORDER BY fecha_inicio;
