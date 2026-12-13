-- Pregunta: ¿Qué clientes (partes) han tenido asuntos CIVILES y también FAMILIARES?  (división: «todas» las materias)
SELECT p.id_parte, p.nombre_razon_social
  FROM parte p
 WHERE NOT EXISTS (SELECT 1 FROM (VALUES ('civil'), ('familiar')) AS m (materia)
                    WHERE NOT EXISTS (SELECT 1 FROM intervencion i JOIN asunto a ON a.id_asunto = i.id_asunto
                                       WHERE i.id_parte = p.id_parte AND i.es_cliente AND a.materia = m.materia))
 ORDER BY p.nombre_razon_social;
