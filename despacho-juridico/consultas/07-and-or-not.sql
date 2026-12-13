-- Tema: Combinación de condiciones
-- Pregunta: ¿Qué asuntos son civiles con monto mayor a un millón, o familiares activos con menores?
-- Correcta porque: Los paréntesis fijan la precedencia: cada rama exige su propia pareja de condiciones. Los LEFT JOIN conservan el asunto aunque no tenga fila en el otro subtipo.

SELECT a.id_asunto, a.materia, a.estado, jc.monto_reclamado, jf.hay_menores
  FROM asunto a
  LEFT JOIN juicio_civil    jc ON jc.id_asunto = a.id_asunto
  LEFT JOIN juicio_familiar jf ON jf.id_asunto = a.id_asunto
 WHERE (jc.monto_reclamado > 1000000)
    OR (jf.hay_menores AND a.estado = 'activo')
 ORDER BY a.materia, a.id_asunto;
