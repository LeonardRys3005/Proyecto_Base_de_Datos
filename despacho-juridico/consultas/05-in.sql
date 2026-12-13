-- Tema: Lista con IN
-- Pregunta: ¿Qué asuntos familiares están suspendidos o archivados?
-- Correcta porque: IN equivale a dos igualdades con OR; el resultado contiene solo asuntos de materia familiar en esos dos estados.

SELECT id_asunto, num_expediente, estado
  FROM asunto
 WHERE materia = 'familiar'
   AND estado IN ('suspendido', 'archivado')
 ORDER BY estado, id_asunto;
